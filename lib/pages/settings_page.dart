import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app_config.dart';
import '../monetization/ads_init.dart';
import '../monetization/purchases.dart';
import '../data/repository.dart';
import '../l10n/app_localizations.dart';
import '../ui/art.dart';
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
          // The app's own mark, so the settings page is recognisably this app
          // and not a generic list of switches.
          Row(
            children: [
              const AppMark(size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.appName,
                        style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      AppConfig.version,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: l10n.settingsLanguage,
            child: Column(
              children: [
                RadioListTile<bool>(
                  contentPadding: EdgeInsets.zero,
                  value: true,
                  groupValue: settings.arabic,
                  title: Text(l10n.settingsArabic),
                  onChanged: (v) => notifier.updateSettings(
                      settings.copyWith(arabic: v ?? true, localeChosen: true)),
                ),
                RadioListTile<bool>(
                  contentPadding: EdgeInsets.zero,
                  value: false,
                  groupValue: settings.arabic,
                  title: Text(l10n.settingsEnglish),
                  onChanged: (v) => notifier.updateSettings(
                      settings.copyWith(arabic: v ?? false, localeChosen: true)),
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
          const _SupportSection(),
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

/// Support, restore, and the consent row that only appears where the law
/// requires a way to change the answer.
class _SupportSection extends StatelessWidget {
  const _SupportSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final supporter = PurchasesService.supporter.value;
    return SectionCard(
      title: l10n.settingsSupport,
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              supporter ? Icons.favorite : Icons.favorite_outline,
              color: theme.colorScheme.primary,
            ),
            title: Text(
              supporter ? l10n.supportThanks : l10n.settingsRemoveAds,
            ),
            subtitle: supporter ? null : Text(l10n.supportOneTime),
            trailing: supporter ? null : const Icon(Icons.chevron_right),
            onTap: supporter ? null : () => context.push('/support'),
          ),
          const _PrivacyOptionsRow(),
        ],
      ),
    );
  }
}

class _PrivacyOptionsRow extends StatefulWidget {
  const _PrivacyOptionsRow();

  @override
  State<_PrivacyOptionsRow> createState() => _PrivacyOptionsRowState();
}

class _PrivacyOptionsRowState extends State<_PrivacyOptionsRow> {
  bool _required = false;

  @override
  void initState() {
    super.initState();
    AdsInit.privacyOptionsRequired().then((required) {
      if (mounted && required) setState(() => _required = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_required) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.privacy_tip_outlined),
      title: Text(l10n.settingsPrivacyOptions),
      trailing: const Icon(Icons.chevron_right),
      onTap: AdsInit.showPrivacyOptions,
    );
  }
}
