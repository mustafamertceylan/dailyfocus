import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/actions.dart';
import '../app/drafts.dart';
import '../app/skin.dart';
import '../app/today.dart';
import '../domain/day.dart';
import '../domain/models.dart';
import '../domain/plan.dart';
import '../ui/paper.dart';
import '../ui/rows.dart';

/// Son dolu satırın altında kalan en az boş satır.
const int _spareLines = 3;

/// Ajanda'nın görev satırları: boş satırlardan istenene yazılır, yazılan iş o
/// satırda kalır.
class TaskLines extends StatefulWidget {
  const TaskLines(
    this.tasks, {
    required this.day,
    required this.minLines,
    super.key,
  });

  final List<PlanRecord> tasks;
  final Day day;
  final int minLines;

  @override
  State<TaskLines> createState() => _TaskLinesState();
}

class _TaskLinesState extends State<TaskLines> {
  late final _drafts = context.read<Drafts>();
  late final _text = TextEditingController(text: _drafts.line);
  final _focus = FocusNode();
  final _field = GlobalKey();
  late var _page = placeOnLines(widget.tasks, widget.day);

  /// Seçilen satır; null ise son işin altındaki.
  late int? _chosen = _drafts.lineAt;
  bool _saving = false;

  int get _last => _page.keys.fold(-1, math.max);

  int get _writing => _free(_chosen ?? _last + 1);

  int _free(int line) {
    while (_page.containsKey(line)) {
      line++;
    }
    return line;
  }

  @override
  void didUpdateWidget(TaskLines old) {
    super.didUpdateWidget(old);
    _page = placeOnLines(widget.tasks, widget.day);
    // Eklenen işin satırı boş satırdan yüksektir, alttakini iter.
    if (_focus.hasFocus) _reveal();
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Yazılanı bulunduğu satıra ekler. Boşsa yapacak iş yoktur.
  Future<bool> _save() async {
    if (_saving) return false;
    final title = _text.text;
    if (title.trim().isEmpty) return true;
    _saving = true;
    final actions = context.read<AppActions>();
    final today = context.read<Today>().day;
    final line = _writing;
    final ok = await actions.run(
      () => actions.items.create(
        ItemDraft(title: title, dueDay: today, line: line),
        shownToday: today,
      ),
    );
    _saving = false;
    if (!ok) return false;
    if (_drafts.line == title) {
      _drafts
        ..line = ''
        ..lineAt = null;
    }
    if (mounted) _text.clear();
    return true;
  }

  /// Yarım kalan yazı kendi satırına eklenir, imleç [line] satırına geçer.
  Future<void> _open(int line) async {
    if (!await _save() || !mounted) return;
    _moveTo(line);
  }

  Future<void> _submit() async {
    if (_text.text.trim().isEmpty) return _focus.unfocus();
    final next = _writing + 1;
    if (!await _save() || !mounted) return;
    _moveTo(next);
  }

  void _moveTo(int line) {
    setState(() => _chosen = line);
    _focus.requestFocus();
    _reveal();
  }

  /// Yazılan satır klavyenin altında kalmasın.
  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final field = _field.currentContext;
      if (field == null) return;
      Scrollable.ensureVisible(
        field,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final writing = _writing;
    final count = math.max(
      widget.minLines,
      math.max(_last, writing) + 1 + _spareLines,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var line = 0; line < count; line++)
          if (_page[line] case final record?)
            PlanRow(record, day: widget.day, key: ValueKey(record.item.id))
          else if (line == writing)
            WriteField(
              key: _field,
              controller: _text,
              focus: _focus,
              onChanged: (text) => _drafts
                ..line = text
                ..lineAt = _chosen = writing,
              onSubmit: _submit,
            )
          else
            _BlankLine(line, onTap: () => _open(line)),
      ],
    );
  }
}

class _BlankLine extends StatelessWidget {
  const _BlankLine(this.line, {required this.onTap});

  final int line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${line + 1}. satıra yaz',
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(height: 50, decoration: bottomRule(context)),
    ),
  );
}

/// Başlık yazılan satır.
class WriteField extends StatelessWidget {
  const WriteField({
    required this.controller,
    required this.focus,
    required this.onChanged,
    required this.onSubmit,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Container(
      decoration: bottomRule(context, indent: textX),
      padding: const EdgeInsets.only(left: textX, right: 12),
      child: TextField(
        controller: controller,
        focusNode: focus,
        onChanged: onChanged,
        onEditingComplete: onSubmit,
        maxLength: maxTitleLength,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        style: skin.text(17, color: skin.title),
        decoration: InputDecoration(
          hintText: 'Bu satıra yaz',
          hintStyle: skin.text(17, color: skin.printSoft),
          border: InputBorder.none,
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }
}
