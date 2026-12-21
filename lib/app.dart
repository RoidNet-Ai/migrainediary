import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'data/models.dart';
import 'data/repository.dart';
import 'l10n/app_localizations.dart';
import 'pages/calendar_page.dart';
import 'pages/entry_page.dart';
import 'pages/home_page.dart';
import 'pages/insights_page.dart';
import 'pages/midas_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/paywall_page.dart';
import 'pages/red_flags_page.dart';
import 'pages/report_page.dart';
import 'pages/settings_page.dart';
import 'pages/sources_page.dart';
import 'monetization/ad_slots.dart';
import 'reminders/reminders.dart';
import 'ui/motion.dart';
import 'ui/theme.dart';

/// Screens arrive rather than cut, and the transition is a fade with a short
/// rise, which reads as calm and costs one composited layer.
CustomTransitionPage<void> _page(Widget child, GoRouterState state) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: Motion.medium,
    reverseTransitionDuration: Motion.fast,
    child: child,
    transitionsBuilder: (context, animation, secondary, child) {
      if (Motion.reduced(context)) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

GoRouter _buildRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', pageBuilder: (context, state) => _page(const RootGate(), state)),
    GoRoute(
      path: '/entry',
      builder: (context, state) =>
          EntryPage(attack: state.extra is Attack ? state.extra as Attack : null),
    ),
    GoRoute(path: '/calendar', pageBuilder: (context, state) => _page(const CalendarPage(), state)),
    GoRoute(path: '/report', pageBuilder: (context, state) => _page(const ReportPage(), state)),
    GoRoute(path: '/redflags', pageBuilder: (context, state) => _page(const RedFlagsPage(), state)),
    GoRoute(path: '/sources', pageBuilder: (context, state) => _page(const SourcesPage(), state)),
    GoRoute(path: '/settings', pageBuilder: (context, state) => _page(const SettingsPage(), state)),
    GoRoute(path: '/support', pageBuilder: (context, state) => _page(const PaywallPage(), state)),
    GoRoute(path: '/support-discount', pageBuilder: (context, state) => _page(const PaywallPage(discount: true), state)),
    GoRoute(path: '/midas', pageBuilder: (context, state) => _page(const MidasPage(), state)),
    GoRoute(path: '/insights', pageBuilder: (context, state) => _page(const InsightsPage(), state)),
  ],
);

class MigraineApp extends ConsumerStatefulWidget {
  const MigraineApp({super.key});

  @override
  ConsumerState<MigraineApp> createState() => _MigraineAppState();
}

class _MigraineAppState extends ConsumerState<MigraineApp>
    with WidgetsBindingObserver {
  bool _wasBackgrounded = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _wasBackgrounded = true;
    } else if (state == AppLifecycleState.resumed && _wasBackgrounded) {
      _wasBackgrounded = false;
      // App-open only on return from background, never on cold launch.
      AppOpenAds.onResumed();
    }
  }
  // One router per app instance: a shared one would carry the last screen from
  // one run into the next, which is wrong in a test and wrong after a restart.
  late final GoRouter _router = _buildRouter();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // A reminder that was on stays on across a restart or an app update: the
    // schedule lives in the phone, and a reinstall clears it while the setting
    // in the diary survives a restore.
    WidgetsBinding.instance.addPostFrameCallback((_) => _resyncReminder());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _resyncReminder() async {
    try {
      final data = await ref.read(diaryProvider.future);
      if (!data.settings.reminderEnabled) return;
      final l10n =
          lookupAppLocalizations(Locale(data.settings.effectiveArabic(WidgetsBinding.instance.platformDispatcher.locale.languageCode) ? 'ar' : 'en'));
      await ref.read(remindersProvider).scheduleDaily(
            minutes: data.settings.reminderMinutes,
            title: l10n.reminderTitle,
            body: l10n.reminderBody,
          );
    } catch (_) {
      // No reminder surface, or no permission: the diary still works.
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    // Until the person picks a language, follow the phone. An Arabic phone
    // opens in Arabic; a Turkish or English phone opens in English rather than
    // in a language its owner did not choose.
    final arabic = settings.effectiveArabic(
        WidgetsBinding.instance.platformDispatcher.locale.languageCode);
    final locale = Locale(arabic ? 'ar' : 'en');
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      routerConfig: _router,
    );
  }
}

/// The first screen: the three intro pages once, then the diary. A returning
/// person never sees the intro flash, because the gate waits for the stored
/// settings instead of deciding on the defaults.
class RootGate extends ConsumerWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(diaryProvider);
    // Checked before the loading branch: a provider that carries an error while
    // still reporting loading would otherwise show a blank screen and no reason.
    if (async.hasError && async.error is DiaryVersionException) {
      return const _RefusedDocument();
    }
    return async.when(
      loading: () => const Scaffold(body: SizedBox.shrink()),
      // A document from a newer build is refused whole: the app says so and
      // opens nothing, because reading part of it and then saving would write
      // the missing part away.
      error: (e, _) =>
          e is DiaryVersionException ? const _RefusedDocument() : const HomePage(),
      data: (data) =>
          data.settings.onboarded ? const HomePage() : const OnboardingPage(),
    );
  }
}

/// Shown instead of the diary when the file on the phone was written by a newer
/// version of the app. Nothing is read, nothing is written, and the way out is
/// an update.
class _RefusedDocument extends StatelessWidget {
  const _RefusedDocument();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.system_update_alt,
                  size: 40, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(l10n.backupNewerTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              Text(l10n.backupNewerBody, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
