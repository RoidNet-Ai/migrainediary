import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app_config.dart';
import '../data/repository.dart';
import '../l10n/app_localizations.dart';
import '../ui/clock.dart';
import '../ui/widgets.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(diaryProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          SectionCard(
            title: l10n.settingsLanguage,
            child: Column(
              children: [
                RadioListTile<bool>(
                  contentPadding: EdgeInsets.zero,
                  value: true,
                  groupValue: settings.arabic,
                  title: Text(l10n.settingsArabic),
                  onChanged: (v) => notifier
                      .updateSettings(settings.copyWith(arabic: v ?? true)),
                ),
                RadioListTile<bool>(
                  contentPadding: EdgeInsets.zero,
                  value: false,
                  groupValue: settings.arabic,
                  title: Text(l10n.settingsEnglish),
                  onChanged: (v) => notifier
                      .updateSettings(settings.copyWith(arabic: v ?? false)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsMenstrual),
              value: settings.trackMenstrual,
              onChanged: (v) => notifier
                  .updateSettings(settings.copyWith(trackMenstrual: v)),
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: l10n.settingsData,
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.article_outlined),
                  title: Text(l10n.sourcesTitle),
                  onTap: () => context.push('/sources'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.delete_forever_outlined,
                      color: Theme.of(context).colorScheme.error),
                  title: Text(l10n.deleteAll),
                  onTap: () => _confirmDeleteAll(context, ref, l10n),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: l10n.about,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.version(AppConfig.version)),
                const SizedBox(height: 8),
                Text(l10n.notMedicalDevice),
                const SizedBox(height: 8),
                Text(l10n.privacyBody),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAll(
      BuildContext context, WidgetRef ref, AppLocalizations l10n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteAllTitle),
        content: Text(l10n.deleteAllBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.delete)),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(diaryProvider.notifier).clearAll();
  }
}
