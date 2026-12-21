import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_config.dart';
import '../l10n/app_localizations.dart';
import '../monetization/purchases.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// One purchase, one price, one screen. No countdown, no crossed-out number,
/// no subscription.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.discount = false});

  /// The discount offer, shown when the first paywall is closed.
  final bool discount;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  bool _busy = false;

  Future<void> _buy() async {
    setState(() => _busy = true);
    final ok = await PurchasesService.buy(discount: widget.discount);
    if (!mounted) return;
    setState(() => _busy = false);
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? l10n.supportThanks : l10n.supportFailed)),
    );
    if (ok) Navigator.of(context).maybePop();
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final ok = await PurchasesService.restore();
    if (!mounted) return;
    setState(() => _busy = false);
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? l10n.supportThanks : l10n.supportFailed)),
    );
    if (ok) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final price = widget.discount
        ? PurchasesService.discountPriceLabel
        : PurchasesService.priceLabel;
    final isSupporter = PurchasesService.supporter.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.discount ? l10n.discountTitle : l10n.supportTitle),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            if (widget.discount) {
              context.go('/');
            } else {
              context.pushReplacement('/support-discount');
            }
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.xxl),
        children: [
          Text(widget.discount ? l10n.discountLead : l10n.supportLead,
              style: theme.textTheme.titleMedium),
          const SizedBox(height: Gap.xs),
          Text(
            l10n.supportOneTime,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: Gap.l),
          SectionCard(
            title: l10n.supportPerksTitle,
            child: Column(
              children: [
                _Perk(text: l10n.supportPerk1),
                _Perk(text: l10n.supportPerk2),
                _Perk(text: l10n.supportPerk3),
              ],
            ),
          ),
          const SizedBox(height: Gap.m),
          SectionCard(
            title: l10n.supportFreeTitle,
            child: Text(l10n.supportFreeBody, style: theme.textTheme.bodyMedium),
          ),
          const SizedBox(height: Gap.l),
          if (isSupporter)
            Text(
              l10n.supportThanks,
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: theme.colorScheme.primary),
            )
          else if (!PurchasesService.available || price == null)
            Text(
              l10n.supportUnavailable,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _busy ? null : _buy,
                child: Text(widget.discount ? l10n.discountBuy(price) : l10n.supportBuy(price)),
              ),
            ),
          const SizedBox(height: Gap.s),
          TextButton(
            onPressed: _busy || !PurchasesService.available ? null : _restore,
            child: Text(l10n.supportRestore),
          ),
          Wrap(
            spacing: 16,
            children: [
              TextButton(
                onPressed: () => launchUrl(Uri.parse(AppConfig.termsEn)),
                child: Text(l10n.termsOfUse),
              ),
              TextButton(
                onPressed: () => launchUrl(Uri.parse(AppConfig.privacyEn)),
                child: Text(l10n.privacyPolicy),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Perk extends StatelessWidget {
  const _Perk({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_outline, size: 20, color: scheme.primary),
          const SizedBox(width: Gap.s),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
