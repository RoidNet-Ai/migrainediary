import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/repository.dart';
import '../data/stats.dart';
import '../l10n/app_localizations.dart';
import '../ui/fmt.dart';
import '../ui/widgets.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final arabic = settings.arabic;
    final async = ref.watch(diaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          IconButton(
            tooltip: l10n.redFlags,
            icon: Icon(Icons.health_and_safety_outlined,
                color: Theme.of(context).colorScheme.error),
            onPressed: () => context.push('/redflags'),
          ),
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) {
          final now = DateTime.now();
          final attacks = data.attacks;
          final ongoing = attacks.where((a) => a.ongoing).toList();
          final week = statsFor(
            attacks,
            dayStart(now).subtract(const Duration(days: 6)),
            now.add(const Duration(days: 1)),
            7,
          );
          final progress = EightWeekProgress.of(attacks, now);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              if (ongoing.isNotEmpty) ...[
                _OngoingCard(attack: ongoing.first),
                const SizedBox(height: 12),
              ],
              FilledButton.icon(
                onPressed: () => _startAttack(context, ref),
                icon: const Icon(Icons.add_alert_outlined),
                label: Text(l10n.startAttack),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.startAttackHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              _EightWeekCard(progress: progress),
              const SizedBox(height: 12),
              SectionCard(
                title: l10n.last7Days,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    StatTile(
                      value: num_(week.count),
                      label: l10n.attacksCount,
                    ),
                    StatTile(
                      value: num_(week.headacheDays),
                      label: l10n.daysWithHeadache,
                    ),
                    StatTile(
                      value: attacks.isEmpty
                          ? '0'
                          : num_(week.averageSeverity),
                      label: l10n.averageSeverity,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _Shortcuts(
                onCalendar: () => context.push('/calendar'),
                onReport: () => context.push('/report'),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.recentEntries,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  TextButton(
                    onPressed: () => context.push('/calendar'),
                    child: Text(l10n.viewCalendar),
                  ),
                ],
              ),
              if (attacks.isEmpty)
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.noEntries,
                          style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 6),
                      Text(l10n.noEntriesBody),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => context.push('/entry'),
                        icon: const Icon(Icons.history),
                        label: Text(l10n.logPastAttack),
                      ),
                    ],
                  ),
                )
              else
                for (final a in attacks.take(4))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _AttackTile(attack: a, arabic: arabic),
                  ),
              const SizedBox(height: 8),
              Text(
                l10n.notMedicalDevice,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _startAttack(BuildContext context, WidgetRef ref) async {
    final now = DateTime.now();
    final attack = Attack(
      id: 'a${now.microsecondsSinceEpoch}',
      start: now,
      severity: 5,
    );
    await ref.read(diaryProvider.notifier).saveAttack(attack);
    if (!context.mounted) return;
    context.push('/entry', extra: attack);
  }
}

class _OngoingCard extends ConsumerWidget {
  const _OngoingCard({required this.attack});

  final Attack attack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.ongoingAttack,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onErrorContainer,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.ongoingSince(clockTime(attack.start)),
              style: TextStyle(color: scheme.onErrorContainer),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () async {
                      await ref
                          .read(diaryProvider.notifier)
                          .saveAttack(attack.copyWith(end: DateTime.now()));
                    },
                    child: Text(l10n.endAttack),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.push('/entry', extra: attack),
                    child: Text(l10n.openEntry),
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

class _EightWeekCard extends StatelessWidget {
  const _EightWeekCard({required this.progress});

  final EightWeekProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return SectionCard(
      title: l10n.eightWeekTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (progress.complete)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.readyForDoctor,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onPrimaryContainer,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.readyBody,
                    style: TextStyle(color: scheme.onPrimaryContainer),
                  ),
                ],
              ),
            )
          else
            Text(l10n.daysToGo(progress.daysToGo)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.percent,
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.completion),
              Text(
                '${num_(progress.percent * 100)}%  ·  '
                '${l10n.daysLogged(progress.daysLogged, kEightWeeksDays)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.eightWeekSub,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts({required this.onCalendar, required this.onReport});

  final VoidCallback onCalendar;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: _Shortcut(
            icon: Icons.calendar_month_outlined,
            label: l10n.viewCalendar,
            onTap: onCalendar,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _Shortcut(
            icon: Icons.picture_as_pdf_outlined,
            label: l10n.viewReport,
            onTap: onReport,
          ),
        ),
      ],
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttackTile extends StatelessWidget {
  const _AttackTile({required this.attack, required this.arabic});

  final Attack attack;
  final bool arabic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final duration = attack.end == null
        ? l10n.stillOngoing
        : durationLabel(
            attack.durationUntil(DateTime.now()),
            minutes: l10n.durationMinutes,
            hours: l10n.durationHours,
            hoursMinutes: l10n.durationHoursMinutes,
          );
    return Card(
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onTap: () => context.push('/entry', extra: attack),
        title: Text(
          '${dayMonth(context, attack.start)}  ·  ${clockTime(attack.start)}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text('${l10n.severity} ${num_(attack.severity)}/10  ·  $duration'),
        trailing: CircleAvatar(
          radius: 18,
          backgroundColor: _severityColor(context, attack.severity),
          child: Text(
            num_(attack.severity),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

Color _severityColor(BuildContext context, int severity) {
  final scheme = Theme.of(context).colorScheme;
  if (severity <= 3) return scheme.tertiary;
  if (severity <= 6) return scheme.primary;
  return scheme.error;
}
