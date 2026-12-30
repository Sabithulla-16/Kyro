import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/confirm_delete_sheet.dart';
import '../../../core/widgets/kyro_logo.dart';
import 'hf_token_sheet.dart';

/// Screen 16 — General Settings matching the Stitch Warm Titanium design:
/// visual Light / Dark / System preview cards, clean grouped cards, and
/// real attachment cleanup when clearing conversations.
class GeneralSettingsScreen extends ConsumerWidget {
  const GeneralSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final db = ref.read(databaseProvider);
    final settings = ref.watch(appSettingsMapProvider).valueOrNull ?? const {};
    final themeMode = settings['theme_mode'] ?? 'dark';

    bool flag(String key, {bool fallback = true}) {
      final v = settings[key];
      if (v == null) return fallback;
      return v == 'true';
    }

    Future<void> setFlag(String key, bool v) =>
        db.setSetting(key, v ? 'true' : 'false');

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            KyroLogo(size: 24),
            SizedBox(width: AppSpacing.sm),
            Text('Settings'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: [
          Text(
            'Make Kyro work your way',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: p.muted),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Appearance visual preview cards (matches Stitch 16-general-settings)
          const _GroupLabel('APPEARANCE'),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _ThemePreviewCard(
                  label: 'Light',
                  selected: themeMode == 'light',
                  mode: 'light',
                  onTap: () => db.setSetting('theme_mode', 'light'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ThemePreviewCard(
                  label: 'Dark',
                  selected: themeMode == 'dark',
                  mode: 'dark',
                  onTap: () => db.setSetting('theme_mode', 'dark'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ThemePreviewCard(
                  label: 'System',
                  selected: themeMode == 'system',
                  mode: 'system',
                  onTap: () => db.setSetting('theme_mode', 'system'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          const _GroupLabel('MODELS & RUNTIME'),
          const SizedBox(height: AppSpacing.sm),
          _SettingsCard(
            children: [
              ListTile(
                leading: Icon(
                  AppIcons.layers,
                  color: p.primary,
                  size: AppIcons.md,
                ),
                title: const Text('My Models'),
                trailing: Icon(
                  AppIcons.chevronRight,
                  color: p.muted,
                  size: AppIcons.md,
                ),
                onTap: () => context.push('/models'),
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  AppIcons.gauge,
                  color: p.primary,
                  size: AppIcons.md,
                ),
                title: const Text('Device Performance'),
                trailing: Icon(
                  AppIcons.chevronRight,
                  color: p.muted,
                  size: AppIcons.md,
                ),
                onTap: () => context.push('/settings/performance'),
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  AppIcons.sliders,
                  color: p.primary,
                  size: AppIcons.md,
                ),
                title: const Text('Inference Settings'),
                subtitle: const Text('System prompt, context, sampling'),
                trailing: Icon(
                  AppIcons.chevronRight,
                  color: p.muted,
                  size: AppIcons.md,
                ),
                onTap: () => context.push('/settings/inference'),
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  AppIcons.hardDrive,
                  color: p.primary,
                  size: AppIcons.md,
                ),
                title: const Text('Storage Management'),
                trailing: Icon(
                  AppIcons.chevronRight,
                  color: p.muted,
                  size: AppIcons.md,
                ),
                onTap: () => context.push('/settings/storage'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          const _GroupLabel('CHAT'),
          const SizedBox(height: AppSpacing.sm),
          _SettingsCard(
            children: [
              SwitchListTile(
                title: const Text('Auto-save conversations'),
                value: flag('auto_save_chats'),
                onChanged: (v) => setFlag('auto_save_chats', v),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Show generation speed'),
                value: flag('show_speed'),
                onChanged: (v) => setFlag('show_speed', v),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Display timestamps'),
                value: flag('show_timestamps', fallback: false),
                onChanged: (v) => setFlag('show_timestamps', v),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          const _GroupLabel('DOWNLOADS & ACCESS'),
          const SizedBox(height: AppSpacing.sm),
          _SettingsCard(
            children: [
              ListTile(
                leading: Icon(
                  AppIcons.key,
                  color: p.primary,
                  size: AppIcons.md,
                ),
                title: const Text('Hugging Face access token'),
                subtitle: const Text('Optional, for gated models'),
                trailing: Icon(
                  AppIcons.chevronRight,
                  color: p.muted,
                  size: AppIcons.md,
                ),
                onTap: () => showHfTokenSheet(context),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Resume interrupted downloads'),
                value: flag('resume_downloads'),
                onChanged: (v) => setFlag('resume_downloads', v),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Verify model files (SHA-256)'),
                value: flag('verify_checksums'),
                onChanged: (v) => setFlag('verify_checksums', v),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Wi-Fi-only downloads'),
                value: flag('wifi_only', fallback: false),
                onChanged: (v) => setFlag('wifi_only', v),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Discovery and downloads require internet. Local inference runs offline.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: p.muted),
          ),
          const SizedBox(height: AppSpacing.xl),

          const _GroupLabel('PRIVACY & ADVANCED'),
          const SizedBox(height: AppSpacing.sm),
          _SettingsCard(
            children: [
              ListTile(
                leading: Icon(
                  AppIcons.shield,
                  color: p.primary,
                  size: AppIcons.md,
                ),
                title: const Text('App permissions'),
                trailing: Icon(
                  AppIcons.chevronRight,
                  color: p.muted,
                  size: AppIcons.md,
                ),
                onTap: () => openAppSettings(),
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  AppIcons.bug,
                  color: p.primary,
                  size: AppIcons.md,
                ),
                title: const Text('Runtime diagnostics'),
                trailing: Icon(
                  AppIcons.chevronRight,
                  color: p.muted,
                  size: AppIcons.md,
                ),
                onTap: () => context.push('/settings/diagnostics'),
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  AppIcons.trash,
                  color: p.error,
                  size: AppIcons.md,
                ),
                title: Text(
                  'Clear conversation history',
                  style: TextStyle(color: p.error),
                ),
                onTap: () async {
                  final allAttachments = await db.select(db.attachments).get();
                  if (!context.mounted) return;
                  final ok = await showConfirmDeleteSheet(
                    context,
                    title: 'Clear all conversations?',
                    message:
                        'All saved chats, messages, and attached images will be removed. Installed models remain intact.',
                    files: [
                      for (final a in allAttachments)
                        DeleteFileEntry(label: a.filename, bytes: a.fileSize),
                    ],
                    confirmLabel: 'Clear all',
                  );
                  if (!ok) return;
                  await ref
                      .read(modelStorageServiceProvider)
                      .deleteFiles(allAttachments.map((a) => a.filePath));
                  await db.delete(db.conversations).go();
                  ref.read(activeConversationIdProvider.notifier).state = null;
                  ref.invalidate(storageBreakdownProvider);
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          const _GroupLabel('ABOUT'),
          const SizedBox(height: AppSpacing.sm),
          _SettingsCard(
            children: [
              ListTile(
                leading: Icon(
                  AppIcons.info,
                  color: p.primary,
                  size: AppIcons.md,
                ),
                title: const Text('About & Privacy'),
                trailing: Icon(
                  AppIcons.chevronRight,
                  color: p.muted,
                  size: AppIcons.md,
                ),
                onTap: () => context.push('/settings/about'),
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  AppIcons.fileText,
                  color: p.primary,
                  size: AppIcons.md,
                ),
                title: const Text('Open-source licences'),
                trailing: Icon(
                  AppIcons.chevronRight,
                  color: p.muted,
                  size: AppIcons.md,
                ),
                onTap: () => context.push('/settings/licences'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  const _ThemePreviewCard({
    required this.label,
    required this.selected,
    required this.mode,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final String mode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bg = mode == 'light'
        ? AppPalette.light.background
        : AppPalette.dark.background;
    final card = mode == 'light'
        ? AppPalette.light.surface
        : AppPalette.dark.surface;
    final accent = mode == 'light'
        ? AppPalette.light.primary
        : AppPalette.dark.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.cardBorder,
      child: AnimatedContainer(
        duration: AppMotion.of(context, AppMotion.fast),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: selected ? p.primarySoft.withValues(alpha: 0.45) : p.surface,
          borderRadius: AppRadii.cardBorder,
          border: Border.all(
            color: selected ? p.primary : p.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.sm),
              child: SizedBox(
                height: 44,
                width: double.infinity,
                child: mode == 'system'
                    ? Row(
                        children: [
                          Expanded(
                            child: Container(
                              color: AppPalette.light.background,
                              padding: const EdgeInsets.all(6),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppPalette.light.surface,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              color: AppPalette.dark.background,
                              padding: const EdgeInsets.all(6),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppPalette.dark.primary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Container(
                        color: bg,
                        padding: const EdgeInsets.all(6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 32,
                              height: 6,
                              decoration: BoxDecoration(
                                color: card,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Container(
                                width: 18,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: accent,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected ? p.primary : p.text,
                  ),
                ),
                const Spacer(),
                if (selected)
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: p.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: context.palette.muted,
        letterSpacing: 0.7,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.cardBorder,
        border: Border.all(color: p.border),
      ),
      child: Column(children: children),
    );
  }
}
