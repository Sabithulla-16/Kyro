import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/utils/app_logger.dart';
import 'package:localmind/services/discovery/gguf_parser.dart';
import 'package:localmind/services/discovery/hf_models.dart';
import 'package:localmind/services/storage/model_storage_service.dart';

void main() {
  group('GgufParser security & completeness', () {
    test('rejects unsafe repository paths', () {
      expect(GgufParser.isSafeRepoPath('../evil.gguf'), isFalse);
      expect(GgufParser.isSafeRepoPath('dir/../../evil.gguf'), isFalse);
      expect(GgufParser.isSafeRepoPath('/abs/model.gguf'), isFalse);
      expect(GgufParser.isSafeRepoPath(r'win\model.gguf'), isFalse);
      expect(GgufParser.isSafeRepoPath('model\u0000.gguf'), isFalse);
      expect(GgufParser.isSafeRepoPath(''), isFalse);
      expect(GgufParser.isSafeRepoPath('models/q4_k_m/model.gguf'), isTrue);
    });

    test('buildDownloadUrl throws on path traversal', () {
      expect(
        () => GgufParser.buildDownloadUrl(
          repoId: 'owner/repo',
          revision: 'abc123',
          filepath: '../secret.txt',
        ),
        throwsArgumentError,
      );
    });

    test('excludes incomplete split GGUF sets missing shards', () {
      final result = GgufParser.buildVariants(const [
        HfRepoFile(path: 'llama-Q4_K_M-00001-of-00003.gguf', sizeBytes: 1000),
        HfRepoFile(path: 'llama-Q4_K_M-00003-of-00003.gguf', sizeBytes: 1000),
      ]);
      expect(result.variants, isEmpty);
      expect(
        GgufParser.findMissingShards(const [
          HfRepoFile(path: 'llama-Q4_K_M-00001-of-00003.gguf', sizeBytes: 1000),
          HfRepoFile(path: 'llama-Q4_K_M-00003-of-00003.gguf', sizeBytes: 1000),
        ]),
        equals([2]),
      );
    });

    test('deduplicates duplicate repository file entries', () {
      final result = GgufParser.buildVariants(const [
        HfRepoFile(path: 'tiny-Q4_K_M.gguf', sizeBytes: 500),
        HfRepoFile(path: 'tiny-Q4_K_M.gguf', sizeBytes: 500),
      ]);
      expect(result.variants.length, 1);
      expect(result.variants.first.files.length, 1);
    });

    test('matches projector conservatively by directory and stem', () {
      final result = GgufParser.buildVariants(const [
        HfRepoFile(path: 'alpha/alpha-Q4_K_M.gguf', sizeBytes: 1000),
        HfRepoFile(path: 'alpha/mmproj-alpha-q8_0.gguf', sizeBytes: 200),
        HfRepoFile(path: 'beta/mmproj-beta-f16.gguf', sizeBytes: 250),
      ]);
      expect(result.variants.length, 1);
      expect(
        result.variants.first.projectorFile?.path,
        'alpha/mmproj-alpha-q8_0.gguf',
      );
    });
  });

  group('ModelStorageService path containment', () {
    test('blocks traversal and accepts plain filenames', () async {
      final storage = ModelStorageService();
      final tempRoot = await Directory.systemTemp.createTemp('kyro_path_test');
      addTearDown(() => tempRoot.delete(recursive: true));

      final ok = storage.resolveSafeChildPath(tempRoot, 'model-Q4_K_M.gguf');
      expect(ok.endsWith('model-Q4_K_M.gguf'), isTrue);

      expect(
        () => storage.resolveSafeChildPath(tempRoot, '../escape.gguf'),
        throwsArgumentError,
      );
      expect(
        () => storage.resolveSafeChildPath(tempRoot, r'sub\escape.gguf'),
        throwsArgumentError,
      );
    });
  });

  group('AppLogger privacy redaction', () {
    test('redacts tokens, auth headers, and private local paths', () {
      final logger = AppLogger.instance;
      expect(
        logger.sanitize('token hf_1234567890abcdef and Bearer secret.jwt.val'),
        'token [REDACTED] and [REDACTED]',
      );
      expect(
        logger.sanitize('Authorization: Basic dXNlcjpwYXNz'),
        '[REDACTED]',
      );
      expect(
        logger.sanitize(
          'Opened /data/user/0/com.kyro.app/files/LocalMind/models/a.gguf',
        ),
        'Opened [LOCAL_PATH]',
      );
      expect(
        logger.sanitize(r'Error at C:\Users\alice\Documents\secret.txt'),
        'Error at [LOCAL_PATH]',
      );
    });
  });
}
