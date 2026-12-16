import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/skin.dart';
import '../data/note_repository.dart';
import '../domain/day.dart';

/// Bir günün notu; yazdıkça kendisi kaydeder.
///
/// Boşaltılan not odak kalkınca silinir. Yazarken silinse satır, imlecin
/// altından kaybolurdu.
class NoteField extends StatefulWidget {
  const NoteField({
    required this.day,
    required this.content,
    required this.label,
    this.minLines = 1,
    super.key,
  });

  final Day day;
  final String content;
  final String label;
  final int minLines;

  @override
  State<NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<NoteField> with WidgetsBindingObserver {
  late final _text = TextEditingController(text: widget.content);
  late final _notes = context.read<NoteRepository>();
  final _focus = FocusNode();
  Timer? _timer;
  bool _dirty = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focus.addListener(() {
      if (!_focus.hasFocus) _save(allowEmpty: true);
    });
  }

  @override
  void didUpdateWidget(NoteField old) {
    super.didUpdateWidget(old);
    if (!_dirty && !_focus.hasFocus && _text.text != widget.content) {
      _text.text = widget.content;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _save(allowEmpty: false);
  }

  void _changed(String _) {
    _dirty = true;
    if (_saved) setState(() => _saved = false);
    _timer?.cancel();
    _timer = Timer(
      const Duration(milliseconds: 500),
      () => _save(allowEmpty: false),
    );
  }

  Future<void> _save({required bool allowEmpty}) async {
    _timer?.cancel();
    if (!_dirty || (!allowEmpty && _text.text.trim().isEmpty)) return;
    _dirty = false;
    await _notes.save(widget.day, _text.text);
    if (mounted && !_dirty) setState(() => _saved = true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    if (_dirty) unawaited(_notes.save(widget.day, _text.text));
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: widget.label,
          child: TextField(
            controller: _text,
            focusNode: _focus,
            onChanged: _changed,
            minLines: widget.minLines,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            style: skin.text(17, color: skin.title, height: 1.6),
            decoration: InputDecoration(
              hintText: 'Bugünden ne kalsın?',
              hintStyle: skin.text(17, color: skin.printSoft, height: 1.6),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            ),
          ),
        ),
        if (_saved)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
            child: Text(
              'Kaydedildi',
              textAlign: TextAlign.end,
              style: skin.text(12, color: skin.printSoft),
            ),
          ),
      ],
    );
  }
}
