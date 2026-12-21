import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/midas.dart';
import '../data/models.dart';
import '../data/repository.dart';
import '../l10n/app_localizations.dart';
import '../ui/art.dart';
import '../ui/clock.dart';
import '../ui/fmt.dart';
import '../ui/motion.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// The MIDAS questionnaire, one screen.
///
/// Seven numbers, five of them scored. The grade appears as they change, so
/// nobody has to press a button to find out what they answered, and the app
/// never says what the grade means for them: it puts the band on the report and
/// lets the doctor read it.
class MidasPage extends ConsumerStatefulWidget {
  const MidasPage({super.key, this.existing});

  final MidasEntry? existing;

  @override
  ConsumerState<MidasPage> createState() => _MidasPageState();
}

class _MidasPageState extends ConsumerState<MidasPage> {
  late List<int> _days;
  late int _headacheDays;
  late int _intensity;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _days = List<int>.from(e?.days ?? const [0, 0, 0, 0, 0]);
    while (_days.length < 5) {
      _days.add(0);
    }
    _headacheDays = e?.headacheDays ?? 0;
    _intensity = e?.intensity ?? 0;
  }

  int get _score => _days.fold(0, (a, b) => a + b);

  Future<void> _save(AppLocalizations l10n) async {
    setState(() => _saving = true);
    final entry = MidasEntry(
      id: widget.existing?.id ??
          'm${AppClock.now().microsecondsSinceEpoch}',
      date: AppClock.now(),
      days: _days,
      headacheDays: _headacheDays,
      intensity: _intensity,
    );
    await ref.read(diaryProvider.notifier).saveMidas(entry);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.midasSaved)));
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final questions = [
      l10n.midasQ1,
      l10n.midasQ2,
      l10n.midasQ3,
      l10n.midasQ4,
      l10n.midasQ5,
    ];
    final grade = gradeForScore(_score);
    final gradeLabel = switch (grade) {
      MidasGrade.i => l10n.midasGradeI,
      MidasGrade.ii => l10n.midasGradeII,
      MidasGrade.iii => l10n.midasGradeIII,
      MidasGrade.iv => l10n.midasGradeIV,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.midasTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.xxl),
        children: [
          Text(l10n.midasIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: Gap.l),
          for (var i = 0; i < questions.length; i++) ...[
            _QuestionCard(
              index: i + 1,
              question: questions[i],
              value: _days[i],
              max: 92,
              onChanged: (v) => setState(() => _days[i] = v),
            ),
            const SizedBox(height: Gap.m),
          ],
          _QuestionCard(
            index: 0,
            letter: 'A',
            question: l10n.midasQA,
            value: _headacheDays,
            max: 92,
            note: l10n.midasNotScored,
            onChanged: (v) => setState(() => _headacheDays = v),
          ),
          const SizedBox(height: Gap.m),
          _QuestionCard(
            index: 0,
            letter: 'B',
            question: l10n.midasQB,
            value: _intensity,
            max: 10,
            note: l10n.midasNotScored,
            onChanged: (v) => setState(() => _intensity = v),
          ),
          const SizedBox(height: Gap.l),
          _ResultCard(
            score: _score,
            grade: romanForGrade(grade),
            gradeLabel: gradeLabel,
            scoreLabel: l10n.midasScore,
            gradeTitle: l10n.midasGrade,
          ),
          const SizedBox(height: Gap.m),
          SectionCard(
            title: l10n.midasGrade,
            child: BandScale(
              score: _score,
              labelFor: (i) => const ['I', 'II', 'III', 'IV'][i],
            ),
          ),
          const SizedBox(height: Gap.l),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : () => _save(l10n),
              child: Text(l10n.midasSave),
            ),
          ),
          const SizedBox(height: Gap.m),
          Text(
            l10n.midasSourceNote,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.index,
    required this.question,
    required this.value,
    required this.max,
    required this.onChanged,
    this.letter,
    this.note,
  });

  final int index;
  final String question;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;
  final String? letter;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  letter ?? '$index',
                  style: theme.textTheme.labelMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: Gap.s),
              Expanded(child: Text(question, style: theme.textTheme.bodyMedium)),
            ],
          ),
          const SizedBox(height: Gap.m),
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: value > 0 ? () => onChanged(value - 1) : null,
                icon: const Icon(Icons.remove),
                tooltip: '-',
              ),
              Expanded(
                child: Center(
                  child: AnimatedCount(
                    value: value.toDouble(),
                    builder: (context, v) => Text(
                      num_(v),
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
              IconButton.filledTonal(
                onPressed: value < max ? () => onChanged(value + 1) : null,
                icon: const Icon(Icons.add),
                tooltip: '+',
              ),
            ],
          ),
          if (note != null)
            Text(
              note!,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.score,
    required this.grade,
    required this.gradeLabel,
    required this.scoreLabel,
    required this.gradeTitle,
  });

  final int score;
  final String grade;
  final String gradeLabel;
  final String scoreLabel;
  final String gradeTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: heroCardColor(scheme),
      child: Padding(
        padding: const EdgeInsets.all(Gap.l),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(scoreLabel,
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: Colors.white70)),
                  AnimatedCount(
                    value: score.toDouble(),
                    builder: (context, v) => Text(
                      num_(v),
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(gradeTitle,
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: Colors.white70)),
                  Text(
                    grade,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: accentCoral,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    gradeLabel,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
