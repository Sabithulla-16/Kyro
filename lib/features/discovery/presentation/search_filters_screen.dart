import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/state_view.dart';
import '../../../services/compatibility/compatibility_service.dart';
import '../../../services/discovery/gguf_parser.dart';
import '../../../services/discovery/hf_models.dart';
import 'widgets/hf_model_card.dart';

/// Screen 5 — Search & Filters.
/// Shows all matching Hugging Face models with unconstrained pagination (`Load more`)
/// across text, vision, and code domains, prioritising device-fit models first.
class SearchFiltersScreen extends ConsumerStatefulWidget {
  const SearchFiltersScreen({super.key, this.initialCategory});
  final String? initialCategory;

  @override
  ConsumerState<SearchFiltersScreen> createState() =>
      _SearchFiltersScreenState();
}

class _SearchFiltersScreenState extends ConsumerState<SearchFiltersScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;

  ModelKind? _kind;
  String _paramBucket = 'all';
  String _sort = 'downloads';
  String _quantHint = 'all';

  List<HfModelSummary> _results = const [];
  String? _nextUrl;
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;
  bool _searched = false;
  int _requestSeq = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory == 'vision') _kind = ModelKind.vision;
    if (widget.initialCategory == 'code') _kind = ModelKind.code;
    if (widget.initialCategory == 'text') _kind = ModelKind.text;
    _runSearch(refresh: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 420),
      () => _runSearch(refresh: true),
    );
  }

  String _buildSearchQuery() {
    final parts = <String>[];
    final q = _controller.text.trim();
    if (q.isNotEmpty) {
      parts.add(q);
    } else if (_kind == ModelKind.vision) {
      parts.add('vision');
    } else if (_kind == ModelKind.code) {
      parts.add('coder');
    }
    if (_quantHint != 'all') {
      parts.add(_quantHint);
    }
    return parts.join(' ').trim();
  }

  Future<void> _runSearch({bool refresh = true}) async {
    final seq = ++_requestSeq;
    if (refresh) {
      setState(() {
        _loading = true;
        _error = null;
        _searched = true;
      });
    } else {
      if (_loadingMore || _nextUrl == null) return;
      setState(() => _loadingMore = true);
    }

    try {
      final device = await ref.read(deviceHardwareInfoProvider.future);
      final compat = ref.read(compatibilityServiceProvider);

      final page = await ref
          .read(hfDiscoveryServiceProvider)
          .searchGgufModels(
            query: _buildSearchQuery(),
            kind: _kind,
            sort: _sort,
            limit: 30,
            nextUrl: refresh ? null : _nextUrl,
          );

      if (!mounted || seq != _requestSeq) return;

      bool isDeviceFit(HfModelSummary m) {
        final b = GgufParser.parseParamBillions(m.parameterCount);
        if (b == null) return false;
        return compat
            .evaluate(
              device: device,
              paramBillions: b,
              isVision: m.modelType == ModelKind.vision,
              mode: CompatibilityMode.deviceFit,
            )
            .isRecommendedOrCompatible;
      }

      final filtered = page.items
          .where((m) {
            if (_kind != null && m.modelType != _kind) return false;
            if (_paramBucket == 'all') return true;
            if (_paramBucket == 'mobile') return isDeviceFit(m);
            final b = GgufParser.parseParamBillions(m.parameterCount);
            if (b == null) return false;
            return switch (_paramBucket) {
              'lt1' => b < 1.0,
              '1to3' => b >= 1.0 && b <= 3.5,
              '3to7' => b > 3.5 && b <= 7.5,
              '7to13' => b > 7.5 && b <= 13.5,
              'gt13' => b > 13.5,
              _ => true,
            };
          })
          .toList(growable: false);

      // Rank mobile-fit models first within each loaded set without dropping others.
      final fitted = <HfModelSummary>[];
      final others = <HfModelSummary>[];
      for (final m in filtered) {
        if (isDeviceFit(m)) {
          fitted.add(m);
        } else {
          others.add(m);
        }
      }
      final ranked = [...fitted, ...others];

      setState(() {
        _results = refresh ? ranked : [..._results, ...ranked];
        _nextUrl = page.nextUrl;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted || seq != _requestSeq) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isOffline = ref.watch(isOfflineProvider).valueOrNull ?? false;
    final deviceInfo = ref.watch(deviceHardwareInfoProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Search Models')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.xs,
              AppSpacing.screen,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _controller,
                  onChanged: _onQueryChanged,
                  onSubmitted: (_) => _runSearch(refresh: true),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search all GGUF models on Hugging Face…',
                    prefixIcon: const Icon(AppIcons.search, size: AppIcons.md),
                    suffixIcon: _controller.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(AppIcons.close, size: AppIcons.md),
                            onPressed: () {
                              _controller.clear();
                              _runSearch(refresh: true);
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterPill(
                        label: 'All types',
                        selected: _kind == null,
                        onTap: () {
                          setState(() => _kind = null);
                          _runSearch(refresh: true);
                        },
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      for (final k in ModelKind.values) ...[
                        _FilterPill(
                          label: k.name[0].toUpperCase() + k.name.substring(1),
                          selected: _kind == k,
                          onTap: () {
                            setState(() => _kind = k);
                            _runSearch(refresh: true);
                          },
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final bucket in const [
                        ('all', 'All sizes'),
                        ('mobile', 'Mobile Fit'),
                        ('lt1', '<1B'),
                        ('1to3', '1B–3B'),
                        ('3to7', '3B–7B'),
                        ('7to13', '7B–13B'),
                        ('gt13', '13B+'),
                      ]) ...[
                        _FilterPill(
                          label: bucket.$2,
                          selected: _paramBucket == bucket.$1,
                          onTap: () {
                            setState(() => _paramBucket = bucket.$1);
                            _runSearch(refresh: true);
                          },
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Text(
                      'Sort:',
                      style: Theme.of(
                        context,
                      ).textTheme.labelSmall?.copyWith(color: p.muted),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    DropdownButton<String>(
                      value: _sort,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(
                          value: 'downloads',
                          child: Text('Most downloaded'),
                        ),
                        DropdownMenuItem(
                          value: 'likes',
                          child: Text('Most liked'),
                        ),
                        DropdownMenuItem(
                          value: 'lastModified',
                          child: Text('Recently updated'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() => _sort = v);
                        _runSearch(refresh: true);
                      },
                    ),
                    const Spacer(),
                    DropdownButton<String>(
                      value: _quantHint,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text('Any quant'),
                        ),
                        DropdownMenuItem(
                          value: 'Q4_K_M',
                          child: Text('Q4_K_M'),
                        ),
                        DropdownMenuItem(
                          value: 'Q5_K_M',
                          child: Text('Q5_K_M'),
                        ),
                        DropdownMenuItem(value: 'Q8_0', child: Text('Q8_0')),
                        DropdownMenuItem(
                          value: 'IQ4_XS',
                          child: Text('IQ4_XS'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() => _quantHint = v);
                        _runSearch(refresh: true);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const LoadingSkeletonList(itemCount: 5, itemHeight: 108)
                : (isOffline && _results.isEmpty)
                ? StateView.offline(onAction: () => _runSearch(refresh: true))
                : _error != null
                ? StateView.error(
                    title: 'Search failed',
                    message: _error,
                    onAction: () => _runSearch(refresh: true),
                  )
                : _results.isEmpty && _searched && _nextUrl == null
                ? StateView.empty(
                    title: 'No matching models',
                    message:
                        'Try switching to "All sizes" or broadening your search term.',
                    actionLabel: 'Reset filters',
                    onAction: () {
                      setState(() {
                        _paramBucket = 'all';
                        _quantHint = 'all';
                        _kind = null;
                      });
                      _runSearch(refresh: true);
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      0,
                      AppSpacing.screen,
                      AppSpacing.xl,
                    ),
                    itemCount: _results.length + (_nextUrl != null ? 1 : 0),
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, i) {
                      if (i == _results.length) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          child: OutlinedButton(
                            onPressed: _loadingMore
                                ? null
                                : () => _runSearch(refresh: false),
                            child: _loadingMore
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Load more models'),
                          ),
                        );
                      }
                      final m = _results[i];
                      return HfModelCard(
                        model: m,
                        deviceInfo: deviceInfo,
                        onTap: () => context.push(
                          '/explore/model/${Uri.encodeComponent(m.owner)}/${Uri.encodeComponent(m.name)}',
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ChoiceChip(
      label: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: selected ? p.onPrimary : p.secondary,
        ),
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: p.primary,
      backgroundColor: p.surface,
      side: BorderSide(color: selected ? p.primary : p.border),
      visualDensity: VisualDensity.compact,
    );
  }
}
