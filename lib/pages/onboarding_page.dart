import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repository.dart';
import '../l10n/app_localizations.dart';
import '../ui/motion.dart';
import '../ui/theme.dart';

/// Three pages, once, before the diary.
///
/// Each page answers one question a person actually has in the first ten
/// seconds: what do I do, how long before it is useful, and what happens to my
/// data. Nothing here promises a diagnosis, and the third page says plainly
/// that the red-flag screen quotes a guideline rather than judging symptoms.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final settings = ref.read(settingsProvider);
    await ref
        .read(diaryProvider.notifier)
        .updateSettings(settings.copyWith(onboarded: true));
  }

  void _next(int pages) {
    if (_page == pages - 1) {
      _finish();
      return;
    }
    final duration = Motion.of(context, Motion.medium);
    if (duration == Duration.zero) {
      // Reduce-motion: a cut, not a slide.
      _controller.jumpToPage(_page + 1);
      return;
    }
    _controller.nextPage(duration: duration, curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final pages = <_Intro>[
      _Intro(
        title: l10n.onb1Title,
        body: l10n.onb1Body,
        art: const _TapArt(),
      ),
      _Intro(
        title: l10n.onb2Title,
        body: l10n.onb2Body,
        art: const _WeeksArt(),
      ),
      _Intro(
        title: l10n.onb3Title,
        body: l10n.onb3Body,
        art: const _PrivateArt(),
      ),
    ];
    final last = _page == pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, 0),
                child: TextButton(
                  onPressed: last ? null : _finish,
                  child: Text(last ? '' : l10n.onbSkip),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: pages.length,
                itemBuilder: (context, i) => _PageBody(intro: pages[i]),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < pages.length; i++)
                  AnimatedContainer(
                    duration: Motion.of(context, Motion.fast),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _page ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page
                          ? theme.colorScheme.primary
                          : theme.colorScheme.primary.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.l, Gap.l, Gap.l, Gap.l),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _next(pages.length),
                  child: Text(last ? l10n.onbStart : l10n.onbNext),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Intro {
  const _Intro({required this.title, required this.body, required this.art});

  final String title;
  final String body;
  final Widget art;
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.intro});

  final _Intro intro;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: SizedBox(height: 200, child: intro.art)),
          const SizedBox(height: Gap.xl),
          Text(intro.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: Gap.s),
          Text(
            intro.body,
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// One tap: a filled circle inside rings that breathe, the same motif the home
/// screen uses, so the first page teaches the gesture before the app asks for
/// it.
class _TapArt extends StatelessWidget {
  const _TapArt();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BreathingRings(
      period: const Duration(seconds: 6),
      child: Center(
        child: Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: heroCardColor(scheme),
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withValues(alpha: 0.28),
                blurRadius: 40,
                spreadRadius: 6,
              ),
            ],
          ),
          child: const Icon(Icons.touch_app_outlined,
              color: Colors.white, size: 64),
        ),
      ),
    );
  }
}

/// Eight weeks as fifty-six squares, filling, with the last row coral. It says
/// the duration without a sentence.
class _WeeksArt extends StatelessWidget {
  const _WeeksArt();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SizedBox(
        width: 260,
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < 56; i++)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Motion.of(context, Motion.slow + Duration(
                  milliseconds: 18 * i,
                )),
                curve: Curves.easeOutCubic,
                builder: (context, t, _) => Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: (i >= 49 ? accentCoral : scheme.primary)
                        .withValues(alpha: 0.18 + 0.72 * t),
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A phone with a closed lock, and nothing going out of it.
class _PrivateArt extends StatelessWidget {
  const _PrivateArt();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Container(
        width: 118,
        height: 190,
        decoration: BoxDecoration(
          color: heroCardColor(scheme),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: scheme.primary.withValues(alpha: 0.22),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, color: Colors.white, size: 52),
            const SizedBox(height: Gap.m),
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
