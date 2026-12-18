import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../ui/clock.dart';

class RedFlagsPage extends StatelessWidget {
  const RedFlagsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final flags = [
      l10n.redFlag1,
      l10n.redFlag2,
      l10n.redFlag3,
      l10n.redFlag4,
      l10n.redFlag5,
      l10n.redFlag6,
      l10n.redFlag7,
      l10n.redFlag8,
      l10n.redFlag9,
      l10n.redFlag10,
      l10n.redFlag11,
      l10n.redFlag12,
      l10n.redFlag13,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.redFlags)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        color: scheme.onErrorContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.redFlagsTitle,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.onErrorContainer,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(l10n.redFlagsIntro,
                    style: TextStyle(color: scheme.onErrorContainer)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (final f in flags)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.circle, size: 8, color: scheme.error),
                  const SizedBox(width: 10),
                  Expanded(child: Text(f)),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(l10n.redFlagQuote,
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: scheme.error),
            onPressed: () =>
                launchUrl(Uri(scheme: 'tel', path: '112')),
            icon: const Icon(Icons.call),
            label: Text(l10n.redFlagsAction),
          ),
          const SizedBox(height: 16),
          Text(l10n.notDiagnosis),
        ],
      ),
    );
  }
}
