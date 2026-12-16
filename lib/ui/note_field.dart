import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/actions.dart';
import '../app/skin.dart';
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
  late final _actions = context.read<AppActions>();
  final _focus = FocusNode();
  Timer? _timer;
  bool _dirty = false;
  bool _saved = false;

  /// Yazmaya başlamadan önceki metin; not boşaltılırsa geri alınabilsin.
  late String _before = widget.content;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focus.addListener(() {
      _focus.hasFocus ? _before = _text.text : _save(allowEmpty: true);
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
    final empty = _text.text.trim().isEmpty;
    if (!await _write()) {
      // Sonraki yazışta ya da ekrandan çıkarken yeniden denenir.
      _dirty = true;
    } else if (mounted && !_dirty && !empty) {
      setState(() => _saved = true);
    }
  }

  Future<bool> _write() {
    _dirty = false;
    final text = _text.text;
    return text.trim().isEmpty
        ? _actions.clearNote(widget.day, before: _before)
        : _actions.saveNote(widget.day, text);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    if (_dirty) unawaited(_write());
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
