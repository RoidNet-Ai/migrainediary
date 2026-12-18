import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../ui/fmt.dart';
import '../ui/theme.dart';

class RedFlagsPage extends StatelessWidget {
  const RedFlagsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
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
        padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.xxl),
        children: [
          Container(
            padding: const EdgeInsets.all(Gap.xl),
            decoration: BoxDecoration(
              color: scheme.error,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded,
                    color: scheme.onError, size: 30),
                const SizedBox(height: Gap.m),
                Text(
                  l10n.redFlagsTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(color: scheme.onError),
                ),
                const SizedBox(height: Gap.s),
                Text(
                  l10n.redFlagsIntro,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onError.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.l),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: Gap.l, vertical: Gap.s),
              child: Column(
                children: [
                  for (var i = 0; i < flags.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: Gap.m),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 34,
                            child: Text(
                              latinDigits(
                                  (i + 1).toString().padLeft(2, '0')),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: accentCoral,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(flags[i],
                                style: theme.textTheme.bodyLarge),
                          ),
                        ],
                      ),
                    ),
                    if (i != flags.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: Gap.m),
          Text(l10n.redFlagQuote, style: theme.textTheme.bodySmall),
          const SizedBox(height: Gap.l),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: '112')),
              icon: const Icon(Icons.call),
              label: Text(l10n.redFlagsAction),
            ),
          ),
          const SizedBox(height: Gap.l),
          Text(l10n.notDiagnosis, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
