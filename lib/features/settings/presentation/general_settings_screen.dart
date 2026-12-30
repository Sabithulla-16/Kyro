import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/confirm_delete_sheet.dart';
import 'hf_token_sheet.dart';

/// Screen 16 — General Settings (mirrors Stitch layout & persists to Drift).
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
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: [
          Text(
            'Make LocalMind work your way',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: p.muted),
          ),
          const SizedBox(height: AppSpacing.lg),

          _GroupLabel('APPEARANCE'),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'light', label: Text('Light')),
              ButtonSegment(value: 'dark', label: Text('Dark')),
              ButtonSegment(value: 'system', label: Text('System')),
            ],
            selected: {themeMode},
            onSelectionChanged: (sel) => db.setSetting('theme_mode', sel.first),
          ),
          const SizedBox(height: AppSpacing.xl),

          _GroupLabel('MODELS & RUNTIME'),
          const SizedBox(height: AppSpacing.sm),
          _SettingsCard(
            children: [
              ListTile(
                leading: Icon(AppIcons.layers, color: p.primary),
                title: const Text('My Models'),
                trailing: const Icon(AppIcons.chevronRight),
                onTap: () => context.go('/models'),
              ),
              const Divider(),
              ListTile(
                leading: Icon(AppIcons.gauge, color: p.primary),
                title: const Text('Device Performance'),
                trailing: const Icon(AppIcons.chevronRight),
                onTap: () => context.push('/settings/performance'),
              ),
              const Divider(),
              ListTile(
                leading: Icon(AppIcons.sliders, color: p.primary),
                title: const Text('Inference Settings'),
                trailing: const Icon(AppIcons.chevronRight),
                onTap: () => context.push('/settings/inference'),
              ),
              const Divider(),
              ListTile(
                leading: Icon(AppIcons.hardDrive, color: p.primary),
                title: const Text('Storage Management'),
                trailing: const Icon(AppIcons.chevronRight),
                onTap: () => context.push('/settings/storage'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          _GroupLabel('CHAT'),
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

          _GroupLabel('DOWNLOADS & ACCESS'),
          const SizedBox(height: AppSpacing.sm),
          _SettingsCard(
            children: [
              ListTile(
                leading: Icon(AppIcons.key, color: p.primary),
                title: const Text('Hugging Face access token'),
                subtitle: const Text('Optional, for gated models'),
                trailing: const Icon(AppIcons.chevronRight),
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

          _GroupLabel('PRIVACY & ADVANCED'),
          const SizedBox(height: AppSpacing.sm),
          _SettingsCard(
            children: [
              ListTile(
                leading: Icon(AppIcons.shield, color: p.primary),
                title: const Text('App permissions'),
                trailing: const Icon(AppIcons.chevronRight),
                onTap: () => openAppSettings(),
              ),
              const Divider(),
              ListTile(
                leading: Icon(AppIcons.bug, color: p.primary),
                title: const Text('Runtime diagnostics'),
                trailing: const Icon(AppIcons.chevronRight),
                onTap: () => context.push('/settings/diagnostics'),
              ),
              const Divider(),
              ListTile(
                leading: Icon(AppIcons.trash, color: p.error),
                title: Text(
                  'Clear conversation history',
                  style: TextStyle(color: p.error),
                ),
                onTap: () async {
                  final ok = await showConfirmDeleteSheet(
                    context,
                    title: 'Clear all conversations?',
                    message:
                        'All saved chats and message metadata will be removed. Installed models remain intact.',
                    files: const [],
                    confirmLabel: 'Clear all',
                  );
                  if (!ok) return;
                  await db.delete(db.conversations).go();
                  ref.read(activeConversationIdProvider.notifier).state = null;
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          _GroupLabel('ABOUT'),
          const SizedBox(height: AppSpacing.sm),
          _SettingsCard(
            children: [
              ListTile(
                leading: Icon(AppIcons.info, color: p.primary),
                title: const Text('About & Privacy'),
                trailing: const Icon(AppIcons.chevronRight),
                onTap: () => context.push('/settings/about'),
              ),
              const Divider(),
              ListTile(
                leading: Icon(AppIcons.fileText, color: p.primary),
                title: const Text('Open-source licences'),
                trailing: const Icon(AppIcons.chevronRight),
                onTap: () => context.push('/settings/licences'),
              ),
            ],
          ),
        ],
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
