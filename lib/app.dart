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
import 'pages/red_flags_page.dart';
import 'pages/report_page.dart';
import 'pages/settings_page.dart';
import 'pages/sources_page.dart';
import 'ui/theme.dart';

GoRouter _buildRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomePage()),
    GoRoute(
      path: '/entry',
      builder: (context, state) =>
          EntryPage(attack: state.extra is Attack ? state.extra as Attack : null),
    ),
    GoRoute(path: '/calendar', builder: (context, state) => const CalendarPage()),
    GoRoute(path: '/report', builder: (context, state) => const ReportPage()),
    GoRoute(path: '/redflags', builder: (context, state) => const RedFlagsPage()),
    GoRoute(path: '/sources', builder: (context, state) => const SourcesPage()),
    GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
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
    final locale = Locale(settings.arabic ? 'ar' : 'en');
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
