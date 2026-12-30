import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/kyro_logo.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/state_view.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../services/discovery/gguf_parser.dart';
import '../../../services/discovery/hf_models.dart';
import '../../../services/storage/device_info_service.dart';
import 'widgets/hf_model_card.dart';

/// Screen 4 — Explore Models (ignores stale responses when categories change quickly).
class ExploreModelsScreen extends ConsumerStatefulWidget {
  const ExploreModelsScreen({super.key});

  @override
  ConsumerState<ExploreModelsScreen> createState() =>
      _ExploreModelsScreenState();
}

class _ExploreModelsScreenState extends ConsumerState<ExploreModelsScreen> {
  ModelKind? _selectedKind;
  List<HfModelSummary> _items = const [];
  String? _nextUrl;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  int _requestSeq = 0;

  @override
  void initState() {
    super.initState();
    _load(refresh: true);
  }

  double _maxParamsForDevice(double totalRamGb) {
    if (totalRamGb <= 0) return 4.0;
    if (totalRamGb <= 4.5) return 1.8;
    if (totalRamGb <= 6.5) return 3.5;
    if (totalRamGb <= 8.5) return 4.5;
    if (totalRamGb <= 12.5) return 8.5;
    return 14.0;
  }

  Future<void> _load({bool refresh = false}) async {
    final seq = ++_requestSeq;
    if (refresh) {
      setState(() {
        _loading = true;
        _error = null;
      });
    } else {
      if (_loadingMore || _nextUrl == null) return;
      setState(() => _loadingMore = true);
    }

    try {
      final device = await ref.read(deviceHardwareInfoProvider.future);
      final totalRamGb = device.totalRamBytes / (1024 * 1024 * 1024);
      final maxParams = _maxParamsForDevice(totalRamGb);

      final page = await ref
          .read(hfDiscoveryServiceProvider)
          .searchGgufModels(
            kind: _selectedKind,
            sort: 'downloads',
            limit: 40,
            nextUrl: refresh ? null : _nextUrl,
          );

      // Ignore stale responses if the user switched category tabs mid-flight.
      if (!mounted || seq != _requestSeq) return;

      final fitted = <HfModelSummary>[];
      final other = <HfModelSummary>[];
      for (final m in page.items) {
        final b = GgufParser.parseParamBillions(m.parameterCount);
        if (b != null && b <= maxParams) {
          fitted.add(m);
        } else {
          other.add(m);
        }
      }
      final ranked = fitted.isNotEmpty ? [...fitted, ...other] : page.items;

      setState(() {
        _items = refresh ? ranked : [..._items, ...ranked];
        _nextUrl = page.nextUrl;
        _loading = false;
        _loadingMore = false;
        _error = null;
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
    final textTheme = Theme.of(context).textTheme;
    final isOffline = ref.watch(isOfflineProvider).valueOrNull ?? false;
    final deviceAsync = ref.watch(deviceHardwareInfoProvider);
    final deviceInfo = deviceAsync.valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            KyroLogo(size: 26),
            SizedBox(width: AppSpacing.sm),
            Text('Kyro'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'My Models',
            icon: const Icon(AppIcons.layers, size: AppIcons.md),
            onPressed: () => context.push('/models'),
          ),
          IconButton(
            tooltip: 'Search models',
            icon: const Icon(AppIcons.search, size: AppIcons.lg),
            onPressed: () => context.push('/explore/search'),
          ),
        ],
      ),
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
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Explore models', style: textTheme.displaySmall),
                          const SizedBox(height: 2),
                          Text(
                            'Prioritised for your device specs.',
                            style: textTheme.bodySmall?.copyWith(
                              color: p.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    deviceAsync.maybeWhen(
                      data: (d) {
                        final ramGb = d.totalRamBytes > 0
                            ? '${(d.totalRamBytes / (1024 * 1024 * 1024)).round()} GB RAM'
                            : 'Device ready';
                        return StatusPill(
                          label: d.is64Bit || d.sdkInt == 0 ? ramGb : 'Limited',
                          tone: d.is64Bit || d.sdkInt == 0
                              ? StatusTone.success
                              : StatusTone.warning,
                          showDot: true,
                        );
                      },
                      orElse: () => const SizedBox.shrink(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _CategoryChip(
                        label: 'All',
                        selected: _selectedKind == null,
                        onTap: () {
                          setState(() => _selectedKind = null);
                          _load(refresh: true);
                        },
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _CategoryChip(
                        label: 'Text',
                        selected: _selectedKind == ModelKind.text,
                        onTap: () {
                          setState(() => _selectedKind = ModelKind.text);
                          _load(refresh: true);
                        },
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _CategoryChip(
                        label: 'Vision',
                        selected: _selectedKind == ModelKind.vision,
                        onTap: () {
                          setState(() => _selectedKind = ModelKind.vision);
                          _load(refresh: true);
                        },
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _CategoryChip(
                        label: 'Code',
                        selected: _selectedKind == ModelKind.code,
                        onTap: () {
                          setState(() => _selectedKind = ModelKind.code);
                          _load(refresh: true);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(isOffline, deviceInfo)),
        ],
      ),
    );
  }

  Widget _buildBody(bool isOffline, DeviceHardwareInfo? deviceInfo) {
    if (_loading) {
      return const LoadingSkeletonList(itemCount: 5, itemHeight: 118);
    }
    if (isOffline && _items.isEmpty) {
      return StateView.offline(
        onAction: () => _load(refresh: true),
        secondaryLabel: 'Open My Models',
        onSecondary: () => context.push('/models'),
      );
    }
    if (_error != null && _items.isEmpty) {
      return StateView.error(
        title: 'Could not load catalogue',
        message: _error,
        onAction: () => _load(refresh: true),
        secondaryLabel: 'Open My Models',
        onSecondary: () => context.push('/models'),
      );
    }
    if (_items.isEmpty) {
      return StateView.empty(
        title: 'No matching models',
        message: 'Try a different category or search query.',
        actionLabel: 'Refresh',
        onAction: () => _load(refresh: true),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(refresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xl,
        ),
        itemCount: _items.length + (_nextUrl != null ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          if (index == _items.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: OutlinedButton(
                onPressed: _loadingMore ? null : () => _load(),
                child: _loadingMore
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Load more models'),
              ),
            );
          }

          final model = _items[index];
          return HfModelCard(
            model: model,
            featured: index == 0,
            deviceInfo: deviceInfo,
            onTap: () => context.push(
              '/explore/model/${Uri.encodeComponent(model.owner)}/${Uri.encodeComponent(model.name)}',
            ),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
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
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: selected ? p.onPrimary : p.secondary,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: p.primary,
      backgroundColor: p.surface,
      side: BorderSide(color: selected ? p.primary : p.border),
    );
  }
}
