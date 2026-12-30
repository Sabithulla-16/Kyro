import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';

/// Bottom sheet to add, test, and remove an optional Hugging Face access token.
/// Token is persisted in Android secure storage and never logged.
Future<void> showHfTokenSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => const _HfTokenSheetBody(),
  );
}

class _HfTokenSheetBody extends ConsumerStatefulWidget {
  const _HfTokenSheetBody();

  @override
  ConsumerState<_HfTokenSheetBody> createState() => _HfTokenSheetBodyState();
}

class _HfTokenSheetBodyState extends ConsumerState<_HfTokenSheetBody> {
  final _controller = TextEditingController();
  bool _hasExisting = false;
  bool _busy = false;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    final has = await ref.read(secureTokenServiceProvider).hasHfToken();
    if (mounted) setState(() => _hasExisting = has);
  }

  Future<void> _testAndSave() async {
    final token = _controller.text.trim();
    if (token.isEmpty) return;
    setState(() {
      _busy = true;
      _statusMessage = null;
      _statusIsError = false;
    });
    try {
      final account = await ref
          .read(hfDiscoveryServiceProvider)
          .testToken(token);
      await ref.read(secureTokenServiceProvider).saveHfToken(token);
      if (!mounted) return;
      setState(() {
        _hasExisting = true;
        _statusMessage = 'Verified and saved for "$account".';
        _statusIsError = false;
        _controller.clear();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMessage = e.toString();
        _statusIsError = true;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove() async {
    await ref.read(secureTokenServiceProvider).deleteHfToken();
    if (!mounted) return;
    setState(() {
      _hasExisting = false;
      _statusMessage = 'Token removed from secure storage.';
      _statusIsError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Hugging Face access token',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Optional. Used only for gated GGUF repositories. Stored in Android secure storage and sent exclusively to huggingface.co.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: p.muted),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _controller,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                hintText: _hasExisting
                    ? 'Token saved (paste new to replace)'
                    : 'hf_…',
                prefixIcon: const Icon(AppIcons.key),
              ),
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _statusMessage!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: _statusIsError ? p.error : p.success,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: _busy ? null : _testAndSave,
              child: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Test & Save'),
            ),
            if (_hasExisting) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: _busy ? null : _remove,
                style: TextButton.styleFrom(foregroundColor: p.error),
                child: const Text('Remove token'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
