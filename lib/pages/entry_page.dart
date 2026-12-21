import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/repository.dart';
import '../data/vocab.dart';
import '../l10n/app_localizations.dart';
import '../ui/clock.dart';
import '../ui/theme.dart';
import '../ui/art.dart';
import '../ui/fmt.dart';
import '../ui/motion.dart';
import '../ui/widgets.dart';

class EntryPage extends ConsumerStatefulWidget {
  const EntryPage({super.key, this.attack});

  final Attack? attack;

  @override
  ConsumerState<EntryPage> createState() => _EntryPageState();
}

class _EntryPageState extends ConsumerState<EntryPage> {
  late int _severity;
  late DateTime _start;
  DateTime? _end;
  late List<String> _symptoms;
  late List<String> _triggers;
  late List<MedicineDose> _medicines;
  late MenstrualLink _menstrual;
  late TextEditingController _notes;
  bool _ongoing = true;
  bool _saving = false;
  bool _saved = false;

  bool get _isNew => widget.attack == null;

  @override
  void initState() {
    super.initState();
    final a = widget.attack;
    _severity = a?.severity ?? 5;
    _start = a?.start ?? AppClock.now();
    _end = a?.end;
    _ongoing = _end == null;
    _symptoms = [...?a?.symptoms];
    _triggers = [...?a?.triggers];
    _medicines = [...?a?.medicines];
    _menstrual = a?.menstrual ?? MenstrualLink.none;
    _notes = TextEditingController(text: a?.notes ?? '');
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l10n.newEntry : l10n.editEntry),
        actions: [
          if (!_isNew)
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(context, l10n),
            ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SectionCard(
            title: l10n.severity,
            child: Center(
              child: SeverityDial(
                value: _severity,
                onChanged: (v) => setState(() => _severity = v),
                label: _severityLabel(l10n, _severity),
                caption: l10n.severityHint,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: l10n.duration,
            child: Column(
              children: [
                _TimeRow(
                  label: l10n.startTime,
                  value: '${fullDate(context, _start)}  ${clockTime(_start)}',
                  onTap: () => _pickDateTime(context, _start, true),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.stillOngoing),
                  value: _ongoing,
                  onChanged: (v) => setState(() {
                    _ongoing = v;
                    if (!v && _end == null) {
                      _end = _start.add(const Duration(hours: 4));
                    }
                  }),
                ),
                if (!_ongoing)
                  _TimeRow(
                    label: l10n.endTime,
                    value:
                        '${fullDate(context, _end!)}  ${clockTime(_end!)}',
                    onTap: () => _pickDateTime(context, _end!, false),
                  ),
                if (!_ongoing) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final h in const [1, 2, 4, 8, 12, 24])
                        ActionChip(
                          label: Text(l10n.durationHours(h)),
                          onPressed: () => setState(
                              () => _end = _start.add(Duration(hours: h))),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: l10n.symptoms,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.symptomsHint, style: theme.textTheme.bodySmall),
                const SizedBox(height: 10),
                TermChips(
                  terms: kSymptoms,
                  selected: _symptoms,
                  arabic: arabic,
                  onToggle: (id) => setState(() => _symptoms = _toggle(_symptoms, id)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: l10n.medicines,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.medicinesHint, style: theme.textTheme.bodySmall),
                const SizedBox(height: 10),
                for (final m in _medicines)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(_medicineLabel(m, arabic)),
                    subtitle: Text(
                      [
                        if (m.dose.isNotEmpty) m.dose,
                        m.prescribed ? l10n.prescribed : l10n.overTheCounter,
                      ].join('  ·  '),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: l10n.remove,
                      onPressed: () => setState(
                          () => _medicines = [..._medicines]..remove(m)),
                    ),
                  ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in kMedicines.take(6))
                      ActionChip(
                        label: Text(t.label(arabic)),
                        onPressed: () => setState(() => _medicines = [
                              ..._medicines,
                              MedicineDose(termId: t.id),
                            ]),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 18),
                      label: Text(l10n.addMedicine),
                      onPressed: () => _addMedicine(context, arabic),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: l10n.triggers,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.triggersHint, style: theme.textTheme.bodySmall),
                const SizedBox(height: 10),
                TermChips(
                  terms: kTriggers,
                  selected: _triggers,
                  arabic: arabic,
                  onToggle: (id) => setState(() => _triggers = _toggle(_triggers, id)),
                ),
              ],
            ),
          ),
          if (settings.trackMenstrual) ...[
            const SizedBox(height: 12),
            SectionCard(
              title: l10n.menstrual,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.menstrualHint,
                      style: theme.textTheme.bodySmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final link in MenstrualLink.values)
                        ChoiceChip(
                          label: Text(_menstrualLabel(l10n, link)),
                          selected: _menstrual == link,
                          onSelected: (_) =>
                              setState(() => _menstrual = link),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          SectionCard(
            title: l10n.notes,
            child: TextField(
              controller: _notes,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(hintText: l10n.notesHint),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: PressableScale(
              child: FilledButton(
                onPressed: _saving ? null : () => _save(context, l10n),
                child: Text(l10n.save),
              ),
            ),
          ),
        ],
          ),
          if (_saved)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.06),
                child: Center(
                  child: SaveFlash(
                    message: l10n.saved,
                    onDone: () {
                      if (mounted) context.go('/');
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _save(BuildContext context, AppLocalizations l10n) async {
    setState(() => _saving = true);
    final now = AppClock.now();
    final attack = Attack(
      id: widget.attack?.id ?? 'a${now.microsecondsSinceEpoch}',
      start: _start,
      end: _ongoing ? null : (_end ?? _start),
      severity: _severity,
      symptoms: _symptoms,
      medicines: _medicines,
      triggers: _triggers,
      menstrual: _menstrual,
      notes: _notes.text.trim(),
    );
    await ref.read(diaryProvider.notifier).saveAttack(attack);
    if (!context.mounted) return;
    // The earned moment: a check that draws itself, then the diary. Nothing
    // moves at all when the system asks for reduced motion.
    if (Motion.reduced(context)) {
      context.go('/');
    } else {
      setState(() => _saved = true);
    }
  }

  Future<void> _confirmDelete(
      BuildContext context, AppLocalizations l10n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteEntryTitle),
        content: Text(l10n.deleteEntryBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.delete)),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(diaryProvider.notifier).deleteAttack(widget.attack!.id);
    if (!context.mounted) return;
    context.go('/');
  }

  Future<void> _pickDateTime(
      BuildContext context, DateTime initial, bool isStart) async {
    final l10n = AppLocalizations.of(context)!;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: AppClock.now().add(const Duration(days: 1)),
      helpText: isStart ? l10n.startTime : l10n.endTime,
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (!context.mounted) return;
    final value = DateTime(date.year, date.month, date.day,
        time?.hour ?? initial.hour, time?.minute ?? initial.minute);
    setState(() {
      if (isStart) {
        _start = value;
        if (_end != null && _end!.isBefore(_start)) {
          _end = _start.add(const Duration(hours: 4));
        }
      } else {
        _end = value.isBefore(_start) ? _start.add(const Duration(hours: 1)) : value;
      }
    });
  }

  Future<void> _addMedicine(BuildContext context, bool arabic) async {
    final l10n = AppLocalizations.of(context)!;
    String termId = 'other';
    final nameController = TextEditingController();
    final doseController = TextEditingController();
    var prescribed = false;
    final result = await showDialog<MedicineDose>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(l10n.addMedicine),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: termId,
                  decoration: InputDecoration(labelText: l10n.medicineName),
                  items: [
                    for (final t in kMedicines)
                      DropdownMenuItem(value: t.id, child: Text(t.label(arabic))),
                  ],
                  onChanged: (v) => setLocal(() => termId = v ?? 'other'),
                ),
                const SizedBox(height: 10),
                if (termId == 'other')
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(labelText: l10n.medicineName),
                  ),
                const SizedBox(height: 10),
                TextField(
                  controller: doseController,
                  decoration: InputDecoration(labelText: l10n.dose),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.prescribed),
                  value: prescribed,
                  onChanged: (v) => setLocal(() => prescribed = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel)),
            FilledButton(
              onPressed: () => Navigator.pop(
                ctx,
                MedicineDose(
                  termId: termId,
                  customName: nameController.text.trim(),
                  dose: doseController.text.trim(),
                  prescribed: prescribed,
                ),
              ),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    doseController.dispose();
    if (result == null) return;
    setState(() => _medicines = [..._medicines, result]);
  }

  static List<String> _toggle(List<String> list, String id) {
    final next = [...list];
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    return next;
  }

  static String _severityLabel(AppLocalizations l10n, int s) {
    if (s <= 3) return l10n.severityMild;
    if (s <= 6) return l10n.severityModerate;
    return l10n.severitySevere;
  }

  static String _menstrualLabel(AppLocalizations l10n, MenstrualLink link) =>
      switch (link) {
        MenstrualLink.none => l10n.menstrualNone,
        MenstrualLink.before => l10n.menstrualBefore,
        MenstrualLink.during => l10n.menstrualDuring,
        MenstrualLink.after => l10n.menstrualAfter,
        MenstrualLink.unsure => l10n.menstrualUnsure,
      };

  static String _medicineLabel(MedicineDose m, bool arabic) {
    final term = termById(kMedicines, m.termId);
    if (term == null) return m.customName;
    if (term.id == 'other' && m.customName.isNotEmpty) return m.customName;
    return term.label(arabic);
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({required this.label, required this.value, required this.onTap});

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            // A narrow phone with a long Arabic label must not push the value
            // off the row: the label gives way, the value never disappears.
            Expanded(
              flex: 2,
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const SizedBox(width: Gap.s),
            // The value gets the larger share and may wrap: a date cut in half
            // is worse than a label that shortens.
            Flexible(
              flex: 3,
              child: Text(
                value,
                textAlign: TextAlign.end,
                maxLines: 2,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.edit_calendar_outlined, size: 18),
          ],
        ),
      ),
    );
  }
}
