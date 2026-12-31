import 'package:dio/dio.dart';

import '../../core/utils/app_logger.dart';
import '../storage/secure_token_service.dart';
import 'gguf_parser.dart';
import 'hf_models.dart';

class HfApiException implements Exception {
  HfApiException(this.message, {this.statusCode, this.isRateLimited = false});
  final String message;
  final int? statusCode;
  final bool isRateLimited;

  @override
  String toString() => message;
}

/// Live Hugging Face Hub discovery service.
/// Security: sends the optional access token **only** when the request host is
/// exactly `huggingface.co` (never to redirect hosts or CDNs) and never logs it.
class HfDiscoveryService {
  HfDiscoveryService({required SecureTokenService tokenService, Dio? dio})
    : _tokenService = tokenService,
      _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 30),
              followRedirects: false,
              validateStatus: (s) => s != null && s < 500,
              headers: const {
                'Accept': 'application/json',
                'User-Agent': 'Kyro-Android/1.0',
              },
            ),
          );

  final SecureTokenService _tokenService;
  final Dio _dio;
  static const String _baseHost = 'huggingface.co';
  static const String _apiBase = 'https://huggingface.co/api';
  static const Duration _cacheTtl = Duration(minutes: 5);

  final Map<String, ({DateTime cachedAt, HfSearchPage value})> _searchCache =
      {};
  final Map<String, ({DateTime cachedAt, HfModelDetails value})> _detailsCache =
      {};

  void clearCache() {
    _searchCache.clear();
    _detailsCache.clear();
  }

  Future<Map<String, String>> _authHeadersFor(Uri uri) async {
    if (uri.host.toLowerCase() != _baseHost) return const {};
    final token = await _tokenService.readHfToken();
    if (token == null || token.isEmpty) return const {};
    return {'Authorization': 'Bearer $token'};
  }

  Future<Response<dynamic>> _getSafe(
    String url, {
    Map<String, dynamic>? queryParameters,
    int maxRedirects = 4,
  }) async {
    var currentUri = Uri.parse(url).replace(
      queryParameters: queryParameters?.map(
        (k, v) => MapEntry(k, v.toString()),
      ),
    );
    var redirects = 0;

    while (true) {
      final headers = await _authHeadersFor(currentUri);
      final resp = await _dio.getUri<dynamic>(
        currentUri,
        options: Options(headers: headers),
      );

      final code = resp.statusCode ?? 0;
      if ((code == 301 ||
              code == 302 ||
              code == 303 ||
              code == 307 ||
              code == 308) &&
          redirects < maxRedirects) {
        final loc = resp.headers.value('location');
        if (loc != null && loc.isNotEmpty) {
          currentUri = currentUri.resolve(loc);
          redirects++;
          continue;
        }
      }

      if (code == 429) {
        final retryAfter = resp.headers.value('retry-after');
        final waitHint = (retryAfter != null && retryAfter.isNotEmpty)
            ? ' Retry after ${retryAfter}s.'
            : ' Please wait a moment and retry.';
        throw HfApiException(
          'Hugging Face rate limit reached.$waitHint',
          statusCode: 429,
          isRateLimited: true,
        );
      }
      if (code == 401 || code == 403) {
        throw HfApiException(
          'Access denied (HTTP $code). This repository may be gated — add a Hugging Face token in Settings.',
          statusCode: code,
        );
      }
      if (code >= 400) {
        throw HfApiException(
          'Hugging Face request failed (HTTP $code).',
          statusCode: code,
        );
      }
      return resp;
    }
  }

  /// Validates a Hugging Face token against `/api/whoami-v2`.
  Future<String> testToken(String token) async {
    final uri = Uri.parse('$_apiBase/whoami-v2');
    final resp = await _dio.getUri<Map<String, dynamic>>(
      uri,
      options: Options(headers: {'Authorization': 'Bearer ${token.trim()}'}),
    );
    if (resp.statusCode == 200 && resp.data != null) {
      return (resp.data!['name'] as String?) ??
          (resp.data!['fullname'] as String?) ??
          'Authenticated';
    }
    throw HfApiException(
      'Token check failed (HTTP ${resp.statusCode}). Verify your token has read scope.',
      statusCode: resp.statusCode,
    );
  }

  /// Searches Hugging Face for GGUF repositories, following Link-header pagination.
  Future<HfSearchPage> searchGgufModels({
    String query = '',
    ModelKind? kind,
    String sort = 'downloads',
    int limit = 25,
    String? nextUrl,
    bool forceRefresh = false,
  }) async {
    final cacheKey =
        '${query.trim()}|${kind?.name}|$sort|$limit|${nextUrl ?? ''}';
    if (!forceRefresh) {
      final hit = _searchCache[cacheKey];
      if (hit != null && DateTime.now().difference(hit.cachedAt) < _cacheTtl) {
        return hit.value;
      }
    }

    final Response<dynamic> resp;
    if (nextUrl != null && nextUrl.isNotEmpty) {
      resp = await _getSafe(nextUrl);
    } else {
      final params = <String, dynamic>{
        'filter': 'gguf',
        'sort': sort,
        'direction': '-1',
        'limit': limit,
      };
      final q = query.trim();
      if (q.isNotEmpty) {
        params['search'] = q;
      } else if (kind == ModelKind.vision) {
        params['search'] = 'vision';
      } else if (kind == ModelKind.code) {
        params['search'] = 'coder';
      }
      resp = await _getSafe('$_apiBase/models', queryParameters: params);
    }

    final data = resp.data;
    if (data is! List) {
      throw HfApiException('Unexpected Hugging Face response format.');
    }

    var items = data
        .whereType<Map<String, dynamic>>()
        .map(HfModelSummary.fromJson)
        .where((m) => m.id.contains('/'))
        .toList(growable: false);

    if (kind != null) {
      final filtered = items.where((m) => m.modelType == kind).toList();
      if (filtered.isNotEmpty) items = filtered;
    }

    final next = _parseNextLink(resp.headers.value('link'));
    final page = HfSearchPage(items: items, nextUrl: next);
    _searchCache[cacheKey] = (cachedAt: DateTime.now(), value: page);
    AppLogger.instance.info(
      'HF',
      'Fetched ${items.length} GGUF repos (hasMore=${next != null})',
    );
    return page;
  }

  /// Fetches full repository metadata, pins the exact commit revision SHA, and
  /// lists the file tree recursively to discover GGUF shards and mmproj files.
  Future<HfModelDetails> fetchModelDetails(
    String repoId, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final hit = _detailsCache[repoId];
      if (hit != null && DateTime.now().difference(hit.cachedAt) < _cacheTtl) {
        return hit.value;
      }
    }

    final metaResp = await _getSafe('$_apiBase/models/$repoId');
    final meta = metaResp.data;
    if (meta is! Map<String, dynamic>) {
      throw HfApiException('Could not load model details for $repoId.');
    }

    final summary = HfModelSummary.fromJson(meta);
    final revision = (meta['sha'] as String?)?.trim().isNotEmpty == true
        ? (meta['sha'] as String).trim()
        : 'main';

    final cardData = meta['cardData'] as Map<String, dynamic>?;
    final licence = (cardData?['license']?.toString()) ?? 'Check repository';
    final description =
        (cardData?['description'] as String?)?.trim() ??
        'Community GGUF repository hosted on Hugging Face ($repoId).';
    final config = meta['config'] as Map<String, dynamic>?;
    final architecture =
        (config?['model_type'] as String?) ??
        (config?['architectures'] is List &&
                (config!['architectures'] as List).isNotEmpty
            ? config['architectures'].first.toString()
            : 'gguf');

    final files = await _listTreeRecursive(repoId, revision);
    final grouped = GgufParser.buildVariants(files);

    final details = HfModelDetails(
      summary: summary,
      revision: revision,
      description: description,
      licence: licence,
      architecture: architecture,
      variants: grouped.variants,
      projectors: grouped.projectors,
    );
    _detailsCache[repoId] = (cachedAt: DateTime.now(), value: details);
    return details;
  }

  Future<List<HfRepoFile>> _listTreeRecursive(
    String repoId,
    String revision,
  ) async {
    final resp = await _getSafe(
      '$_apiBase/models/$repoId/tree/$revision',
      queryParameters: {'recursive': 'true'},
    );
    final data = resp.data;
    if (data is! List) return const [];

    final files = <HfRepoFile>[];
    for (final entry in data.whereType<Map<String, dynamic>>()) {
      if (entry['type'] != 'file') continue;
      final path = entry['path'] as String?;
      if (path == null || path.isEmpty) continue;
      final lfs = entry['lfs'] as Map<String, dynamic>?;
      final size =
          (lfs?['size'] as num?)?.toInt() ??
          (entry['size'] as num?)?.toInt() ??
          0;
      final sha256 = lfs?['oid'] as String?;
      files.add(HfRepoFile(path: path, sizeBytes: size, sha256: sha256));
    }
    return files;
  }

  String? _parseNextLink(String? header) {
    if (header == null || header.isEmpty) return null;
    for (final part in header.split(',')) {
      if (part.contains('rel="next"')) {
        final match = RegExp(r'<([^>]+)>').firstMatch(part);
        if (match != null) return match.group(1);
      }
    }
    return null;
  }
}
