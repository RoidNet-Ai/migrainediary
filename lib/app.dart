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
    GoRoute(path: '/midas', pageBuilder: (context, state) => _page(const MidasPage(), state)),
    GoRoute(path: '/insights', pageBuilder: (context, state) => _page(const InsightsPage(), state)),
  ],
);

class MigraineApp extends ConsumerStatefulWidget {
  const MigraineApp({super.key});

  @override
  ConsumerState<MigraineApp> createState() => _MigraineAppState();
}

class _MigraineAppState extends ConsumerState<MigraineApp> {
  // One router per app instance: a shared one would carry the last screen from
  // one run into the next, which is wrong in a test and wrong after a restart.
  late final GoRouter _router = _buildRouter();

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    // Until the person picks a language, follow the phone. An Arabic phone
    // opens in Arabic; a Turkish or English phone opens in English rather than
    // in a language its owner did not choose.
    final arabic = settings.localeChosen
        ? settings.arabic
        : WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'ar';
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
    return async.when(
      loading: () => const Scaffold(body: SizedBox.shrink()),
      error: (e, _) => const HomePage(),
      data: (data) =>
          data.settings.onboarded ? const HomePage() : const OnboardingPage(),
    );
  }
}
