import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/repository.dart';
import '../data/stats.dart';
import '../l10n/app_localizations.dart';
import '../monetization/ad_slots.dart';
import '../monetization/purchases.dart';
import '../ui/clock.dart';
import '../ui/art.dart';
import '../ui/fmt.dart';
import '../ui/motion.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final async = ref.watch(diaryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          IconButton(
            tooltip: l10n.redFlags,
            icon: Icon(Icons.health_and_safety_outlined,
                color: theme.colorScheme.error),
            onPressed: () => context.push('/redflags'),
          ),
          const SizedBox(width: Gap.s),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AdFooter(),
          NavigationBar(
            height: 60,
            selectedIndex: 0,
            onDestinationSelected: (i) {
              if (i == 1) context.push('/calendar');
              if (i == 2) context.push('/report');
              if (i == 3) context.push('/settings');
            },
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.home_outlined), label: l10n.homeTab),
              NavigationDestination(
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: l10n.viewCalendar),
              NavigationDestination(
                  icon: const Icon(Icons.description_outlined),
                  label: l10n.reportTitle),
              NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  label: l10n.settings),
            ],
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) {
          final now = AppClock.now();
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
            padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.xxl),
            children: [
              if (ongoing.isNotEmpty) ...[
                _OngoingCard(attack: ongoing.first),
                const SizedBox(height: Gap.m),
              ],
              _Hero(
                progress: progress,
                onStart: () => _startAttack(context, ref),
                label: l10n.startAttack,
                hint: l10n.startAttackHint,
              ),
              const SizedBox(height: Gap.m),
              if (attacks.isNotEmpty)
              SectionCard(
                title: l10n.last7Days,
                // Each tile takes an equal third and wraps its label, so a
                // narrow phone never pushes the third one off the card.
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: StatTile(
                            value: num_(week.count),
                            label: l10n.attacksCount)),
                    Expanded(
                        child: StatTile(
                            value: num_(week.headacheDays),
                            label: l10n.daysWithHeadache)),
                    Expanded(
                      child: StatTile(
                        value:
                            attacks.isEmpty ? '0' : num_(week.averageSeverity),
                        label: l10n.averageSeverity,
                      ),
                    ),
                  ],
                ),
              ),
              if (attacks.isEmpty) const _EmptyCard(),
              const SizedBox(height: Gap.m),
              _Shortcuts(
                onCalendar: () => context.push('/calendar'),
                onReport: () => context.push('/report'),
              ),
              const SizedBox(height: Gap.m),
              ValueListenableBuilder<bool>(
                valueListenable: PurchasesService.supporter,
                builder: (context, supporter, _) => supporter
                    ? const SizedBox.shrink()
                    : SectionCard(
                        title: l10n.rewardedTitle,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.rewardedBody),
                            const SizedBox(height: Gap.s),
                            FilledButton.icon(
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
                              icon: const Icon(Icons.play_circle_outline),
                              label: Text(l10n.rewardedButton),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: Gap.m),
              const NativeAdCard(),
              if (attacks.isNotEmpty) ...[
              const SizedBox(height: Gap.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(l10n.recentEntries,
                        style: theme.textTheme.titleMedium),
                  ),
                  TextButton(
                    onPressed: () => context.push('/calendar'),
                    child: Text(l10n.viewCalendar),
                  ),
                ],
              ),
              const SizedBox(height: Gap.s),
              if (attacks.isNotEmpty)
                for (final a in attacks.take(4))
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.s),
                    child: _AttackTile(attack: a, arabic: arabic),
                  ),
              ],
              const SizedBox(height: Gap.l),
              Text(l10n.notMedicalDevice, style: theme.textTheme.bodySmall),
            ],
          );
        },
      ),
    );
  }

  Future<void> _startAttack(BuildContext context, WidgetRef ref) async {
    final now = AppClock.now();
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

/// The first screen a stranger sees: the record, artwork that belongs to this
/// app, and one action. Deep navy so the coral artwork and the white type carry
/// the card, rather than a pale card with decoration fighting the text.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.progress,
    required this.onStart,
    required this.label,
    required this.hint,
  });

  final EightWeekProgress progress;
  final VoidCallback onStart;
  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ink = Colors.white;
    return Card(
      color: heroCardColor(scheme),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: BreathingRings(
              child: CustomPaint(
                painter: AuraPainter(
                progress: progress.percent,
                accent: accentCoral,
                onSurface: ink,
                  intensity: 1.15,
                  showPoint: false,
                  center: const Offset(0.18, 0.12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Gap.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.eightWeekTitle,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(color: ink.withValues(alpha: 0.75)),
                ),
                const SizedBox(height: Gap.m),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Counts up to the new value instead of jumping.
                    AnimatedCount(
                      value: progress.percent * 100,
                      builder: (context, v) => Text(
                        num_(v.round()),
                        style:
                            theme.textTheme.displayLarge?.copyWith(color: ink),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6, left: 2, right: 2),
                      child: Text(
                        '%',
                        style: theme.textTheme.titleLarge
                            ?.copyWith(color: ink.withValues(alpha: 0.8)),
                      ),
                    ),
                    const SizedBox(width: Gap.s),
                    // The label takes what is left and wraps: a longer, more
                    // accurate sentence must not push the card sideways.
                    Expanded(
                      child: Text(
                        l10n.daysLogged(progress.daysLogged, kEightWeeksDays),
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: ink.withValues(alpha: 0.8)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Gap.m),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress.percent),
                    duration: Motion.of(context, Motion.slow),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) => LinearProgressIndicator(
                      value: v,
                      minHeight: 10,
                      backgroundColor: ink.withValues(alpha: 0.18),
                      valueColor: const AlwaysStoppedAnimation(accentCoral),
                    ),
                  ),
                ),
                const SizedBox(height: Gap.l),
                Text(
                  progress.complete
                      ? l10n.readyForDoctor
                      : l10n.daysToGo(progress.daysToGo),
                  style: theme.textTheme.titleMedium?.copyWith(color: ink),
                ),
                const SizedBox(height: Gap.l),
                PressableScale(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: ink,
                      foregroundColor: heroCardColor(scheme),
                    ),
                    onPressed: onStart,
                    icon: const Icon(Icons.add_alert_outlined),
                    label: Text(label),
                  ),
                ),
                const SizedBox(height: Gap.s),
                Text(
                  hint,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: ink.withValues(alpha: 0.72)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// First run: a picture of the habit instead of three zeros.
class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRect(
              child: _DriftingImage(
                semanticLabel: l10n.noEntries,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Gap.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.noEntries, style: theme.textTheme.titleMedium),
                const SizedBox(height: Gap.xs),
                Text(l10n.noEntriesBody, style: theme.textTheme.bodyMedium),
                const SizedBox(height: Gap.m),
                OutlinedButton.icon(
                  onPressed: () => context.push('/entry'),
                  icon: const Icon(Icons.history),
                  label: Text(l10n.logPastAttack),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OngoingCard extends ConsumerWidget {
  const _OngoingCard({required this.attack});

  final Attack attack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final card = Card(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(Gap.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.ongoingAttack,
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: scheme.onErrorContainer),
            ),
            const SizedBox(height: Gap.xs),
            Text(
              l10n.ongoingSince(clockTime(attack.start)),
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onErrorContainer),
            ),
            const SizedBox(height: Gap.m),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.error,
                      foregroundColor: scheme.onError,
                    ),
                    onPressed: () async {
                      await ref
                          .read(diaryProvider.notifier)
                          .saveAttack(attack.copyWith(end: AppClock.now()));
                    },
                    child: Text(l10n.endAttack),
                  ),
                ),
                const SizedBox(width: Gap.s),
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
    // The consequence of the tap: the running attack lands on the screen
    // instead of appearing there. Scale and opacity only, and a cut under
    // reduce-motion.
    final duration = Motion.of(context, Motion.medium);
    if (duration == Duration.zero) return card;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
      ),
      child: card,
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
        const SizedBox(width: Gap.m),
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
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Gap.xl, horizontal: Gap.m),
          child: Column(
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 26),
              const SizedBox(height: Gap.s),
              Text(label, style: theme.textTheme.titleSmall),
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
    final theme = Theme.of(context);
    final duration = attack.end == null
        ? l10n.stillOngoing
        : durationText(l10n, attack.durationUntil(AppClock.now()));
    return Card(
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        onTap: () => context.push('/entry', extra: attack),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.xs),
        title: Text(
          '${dayMonth(context, attack.start)}  ·  ${clockTime(attack.start)}',
          style: theme.textTheme.titleSmall,
        ),
        subtitle: Text(
          '${l10n.severity} ${num_(attack.severity)}/10  ·  $duration',
          style: theme.textTheme.bodySmall,
        ),
        trailing: CircleAvatar(
          radius: 20,
          backgroundColor: _severityColor(context, attack.severity),
          child: Text(
            num_(attack.severity),
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ),
      ),
    );
  }
}

Color _severityColor(BuildContext context, int severity) {
  final scheme = Theme.of(context).colorScheme;
  // The number on the disc is white, so dark mode needs deep fills:
  // tertiary/primary are pale there and the number would vanish.
  if (scheme.brightness == Brightness.dark) {
    if (severity <= 3) return const Color(0xFF14532D);
    if (severity <= 6) return heroCardColor(scheme);
    return const Color(0xFF9C2B1E);
  }
  if (severity <= 3) return scheme.tertiary;
  if (severity <= 6) return scheme.primary;
  return accentCoral;
}

/// The empty-state illustration drifts: a slow zoom from 1.0 to 1.04 and back
/// over twenty seconds. It is one transform on one image layer, so it costs a
/// composited frame rather than a repaint, and it stops when the app is
/// backgrounded. Under reduce-motion the image is still.
class _DriftingImage extends StatefulWidget {
  const _DriftingImage({required this.semanticLabel});

  final String semanticLabel;

  @override
  State<_DriftingImage> createState() => _DriftingImageState();
}

class _DriftingImageState extends State<_DriftingImage>
    with SingleTickerProviderStateMixin, ForegroundTicker {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 20),
  );

  @override
  void initState() {
    super.initState();
    bindForeground(_c);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.stop();
      _c.value = 0;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => Transform.scale(
        scale: 1 + 0.04 * Curves.easeInOutSine.transform(_c.value),
        child: child,
      ),
      child: Image.asset(
        'assets/illustrations/empty_diary.jpg',
        fit: BoxFit.cover,
        semanticLabel: widget.semanticLabel,
      ),
    );
  }
}
