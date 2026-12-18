import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/repository.dart';
import '../data/stats.dart';
import '../l10n/app_localizations.dart';
import '../monetization/ad_slots.dart';
import '../ui/clock.dart';
import '../ui/motion.dart';
import '../ui/fmt.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

String _monthLabel(BuildContext context, DateTime month) {
  final locale = Localizations.localeOf(context).languageCode;
  return latinDigits(DateFormat('MMMM y', locale).format(month));
}

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = AppClock.now();
    _month = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(diaryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.viewCalendar)),
      bottomNavigationBar: const AdFooter(),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) {
          final progress = EightWeekProgress.of(data.attacks, AppClock.now());
          final byDay = <String, List<Attack>>{};
          for (final a in data.attacks) {
            byDay.putIfAbsent(dayKey(a.start), () => []).add(a);
          }
          final first = DateTime(_month.year, _month.month, 1);
          final daysInMonth =
              DateTime(_month.year, _month.month + 1, 0).day;
          final leading = (first.weekday - 1) % 7;
          final cells = <Widget>[];
          for (var i = 0; i < leading; i++) {
            cells.add(const SizedBox.shrink());
          }
          for (var d = 1; d <= daysInMonth; d++) {
            final day = DateTime(_month.year, _month.month, d);
            final entries = byDay[dayKey(day)] ?? const <Attack>[];
            final inWindow = progress.windowStart != null &&
                progress.windowEnd != null &&
                !day.isBefore(progress.windowStart!) &&
                day.isBefore(progress.windowEnd!);
            cells.add(_DayCell(
              key: ValueKey('${_month.year}-${_month.month}-$d'),
              index: d,
              day: day,
              count: entries.length,
              severity: entries.isEmpty
                  ? 0
                  : entries
                      .map((a) => a.severity)
                      .reduce((a, b) => a > b ? a : b),
              inWindow: inWindow,
              onTap: () => _openDay(context, day, entries),
            ));
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              SectionCard(
                child: Row(
                  children: [
                    IconButton(
                      tooltip: l10n.previousMonth,
                      onPressed: () => setState(() => _month =
                          DateTime(_month.year, _month.month - 1)),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          _monthLabel(context, _month),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.nextMonth,
                      onPressed: () => setState(() => _month =
                          DateTime(_month.year, _month.month + 1)),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        for (final w in l10n.weekdaysShort.split(' '))
                          Expanded(
                            child: Center(
                              child: Text(w,
                                  style: Theme.of(context).textTheme.bodySmall),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GridView.count(
                      crossAxisCount: 7,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: cells,
                    ),
                    const SizedBox(height: 10),
                    Text(l10n.calendarLegend,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: l10n.eightWeekTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                          value: progress.percent, minHeight: 10),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${num_(progress.percent * 100)}%  ·  '
                      '${l10n.daysLogged(progress.daysLogged, kEightWeeksDays)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (progress.complete) ...[
                      const SizedBox(height: 10),
                      Text(l10n.readyForDoctor,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(l10n.readyBody),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openDay(
      BuildContext context, DateTime day, List<Attack> entries) async {
    final l10n = AppLocalizations.of(context)!;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The day's number leads, carried in from the grid, and the line
            // under it says what the panel is. A caption, not a repeat.
            _DayNumberHero(
              tag: 'day-${dayKey(day)}',
              child: Text(
                num_(day.day),
                style: Theme.of(ctx).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
            Text(
              l10n.entriesOnDay(fullDate(ctx, day)),
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 10),
            if (entries.isEmpty)
              Text(l10n.noEntriesOnDay)
            else
              for (final a in entries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                      '${clockTime(a.start)}  ·  ${l10n.severity} ${num_(a.severity)}'),
                  subtitle: Text(
                    a.end == null
                        ? l10n.stillOngoing
                        : durationLabel(
                            a.durationUntil(AppClock.now()),
                            minutes: l10n.durationMinutes,
                            hours: l10n.durationHours,
                            hoursMinutes: l10n.durationHoursMinutes,
                          ),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push('/entry', extra: a);
                  },
                ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  context.push('/entry', extra: Attack(
                    id: 'a${AppClock.now().microsecondsSinceEpoch}',
                    start: DateTime(day.year, day.month, day.day, 12),
                    severity: 5,
                  ));
                },
                icon: const Icon(Icons.add),
                label: Text(l10n.addOnDay),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.index,
    required this.day,
    required this.count,
    required this.severity,
    required this.inWindow,
    required this.onTap,
  });

  /// The day number, used to stagger the grid in as the month opens.
  final int index;
  final DateTime day;
  final int count;
  final int severity;
  final bool inWindow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isToday = sameDay(day, AppClock.now());
    // The month arrives as a sweep rather than all at once: each cell fades and
    // lifts by two percent, 9ms after the one before it. Both are transform and
    // opacity, so the grid still scrolls at 60fps, and under reduce-motion the
    // whole sweep is a cut.
    final duration = Motion.of(
      context,
      const Duration(milliseconds: 260) + Duration(milliseconds: 9 * index),
    );
    if (duration == Duration.zero) return _cell(context, scheme, isToday);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: 0.4 + 0.6 * t,
        child: Transform.scale(scale: 0.98 + 0.02 * t, child: child),
      ),
      child: _cell(context, scheme, isToday),
    );
  }

  Widget _cell(BuildContext context, ColorScheme scheme, bool isToday) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          // An entry tints its day by severity, so the month reads as a heat
          // map before any number is read.
          color: count > 0
              ? accentCoral.withValues(alpha: 0.18 + 0.07 * severity)
              : inWindow
                  ? scheme.primaryContainer.withValues(alpha: 0.35)
                  : null,
          borderRadius: BorderRadius.circular(12),
          border: isToday ? Border.all(color: scheme.primary, width: 2) : null,
        ),
        child: Center(
          // The number is the thing that travels: tapping a day carries it into
          // the sheet, so the tap and the panel are the same object. Under
          // reduce-motion it is a plain number in both places.
          child: _DayNumberHero(
            tag: 'day-${dayKey(day)}',
            child: Text(
              num_(day.day),
              style: TextStyle(
                fontWeight:
                    count > 0 ? FontWeight.w700 : FontWeight.w400,
                color: count > 0 ? scheme.onSurface : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A shared element that disappears when the person asked for no motion.
class _DayNumberHero extends StatelessWidget {
  const _DayNumberHero({required this.tag, required this.child});

  final String tag;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return child;
    return Hero(
      tag: tag,
      child: Material(color: Colors.transparent, child: child),
    );
  }
}
