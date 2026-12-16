import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/actions.dart';
import '../app/skin.dart';
import '../app/today.dart';
import '../data/item_repository.dart';
import '../domain/day.dart';
import '../domain/habit.dart';
import '../domain/models.dart';
import '../domain/plan.dart';
import '../ui/chrome.dart';
import '../ui/controls.dart';
import '../ui/format.dart';
import '../ui/live.dart';
import '../ui/paper.dart';
import 'week_screen.dart';

Future<void> openEdit(BuildContext context, Item item) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => EditScreen(item)));

/// Ayrıntı. Her değişiklik yapıldığı anda kaydedilir.
class EditScreen extends StatefulWidget {
  const EditScreen(this.item, {super.key});

  /// Açıldığı andaki hali; güncel hali veritabanından izlenir.
  final Item item;

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> with WidgetsBindingObserver {
  late final _title = TextEditingController(text: widget.item.title);
  late final _description = TextEditingController(
    text: widget.item.description,
  );
  late final _actions = context.read<AppActions>();
  late String _savedTitle = widget.item.title;
  late String _savedDescription = widget.item.description;
  late Priority _priority = widget.item.priority;
  late bool _mandatory = widget.item.isMandatory;
  Timer? _timer;
  bool _deleted = false;

  String get _id => widget.item.id;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(_flushText());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_flushText());
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _textChanged(String _) {
    setState(() {});
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 500), _flushText);
  }

  Future<void> _flushText() async {
    _timer?.cancel();
    final title = _title.text.trim();
    final changed =
        (title.isNotEmpty && title != _savedTitle) ||
        _description.text.trim() != _savedDescription;
    if (changed && !_deleted) await _save();
  }

  /// Boş başlık kaydedilmez, eskisi korunur.
  Future<bool> _save() async {
    final title = _title.text.trim();
    final before = (_savedTitle, _savedDescription);
    if (title.isNotEmpty) _savedTitle = title;
    _savedDescription = _description.text.trim();
    final ok = await _actions.run(
      () => _actions.items.updateDetails(
        _id,
        title: _savedTitle,
        description: _savedDescription,
        priority: _priority,
        isMandatory: _mandatory,
      ),
    );
    // Yazılamayan metin kaydedilmiş sayılmaz, sonra yeniden denenir.
    if (!ok) {
      _savedTitle = before.$1;
      _savedDescription = before.$2;
    }
    return ok;
  }

  Future<void> _delete(Item item) async {
    await _flushText();
    _deleted = true;
    if (!mounted) return;
    Navigator.of(context).pop();
    await _actions.delete(item);
  }

  /// Alışkanlık silinince geçmişi de gider; önce bırakmayı önerir.
  Future<void> _removeHabit(Item item) async {
    final skin = Skin.of(context);
    final archived = item.archivedDay != null;
    final archive = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: skin.paper,
        surfaceTintColor: Colors.transparent,
        scrollable: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(skin.corner),
        ),
        title: Text(
          archived ? 'Geçmişi de silinsin mi?' : 'Bırakmak mı, silmek mi?',
          style: skin.heading(22),
        ),
        content: Text(
          '${archived ? '' : 'Bırakırsan listenden çıkar, geçmişi Hafta '
                    'sayfalarında kalır.\n\n'}'
          'Silersen bütün geçmişi de gider.',
          style: skin.text(16),
        ),
        actions: [
          TextAction('Vazgeç', onPressed: () => Navigator.of(context).pop()),
          TextAction(
            'Tümüyle sil',
            onPressed: () => Navigator.of(context).pop(false),
          ),
          if (!archived)
            TextAction(
              'Bırak',
              onPressed: () => Navigator.of(context).pop(true),
            ),
        ],
      ),
    );
    if (archive == null || !mounted) return;
    if (!archive) return _delete(item);
    await _flushText();
    if (!mounted) return;
    Navigator.of(context).pop();
    await _actions.archive(item);
  }

  @override
  Widget build(BuildContext context) {
    final items = context.read<ItemRepository>();
    return widget.item.type.isHabit
        ? Live<HabitRecord?>(
            id: _id,
            open: () => items.watchHabit(_id),
            builder: (context, habit) => habit == null
                ? const OverPage(title: '', child: SizedBox())
                : _page(habit.item, _habitFields(habit)),
          )
        : Live<PlanRecord?>(
            id: _id,
            open: () => items.watchPlan(_id),
            builder: (context, record) => record == null
                ? const OverPage(title: '', child: SizedBox())
                : _page(record.item, _planFields(record), record: record),
          );
  }

  Widget _page(Item item, List<Widget> fields, {PlanRecord? record}) {
    final skin = Skin.of(context);
    final today = context.watch<Today>().day;
    final blank = _title.text.trim().isEmpty;
    return OverPage(
      title: typeName(item.type),
      actions: [
        ('Sil', () => item.type.isHabit ? _removeHabit(item) : _delete(item)),
        if (item.archivedDay != null) ('Sürdür', () => _actions.resume(item)),
        if (record != null &&
            record.isOpen &&
            item.type == ItemType.task &&
            item.dueDay != today.next)
          (
            'Yarına taşı',
            () async {
              await _flushText();
              if (mounted) Navigator.of(context).pop();
              await _actions.moveTo(item, today.next);
            },
          ),
      ],
      child: ListView(
        children: [
          _Field(
            label: 'Başlık',
            child: TextField(
              controller: _title,
              onChanged: _textChanged,
              maxLines: null,
              maxLength: maxTitleLength,
              textInputAction: TextInputAction.done,
              keyboardType: TextInputType.text,
              textCapitalization: TextCapitalization.sentences,
              style: skin.text(23, color: skin.title, weight: FontWeight.w500),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                counterText: '',
                errorText: blank ? 'Başlık boş kalamaz; eskisi korunur.' : null,
                errorStyle: skin.text(14, color: skin.late),
              ),
            ),
          ),
          ...fields,
          _Field(
            label: 'Açıklama',
            child: TextField(
              controller: _description,
              onChanged: _textChanged,
              minLines: 2,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              style: skin.text(17, color: skin.title),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Ekle',
                hintStyle: skin.text(17, color: skin.printSoft),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  List<Widget> _planFields(PlanRecord record) {
    final skin = Skin.of(context);
    final today = context.watch<Today>().day;
    final item = record.item;
    final locked = !record.isOpen;
    return [
      _Field(
        label: 'Tür',
        child: Segments<ItemType>(
          options: {
            for (final type in const [ItemType.task, ItemType.goal])
              type: typeName(type),
          },
          selected: item.type,
          onSelect: (type) => _actions.run(
            () => _actions.items.changeType(_id, type, shownToday: today),
          ),
        ),
      ),
      InkWell(
        onTap: locked ? null : () => _pickDay(item, today),
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: bottomRule(context),
          child: Row(
            children: [
              Text(
                item.type == ItemType.goal ? 'Son gün' : 'Gün',
                style: skin.text(16, color: skin.printSoft),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  relativeDay(item.dueDay!, today),
                  textAlign: TextAlign.end,
                  style: skin.text(
                    17,
                    color: locked ? skin.printSoft : skin.ink,
                    weight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      if (locked) _Hint(violationText(Violation.completedDateLocked)),
      _Field(
        label: 'Öncelik',
        child: Segments<Priority>(
          options: {for (final p in Priority.values) p: priorityName(p)},
          selected: _priority,
          onSelect: (priority) async {
            final before = _priority;
            setState(() => _priority = priority);
            if (!await _save() && mounted) setState(() => _priority = before);
          },
        ),
      ),
      DecoratedBox(
        decoration: bottomRule(context),
        child: SwitchListTile(
          title: Text('Zorunlu', style: skin.text(16, color: skin.printSoft)),
          value: _mandatory,
          activeTrackColor: skin.ink,
          activeThumbColor: skin.onInk,
          onChanged: (value) async {
            setState(() => _mandatory = value);
            if (!await _save() && mounted) setState(() => _mandatory = !value);
          },
        ),
      ),
    ];
  }

  Future<void> _pickDay(Item item, Day today) async {
    final due = item.dueDay!;
    final picked = await pickDate(
      context,
      initial: DateTime(due.year, due.month, due.date),
      first: DateTime(today.year, today.month, today.date),
    );
    if (picked == null || Day.of(picked) == due) return;
    await _flushText();
    await _actions.run(
      () => _actions.items.move([_id], Day.of(picked), shownToday: today),
    );
  }

  List<Widget> _habitFields(HabitRecord habit) {
    final skin = Skin.of(context);
    final today = context.watch<Today>().day;
    final now = habit.weekOf(today, today: today);
    final nextMonday = today.monday.plus(7);
    final target = habit.targetFor(nextMonday);
    final streak = habit.streak(today);
    final past = [
      for (var i = 8; i >= 1; i--)
        if (habit.isActiveInWeek(today.monday.plus(-7 * i)))
          habit.weekOf(today.monday.plus(-7 * i), today: today),
    ];
    return [
      Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        decoration: bottomRule(context),
        child: FrequencyStepper(
          value: target,
          onChanged: (value) => _actions.run(
            () => _actions.items.setWeeklyTarget(_id, value, shownToday: today),
          ),
        ),
      ),
      if (target != now.target)
        _Hint(
          '${dayMonth(nextMonday, today)} Pazartesi başlar. Bu hafta '
          '${now.target == 7 ? 'her gün' : 'haftada ${now.target}'} kalır.',
        )
      else if (target == 7)
        const _Hint('Haftada 6, bir gün pay bırakır.'),
      _Field(
        label: 'Bu hafta · ${now.count}/${now.target}',
        fullWidth: true,
        child: Column(
          children: [
            HabitCells(habit, week: today.monday, today: today),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (final name in weekdayShort)
                    Expanded(
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        textScaler: TextScaler.noScaling,
                        style: skin.text(13, color: skin.printSoft),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      if (past.isNotEmpty)
        _Field(
          label: 'Önceki haftalar, haftada kaç gün',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 5,
                runSpacing: 5,
                children: [
                  for (final week in past)
                    Semantics(
                      label:
                          '${weekRange(week.week)}: ${week.count}/${week.target}',
                      excludeSemantics: true,
                      child: Container(
                        width: 36,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: week.isMet ? skin.ink : null,
                          border: Border.all(
                            color: week.isMet ? skin.ink : skin.edge,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          '${week.count}',
                          textScaler: TextScaler.noScaling,
                          style: skin.text(
                            13,
                            color: week.isMet ? skin.onInk : skin.printSoft,
                            weight: week.isMet
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                [
                  if (streakText(streak).isNotEmpty) streakText(streak),
                  if (streak.longest > 1) 'en uzun ${streak.longest} hafta',
                  'dolu kutular tutan haftalar',
                ].join(' · '),
                style: skin.text(14, color: skin.printSoft),
              ),
            ],
          ),
        ),
    ];
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.child,
    this.fullWidth = false,
  });

  final String label;
  final Widget child;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final side = fullWidth ? 0.0 : 16.0;
    return Container(
      decoration: bottomRule(context),
      padding: EdgeInsets.fromLTRB(side, 12, side, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(fullWidth ? 16 : 0, 0, 0, 6),
            child: Text(label, style: skin.text(14, color: skin.printSoft)),
          ),
          child,
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: bottomRule(context),
      child: Text(text, style: skin.text(14, color: skin.printSoft)),
    );
  }
}
