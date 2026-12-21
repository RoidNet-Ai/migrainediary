import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/midas.dart';
import '../data/models.dart';
import '../data/overuse.dart';
import '../data/repository.dart';
import '../data/vocab.dart';
import '../l10n/app_localizations.dart';
import '../monetization/ad_slots.dart';
import '../ui/clock.dart';
import '../report/csv.dart';
import '../report/export.dart';
import '../report/report_data.dart';
import '../report/report_pdf.dart';
import '../ui/art.dart';
import '../ui/fmt.dart';
import '../ui/motion.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

enum ReportPeriod { eightWeeks, threeMonths, all }

class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({super.key});

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  ReportPeriod _period = ReportPeriod.eightWeeks;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Warm one full-screen ad while the report is being read. The only moment
    // this app shows one is after the file is already in the person's hands.
    FullscreenAds.preload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final effectiveArabic = Localizations.localeOf(context).languageCode == 'ar';
    final async = ref.watch(diaryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportTitle)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) {
          final now = AppClock.now();
          final (from, days) = switch (_period) {
            ReportPeriod.eightWeeks => (
                dayStart(now).subtract(const Duration(days: 55)),
                56
              ),
            ReportPeriod.threeMonths => (
                dayStart(now).subtract(const Duration(days: 89)),
                90
              ),
            ReportPeriod.all => (DateTime(2000), 3650),
          };
          final bundle = buildBundle(
            attacks: data.attacks,
            from: from,
            to: now.add(const Duration(days: 1)),
            days: days,
            arabic: effectiveArabic,
            now: now,
          );
          final stats = bundle.stats;
          final midas = latestMidas(data.midas);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              SegmentedButton<ReportPeriod>(
                showSelectedIcon: false,
                style: ButtonStyle(
                  textStyle: WidgetStatePropertyAll(
                      Theme.of(context).textTheme.labelMedium),
                ),
                segments: [
                  ButtonSegment(
                      value: ReportPeriod.eightWeeks,
                      label: Text(l10n.last8Weeks)),
                  ButtonSegment(
                      value: ReportPeriod.threeMonths,
                      label: Text(l10n.last3Months)),
                  ButtonSegment(
                      value: ReportPeriod.all, label: Text(l10n.allTime)),
                ],
                selected: {_period},
                onSelectionChanged: (s) => setState(() => _period = s.first),
              ),
              const SizedBox(height: 12),
              SectionCard(
                child: Text(l10n.reportSub,
                    style: Theme.of(context).textTheme.bodySmall),
              ),
              const SizedBox(height: 12),
              _MidasCard(entry: midas),
              const SizedBox(height: 12),
              if (stats.count == 0)
                SectionCard(child: Text(l10n.notEnoughData))
              else ...[
                SectionCard(
                  title: l10n.frequency,
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: StatTile(
                                value: num_(stats.count),
                                label: l10n.totalAttacks),
                          ),
                          Expanded(
                            child: StatTile(
                                value: num_(stats.perWeek),
                                label: l10n.perWeekShort),
                          ),
                          Expanded(
                            child: StatTile(
                                value: num_(stats.averageSeverity),
                                label: l10n.averageSeverity),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: StatTile(
                              compact: true,
                              value:
                                  durationText(l10n, stats.averageDuration),
                              label: l10n.averageDuration,
                            ),
                          ),
                          Expanded(
                            child: StatTile(
                                value: num_(stats.medicineDays),
                                label: l10n.medicineDays),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _OveruseCard(report: bundle.overuse, arabic: effectiveArabic),
                const SizedBox(height: 12),
                SectionCard(
                  title: l10n.perWeekShort,
                  child: WeekBars(
                    counts: _weeklyCounts(bundle, now),
                    maxValue: _weeklyCounts(bundle, now)
                        .fold<int>(1, (m, v) => v > m ? v : m),
                    caption: l10n.weeklyCaption,
                  ),
                ),
                const SizedBox(height: 12),
                _ListCard(
                  title: l10n.topSymptoms,
                  entries: bundle.symptoms
                      .map((e) => MapEntry(
                          termById(kSymptoms, e.$1)?.label(effectiveArabic) ??
                              e.$1,
                          e.$2))
                      .toList(),
                ),
                const SizedBox(height: 12),
                _ListCard(
                  title: l10n.topTriggers,
                  entries: bundle.triggers
                      .map((e) => MapEntry(
                          termById(kTriggers, e.$1)?.label(effectiveArabic) ??
                              e.$1,
                          e.$2))
                      .toList(),
                ),
                if (bundle.menstrual.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _ListCard(
                    title: l10n.menstrualPattern,
                    entries: [
                      for (final e in bundle.menstrual.entries)
                        MapEntry(_menstrualLabel(l10n, e.key), e.value),
                    ],
                  ),
                ],
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _exportPdf(bundle, l10n),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(l10n.exportPdf),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _exportCsv(bundle),
                  icon: const Icon(Icons.table_chart_outlined),
                  label: Text(l10n.exportCsv),
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.notDiagnosis,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          );
        },
      ),
    );
  }

  List<int> _weeklyCounts(ReportBundle bundle, DateTime now) {
    final start = bundle.from;
    final days = now.difference(start).inDays + 1;
    final weeks = (days / 7).ceil().clamp(1, 13);
    final counts = List<int>.filled(weeks, 0);
    for (final a in bundle.stats.attacks) {
      final index = a.start.difference(start).inDays ~/ 7;
      if (index >= 0 && index < weeks) counts[index]++;
    }
    return counts;
  }

  /// The MIDAS line as the PDF prints it: score, band and the day it was
  /// filled in. Null when no questionnaire exists, so the report never carries
  /// an empty score a doctor would have to interpret.
  String? _midasLine(WidgetRef ref) {
    final entry = latestMidas(ref.read(diaryProvider).value?.midas ?? const []);
    if (entry == null) return null;
    final grade = romanForGrade(gradeForScore(entry.score));
    final d = entry.date;
    final date = '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    return '${entry.score}  ·  $grade  ·  $date';
  }

  /// What the PDF prints about medicine: the plain day count the report has
  /// always carried, then the class that reached its own ICHD-3 threshold.
  String _overuseLine(ReportBundle bundle, AppLocalizations l10n) {
    final base = l10n.medicineOveruse(bundle.medicineDaysLastMonth);
    if (bundle.overuse.reached.isEmpty) return base;
    final worst = bundle.overuse.reached.first;
    final detail = l10n.overuseClassLine(
      classLabel(worst.drugClass, arabic: bundle.arabic),
      worst.days,
      worst.threshold,
    );
    return '$base · $detail';
  }

  Future<void> _exportPdf(ReportBundle bundle, AppLocalizations l10n) async {
    setState(() => _busy = true);
    try {
      final now = AppClock.now();
      final bytes = await buildReportPdf(
        bundle: bundle,
        generatedAt: now,
        labels: PdfLabels(
          title: l10n.reportTitle,
          period: l10n.period,
          frequency: l10n.frequency,
          averageSeverity: l10n.averageSeverity,
          averageDuration: l10n.averageDuration,
          totalAttacks: l10n.totalAttacks,
          medicineDays: l10n.medicineDays,
          symptoms: l10n.topSymptoms,
          triggers: l10n.topTriggers,
          medicines: l10n.medicines,
          menstrual: l10n.menstrualPattern,
          footer: l10n.reportFooter,
          notDiagnosis: l10n.notDiagnosis,
          overuse: _overuseLine(bundle, l10n),
          midasLabel: l10n.midasTitle,
          midasValue: _midasLine(ref),
        ),
      );
      await shareBytes(
        bytes: bytes,
        fileName: pdfFileName(now),
        mime: 'application/pdf',
        subject: l10n.reportTitle,
      );
      // The PDF is free and already saved. Only now, and only once a session,
      // is a full-screen ad allowed anywhere near it.
      await FullscreenAds.maybeShow();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportCsv(ReportBundle bundle) async {
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context)!;
    try {
      final now = AppClock.now();
      await shareBytes(
        bytes: Uint8List.fromList(utf8.encode(buildCsv(bundle))),
        fileName: csvFileName(now),
        mime: 'text/csv',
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

  static String _menstrualLabel(AppLocalizations l10n, MenstrualLink link) =>
      switch (link) {
        MenstrualLink.none => l10n.menstrualNone,
        MenstrualLink.before => l10n.menstrualBefore,
        MenstrualLink.during => l10n.menstrualDuring,
        MenstrualLink.after => l10n.menstrualAfter,
        MenstrualLink.unsure => l10n.menstrualUnsure,
      };
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.title, required this.entries});

  final String title;
  final List<MapEntry<String, int>> entries;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      child: entries.isEmpty
          ? const Text('—')
          : Column(
              children: [
                for (final e in entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(e.key)),
                        Text('${num_(e.value)}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

/// The MIDAS grade on the report, with the way to add or update it.
class _MidasCard extends ConsumerWidget {
  const _MidasCard({required this.entry});

  final MidasEntry? entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final e = entry;
    final grade = e == null ? null : gradeForScore(e.score);
    return SectionCard(
      title: l10n.midasTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (e == null)
            Text(l10n.midasNone, style: theme.textTheme.bodyMedium)
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: StatTile(
                      value: '${e.score}', label: l10n.midasScore),
                ),
                Expanded(
                  child: StatTile(
                    value: romanForGrade(grade!),
                    label: l10n.midasGrade,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.xs),
            Text(
              switch (grade) {
                MidasGrade.i => l10n.midasGradeI,
                MidasGrade.ii => l10n.midasGradeII,
                MidasGrade.iii => l10n.midasGradeIII,
                MidasGrade.iv => l10n.midasGradeIV,
              },
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: Gap.s),
          Wrap(
            spacing: Gap.s,
            children: [
              TextButton.icon(
                onPressed: () => context.push('/midas'),
                icon: const Icon(Icons.assignment_outlined, size: 18),
                label: Text(e == null ? l10n.midasAdd : l10n.midasTitle),
              ),
              TextButton.icon(
                onPressed: () => context.push('/insights'),
                icon: const Icon(Icons.insights_outlined, size: 18),
                label: Text(l10n.insightsTitle),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The medicine counter, by class, with each class measured against its own
/// ICHD-3 threshold instead of one flat number.
class _OveruseCard extends StatelessWidget {
  const _OveruseCard({required this.report, required this.arabic});

  final OveruseReport report;
  final bool arabic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SectionCard(
      title: l10n.overuseTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.overuseExplain, style: theme.textTheme.bodySmall),
          const SizedBox(height: Gap.m),
          if (report.counts.isEmpty)
            Text(l10n.overuseNone, style: theme.textTheme.bodyMedium)
          else
            for (final c in report.counts) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.overuseClassLine(
                        classLabel(c.drugClass, arabic: arabic),
                        c.days,
                        c.threshold,
                      ),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  if (c.reached)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: Gap.s, vertical: 2),
                      decoration: BoxDecoration(
                        color: scheme.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l10n.overuseReached,
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: scheme.onErrorContainer),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: Gap.xs),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: c.fraction),
                duration: Motion.of(context, Motion.slow),
                curve: Curves.easeOutCubic,
                builder: (context, t, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: t,
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation(
                        c.reached ? accentCoral : scheme.primary),
                  ),
                ),
              ),
              const SizedBox(height: Gap.m),
            ],
          Text(
            l10n.overuseNotDiagnosis,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: Gap.xs),
          Text(
            l10n.overuseSourceNote,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
