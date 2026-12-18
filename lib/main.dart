import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'monetization/purchases.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The store path warms up in the background. It never blocks the first
  // frame, and with no key configured it does nothing at all. Ads wait until
  // a screen actually wants one, so a cold launch never opens on a consent
  // dialog before the person has seen the diary.
  unawaited(PurchasesService.start());
  runApp(const ProviderScope(child: MigraineApp()));
}
