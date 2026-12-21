import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';

import '../app_config.dart';
import '../data/backup.dart';
import '../data/models.dart';
import '../report/export.dart';
import '../ui/clock.dart';
import '../ui/fmt.dart';
import '../reminders/reminders.dart';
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
    // Show the language on screen as selected, not the stored default:
    // on an English phone Arabic was pre-ticked and tapping it did nothing.
    final effectiveArabic = settings.effectiveArabic(
        WidgetsBinding.instance.platformDispatcher.locale.languageCode);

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
                  groupValue: effectiveArabic,
                  title: Text(l10n.settingsArabic),
                  onChanged: (v) => notifier.updateSettings(
                      settings.copyWith(arabic: v ?? true, localeChosen: true)),
                ),
                RadioListTile<bool>(
                  contentPadding: EdgeInsets.zero,
                  value: false,
                  groupValue: effectiveArabic,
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
              subtitle: Text(l10n.settingsMenstrualBody,
                  style: Theme.of(context).textTheme.bodySmall),
              value: settings.trackMenstrual,
              onChanged: (v) => notifier
                  .updateSettings(settings.copyWith(trackMenstrual: v)),
            ),
          ),
          const SizedBox(height: 12),
          const _ReminderCard(),
          const SizedBox(height: 12),
          const _SupportSection(),
          const SizedBox(height: 12),
          const _ContactSection(),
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
                const _BackupTiles(),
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
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  children: [
                    TextButton(
                      onPressed: () => launchUrl(
                          Uri.parse(AppConfig.privacy(effectiveArabic))),
                      child: Text(l10n.privacyPolicy),
                    ),
                    TextButton(
                      onPressed: () => launchUrl(
                          Uri.parse(AppConfig.terms(effectiveArabic))),
                      child: Text(l10n.termsOfUse),
                    ),
                  ],
                ),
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

/// Export and import of the whole diary.
///
/// The export writes the same JSON the store holds and hands it to the share
/// sheet, so the file goes wherever the person sends it. The import reads a
/// file first and shows what is in it before anything is written: a restore
/// that silently merged would be a restore nobody could check.
class _BackupTiles extends ConsumerStatefulWidget {
  const _BackupTiles();

  @override
  ConsumerState<_BackupTiles> createState() => _BackupTilesState();
}

class _BackupTilesState extends ConsumerState<_BackupTiles> {
  bool _busy = false;

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context)!;
    final data = ref.read(diaryProvider).value;
    if (data == null || _busy) return;
    setState(() => _busy = true);
    try {
      await shareBytes(
        bytes: Uint8List.fromList(backupBytes(data)),
        fileName: backupFileName(AppClock.now()),
        mime: 'application/json',
        subject: 'migraine-diary',
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final l10n = AppLocalizations.of(context)!;
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final picked = await FilePicker.platform.pickFiles(withData: true);
      final bytes = picked?.files.single.bytes;
      if (bytes == null) return;
      final raw = utf8.decode(bytes);
      final current = ref.read(diaryProvider).value ?? const DiaryData();
      final BackupPreview preview;
      try {
        preview = previewBackup(raw, current: current);
      } on DiaryVersionException {
        _say(l10n.backupNewerBody);
        return;
      } catch (_) {
        _say(l10n.backupBadFile);
        return;
      }
      if (!mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.backupFoundTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _line(l10n.backupFoundAttacks(preview.attacks)),
              _line(l10n.backupFoundMedicines(preview.medicineEntries)),
              _line(l10n.backupFoundMidas(preview.midas)),
              if (preview.from != null && preview.to != null)
                _line(l10n.backupFoundRange(
                    fullDate(ctx, preview.from!), fullDate(ctx, preview.to!))),
              const SizedBox(height: 12),
              Text(preview.addsNothing
                  ? l10n.backupNothingNew
                  : l10n.backupAdds(
                      l10n.backupFoundAttacks(preview.newAttacks),
                      l10n.backupFoundMidas(preview.newMidas))),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.backupRestore),
            ),
          ],
        ),
      );
      if (ok != true) return;
      await ref.read(diaryProvider.notifier).restoreBackup(raw);
      _say(l10n.backupDone);
    } catch (_) {
      _say(l10n.backupBadFile);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _line(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text),
      );

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.save_alt_outlined),
          title: Text(l10n.backupExport),
          subtitle: Text(l10n.backupExportNote),
          enabled: !_busy,
          onTap: _export,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.settings_backup_restore_outlined),
          title: Text(l10n.backupImport),
          subtitle: Text(l10n.backupImportNote),
          enabled: !_busy,
          onTap: _import,
        ),
        const Divider(height: 1),
      ],
    );
  }
}

/// The daily reminder.
///
/// Off by default and off until the person turns it on. The permission is asked
/// at that moment, not at launch: an app that asks before it has shown what it
/// is for is asking a stranger for something.
class _ReminderCard extends ConsumerStatefulWidget {
  const _ReminderCard();

  @override
  ConsumerState<_ReminderCard> createState() => _ReminderCardState();
}

class _ReminderCardState extends ConsumerState<_ReminderCard> {
  bool _busy = false;

  String _clock(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _toggle(bool on) async {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.read(settingsProvider);
    final reminders = ref.read(remindersProvider);
    final notifier = ref.read(diaryProvider.notifier);
    setState(() => _busy = true);
    try {
      if (!on) {
        await reminders.cancel();
        await notifier.updateSettings(settings.copyWith(reminderEnabled: false));
        return;
      }
      final granted = await reminders.askPermission();
      if (!granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.reminderPermissionOff)));
        }
        return;
      }
      await notifier.updateSettings(settings.copyWith(reminderEnabled: true));
      await reminders.scheduleDaily(
        minutes: settings.reminderMinutes,
        title: l10n.reminderTitle,
        body: l10n.reminderBody,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickTime() async {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.read(settingsProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
          hour: settings.reminderMinutes ~/ 60,
          minute: settings.reminderMinutes % 60),
    );
    if (picked == null) return;
    final minutes = picked.hour * 60 + picked.minute;
    await ref
        .read(diaryProvider.notifier)
        .updateSettings(settings.copyWith(reminderMinutes: minutes));
    if (settings.reminderEnabled) {
      await ref.read(remindersProvider).scheduleDaily(
            minutes: minutes,
            title: l10n.reminderTitle,
            body: l10n.reminderBody,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    return SectionCard(
      title: l10n.reminderSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.reminderNote,
              style: Theme.of(context).textTheme.bodySmall),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.reminderSwitch),
            value: settings.reminderEnabled,
            onChanged: _busy ? null : _toggle,
          ),
          if (settings.reminderEnabled)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule_outlined),
              title: Text(l10n.reminderTime),
              trailing: Text(_clock(settings.reminderMinutes)),
              onTap: _busy ? null : _pickTime,
            ),
        ],
      ),
    );
  }
}


/// Contact by market and the rate button. Arabic UI: WhatsApp first with
/// the development-services message. English UI: support email first,
/// WhatsApp secondary with an app-support message. The number is never
/// shown as text.
class _ContactSection extends ConsumerWidget {
  const _ContactSection();

  Future<void> _rate(BuildContext context) async {
    final review = InAppReview.instance;
    try {
      if (await review.isAvailable()) {
        await review.requestReview().timeout(const Duration(seconds: 3));
        return;
      }
    } catch (_) {
      // Fall through to the store page: the button must always respond.
    }
    final url = defaultTargetPlatform == TargetPlatform.iOS
        ? AppConfig.appStoreUrl
        : AppConfig.playStoreUrl;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final emailTile = ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.mail_outline),
      title: Text(l10n.contactEmail),
      subtitle: const Text(AppConfig.supportEmail),
      onTap: () => launchUrl(Uri.parse(AppConfig.supportEmailUrl(l10n.appName))),
    );
    final whatsappTile = ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.chat_outlined),
      title: Text(l10n.contactWhatsapp),
      onTap: () => launchUrl(
        Uri.parse(AppConfig.whatsappUrl(arabic: arabic, appName: l10n.appName)),
        mode: LaunchMode.externalApplication,
      ),
    );
    return SectionCard(
      title: l10n.contactTitle,
      child: Column(
        children: [
          if (arabic) ...[whatsappTile, emailTile] else ...[emailTile, whatsappTile],
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.star_outline),
            title: Text(l10n.rateApp),
            onTap: () => _rate(context),
          ),
        ],
      ),
    );
  }
}
