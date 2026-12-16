import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/drafts.dart';
import '../app/skin.dart';
import '../app/today.dart';
import '../data/item_repository.dart';
import '../domain/day.dart';
import '../domain/models.dart';
import '../ui/controls.dart';
import '../ui/format.dart';

Future<void> showQuickAdd(BuildContext context, {required Day day}) {
  final skin = Skin.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: skin.paper,
    shape: const RoundedRectangleBorder(),
    builder: (_) => _QuickAdd(day: day),
  );
}

enum _DayChoice { today, tomorrow, other }

/// Yaz, Enter'a bas, eklensin. Sayfa açık kalır, sıradaki yazılır.
class _QuickAdd extends StatefulWidget {
  const _QuickAdd({required this.day});

  final Day day;

  @override
  State<_QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends State<_QuickAdd> {
  late final _drafts = context.read<Drafts>();
  late final _title = TextEditingController(text: _drafts.sheet);
  final _focus = FocusNode();
  late Day _day = widget.day;
  Day? _goalDay;
  ItemType _type = ItemType.task;
  int _target = defaultWeeklyTarget;
  String _message = '';
  bool _isError = false;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final today = context.read<Today>().day;
    final start = _type == ItemType.goal ? _goalDay ?? today.plus(7) : _day;
    final picked = await pickDate(
      context,
      initial: DateTime(start.year, start.month, start.date),
      first: DateTime(today.year, today.month, today.date),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _type == ItemType.goal
          ? _goalDay = Day.of(picked)
          : _day = Day.of(picked);
      _message = '';
    });
    _focus.requestFocus();
  }

  Future<void> _submit() async {
    if (_busy) return;
    _busy = true;
    final today = context.read<Today>().day;
    final title = _title.text.trim();
    final due = _type == ItemType.goal ? _goalDay : _day;
    try {
      await context.read<ItemRepository>().create(
        ItemDraft(
          title: title,
          type: _type,
          dueDay: due,
          weeklyTarget: _target,
        ),
        shownToday: today,
      );
      _drafts.sheet = '';
      if (!mounted) return;
      setState(() {
        _title.clear();
        _isError = false;
        _message =
            'Eklendi: $title · '
            '${_type.isHabit ? frequency(_target) : relativeDay(due!, today)}';
      });
    } on RuleException catch (error) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _message = violationText(error.violation);
      });
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      if (!mounted) return;
      setState(() {
        _isError = true;
        _message = saveFailedText;
      });
    } finally {
      _busy = false;
    }
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final today = context.watch<Today>().day;
    final choice = _day == today
        ? _DayChoice.today
        : _day == today.next
        ? _DayChoice.tomorrow
        : _DayChoice.other;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        4,
        16,
        12 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text('Yeni satır', style: skin.heading(19)),
                ),
              ),
              IconButton(
                tooltip: 'Kapat',
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(Icons.close, color: skin.print),
              ),
            ],
          ),
          TextField(
            controller: _title,
            focusNode: _focus,
            autofocus: true,
            onEditingComplete: _submit,
            onChanged: (text) {
              _drafts.sheet = text;
              if (_message.isNotEmpty) setState(() => _message = '');
            },
            maxLength: maxTitleLength,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            style: skin.text(22, color: skin.title, weight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: switch (_type) {
                ItemType.task => 'Ne yapacaksın?',
                ItemType.habit => 'Neyi sürdüreceksin?',
                ItemType.goal => 'Neye varacaksın?',
              },
              hintStyle: skin.text(22, color: skin.printSoft),
              counterText: '',
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: skin.ink, width: 2),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: skin.ink, width: 2),
              ),
            ),
          ),
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                _message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: skin.text(
                  14,
                  color: _isError ? skin.late : skin.printSoft,
                ),
              ),
            ),
          ),
          Segments<ItemType>(
            options: {for (final type in ItemType.values) type: typeName(type)},
            selected: _type,
            onSelect: (type) => setState(() {
              _type = type;
              _message = '';
            }),
          ),
          const SizedBox(height: 10),
          switch (_type) {
            ItemType.task => Segments<_DayChoice>(
              options: {
                _DayChoice.today: 'Bugün',
                _DayChoice.tomorrow: 'Yarın',
                _DayChoice.other: choice == _DayChoice.other
                    ? dayMonth(_day, today)
                    : 'Başka gün',
              },
              selected: choice,
              onSelect: (value) => switch (value) {
                _DayChoice.today => setState(() => _day = today),
                _DayChoice.tomorrow => setState(() => _day = today.next),
                _DayChoice.other => _pick(),
              },
            ),
            ItemType.habit => FrequencyStepper(
              value: _target,
              onChanged: (value) => setState(() => _target = value),
            ),
            ItemType.goal => OutlinedButton(
              onPressed: _pick,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(51),
                foregroundColor: skin.print,
                side: BorderSide(color: skin.edge, width: 1.5),
                textStyle: skin.text(15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(skin.corner),
                ),
              ),
              child: Text(
                _goalDay == null
                    ? 'Son günü seç'
                    : 'Son gün: ${dayMonth(_goalDay!, today)}',
              ),
            ),
          },
          if (_type.isHabit && _target == 7)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Haftada 6, bir gün pay bırakır.',
                style: skin.text(14, color: skin.printSoft),
              ),
            ),
          const SizedBox(height: 14),
          InkAction('Ekle', onPressed: _submit),
        ],
      ),
    );
  }
}
