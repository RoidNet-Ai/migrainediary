import 'package:flutter/material.dart';

import 'motion.dart';

import '../data/vocab.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.title,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final String? title;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = Card(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(
                title!,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
    // A card settles into place the first time it is built: an 8px rise and a
    // fade, both on the compositor, so a long report or settings page reads as
    // arriving rather than appearing. Under reduce-motion it is simply there.
    final duration = Motion.of(context, const Duration(milliseconds: 240));
    if (duration == Duration.zero) return card;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 8 * (1 - t)), child: child),
      ),
      child: card,
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.compact = false,
  });

  final String value;
  final String label;

  /// Long values, such as a duration, take the smaller style so one tile does
  /// not tower over the rest of the row.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: (compact ? theme.textTheme.titleMedium : theme.textTheme.headlineSmall)?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: theme.textTheme.bodySmall, maxLines: 2),
      ],
    );
  }
}

/// Multi-select over a fixed vocabulary. Chips are big enough to hit with one
/// thumb while a headache is happening.
class TermChips extends StatelessWidget {
  const TermChips({
    super.key,
    required this.terms,
    required this.selected,
    required this.arabic,
    required this.onToggle,
    this.maxHeight,
  });

  final List<Term> terms;
  final List<String> selected;
  final bool arabic;
  final void Function(String id) onToggle;
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    final chips = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final t in terms)
          FilterChip(
            label: Text(t.label(arabic)),
            selected: selected.contains(t.id),
            onSelected: (_) => onToggle(t.id),
          ),
      ],
    );
    if (maxHeight == null) return chips;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight!),
      child: SingleChildScrollView(child: chips),
    );
  }
}
