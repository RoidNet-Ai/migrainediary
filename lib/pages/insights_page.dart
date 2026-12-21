import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../data/midas.dart';
import '../data/models.dart';
import '../data/repository.dart';
import '../l10n/app_localizations.dart';
import '../monetization/ad_slots.dart';
import '../monetization/purchases.dart';
import '../ui/clock.dart';
import '../ui/fmt.dart';
import '../ui/motion.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// The analysis a supporter pays for: the MIDAS grade over months, and the
/// month-by-month pattern with the medicine count that matters.
///
/// Nothing here diagnoses or predicts. It shows the record the person already
/// made, laid out so a change over time is visible without reading a table.
class InsightsPage extends ConsumerWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder<bool>(
      valueListenable: PurchasesService.supporter,
      builder: (context, supporter, _) => _build(context, ref, supporter),
    );
  }

  Widget _build(BuildContext context, WidgetRef ref, bool supporter) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final async = ref.watch(diaryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.insightsTitle)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) {
          final months = _months(
              data.attacks, AppClock.now(), 6, Localizations.localeOf(context));
          final trend = midasTrend(data.midas);
          return ListView(
            padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.xxl),
            children: [
              Text(l10n.insightsLead, style: theme.textTheme.bodyMedium),
              const SizedBox(height: Gap.l),
              if (supporter) ...[
              SectionCard(
                title: l10n.insightsPattern,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MonthBars(months: months),
                    const SizedBox(height: Gap.m),
                    Text(
                      l10n.insightsPatternNote,
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.m),
              SectionCard(
                title: l10n.insightsMidasTrend,
                child: trend.isEmpty
                    ? Text(l10n.midasNone, style: theme.textTheme.bodyMedium)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _MidasTrend(entries: trend),
                          const SizedBox(height: Gap.m),
                          Text(
                            l10n.insightsMidasNote,
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
              ),
              ],
              if (!supporter) ...[
                SectionCard(
                  title: l10n.insightsLockedTitle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.insightsLockedBody,
                          style: theme.textTheme.bodyMedium),
                      const SizedBox(height: Gap.s),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FilledButton.icon(
                          onPressed: () async {
                            final ok = await RewardedAds.show();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(ok
                                    ? l10n.rewardedThanks
                                    : l10n.rewardedFailed),
                              ),
                            );
                          },
                          icon: const Icon(Icons.play_circle_outline, size: 18),
                          label: Text(l10n.rewardedButton),
                        ),
                      ),
                      const SizedBox(height: Gap.s),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          onPressed: () => context.push('/support'),
                          icon: const Icon(Icons.favorite_outline, size: 18),
                          label: Text(l10n.settingsRemoveAds),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// One column per month: headache days, with the medicine days marked inside
/// the column when they reach the overuse line.
class _MonthBars extends StatelessWidget {
  const _MonthBars({required this.months});

  final List<MonthSummary> months;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxDays = months.fold<int>(1, (m, s) => s.headacheDays > m ? s.headacheDays : m);
    return SizedBox(
      height: 132,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final m in months) ...[
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    num_(m.headacheDays),
                    style: theme.textTheme.labelSmall,
                  ),
                  const SizedBox(height: Gap.xs),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: m.headacheDays / maxDays),
                    duration: Motion.of(context, Motion.slow),
                    curve: Curves.easeOutCubic,
                    builder: (context, t, _) => Container(
                      height: 8 + 72 * t,
                      decoration: BoxDecoration(
                        color: m.overuseLine
                            ? accentCoral
                            : scheme.primary.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: Gap.xs),
                  // Arabic month names are long and the columns are narrow, so
                  // the label scales down rather than being clipped to a letter.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      m.label,
                      maxLines: 1,
                      style: theme.textTheme.labelSmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.s),
          ],
        ],
      ),
    );
  }
}

class _MidasTrend extends StatelessWidget {
  const _MidasTrend({required this.entries});

  final List<MidasEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxScore = entries.fold<int>(1, (m, e) => e.score > m ? e.score : m);
    return Column(
      children: [
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.s),
            child: Row(
              children: [
                SizedBox(
                  width: 58,
                  child: Text(
                    '${e.date.year}-${e.date.month.toString().padLeft(2, '0')}',
                    style: theme.textTheme.labelSmall,
                  ),
                ),
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: e.score / maxScore),
                    duration: Motion.of(context, Motion.slow),
                    curve: Curves.easeOutCubic,
                    builder: (context, t, _) => Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: t.clamp(0.02, 1.0),
                        child: Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: Gap.s),
                SizedBox(
                  width: 56,
                  child: Text(
                    '${e.score} · ${romanForGrade(gradeForScore(e.score))}',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A month's record, as the pattern view needs it.
class MonthSummary {
  const MonthSummary({
    required this.label,
    required this.headacheDays,
    required this.medicineDays,
    required this.overuseLine,
  });

  final String label;
  final int headacheDays;
  final int medicineDays;

  /// True when the month's medicine days reach the point where the app stops
  /// calling it ordinary use. It flags, it never diagnoses.
  final bool overuseLine;
}

List<MonthSummary> _months(
    List<Attack> attacks, DateTime now, int count, Locale locale) {
  final out = <MonthSummary>[];
  for (var i = count - 1; i >= 0; i--) {
    final start = DateTime(now.year, now.month - i, 1);
    final end = DateTime(start.year, start.month + 1, 1);
    final inMonth =
        attacks.where((a) => !a.start.isBefore(start) && a.start.isBefore(end));
    final days = <String>{};
    final medicineDays = <String>{};
    for (final a in inMonth) {
      days.add(dayKey(a.start));
      if (a.medicines.isNotEmpty) medicineDays.add(dayKey(a.start));
    }
    out.add(MonthSummary(
      label: latinDigits(DateFormat('MMM', locale.toString()).format(start)),
      headacheDays: days.length,
      medicineDays: medicineDays.length,
      overuseLine: medicineDays.length >= 10,
    ));
  }
  return out;
}
