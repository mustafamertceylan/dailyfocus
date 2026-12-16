import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/actions.dart';
import '../app/skin.dart';
import '../domain/day.dart';
import 'paper.dart';

const double _fontSize = 17;
const double _ruledHeight = 2;
const double _top = 10;

/// Bir günün notu; yazdıkça kendisi kaydeder. Ajanda'da sayfa çizgilidir ve
/// dokunulan boş satıra yazılır.
///
/// Boşaltılan not odak kalkınca silinir. Yazarken silinse satır, imlecin
/// altından kaybolurdu.
class NoteField extends StatefulWidget {
  const NoteField({
    required this.day,
    required this.content,
    required this.label,
    this.minLines = 1,
    this.spareLines = 0,
    this.savedInMargin = false,
    super.key,
  });

  final Day day;
  final String content;
  final String label;
  final int minLines;

  /// Defterde yazının altında hep kalan boş satır.
  final int spareLines;

  /// "Kaydedildi" metnin altında değil, soldaki kenar boşluğunda durur.
  final bool savedInMargin;

  /// Defterdeki not satırının yüksekliği.
  static double lineHeight(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(_fontSize) * _ruledHeight;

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

  /// Son dokunuşun alanın üst kenarından uzaklığı.
  double _tapY = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focus.addListener(() {
      if (_focus.hasFocus) {
        _before = _text.text;
        return;
      }
      final trimmed = _text.text.trimRight();
      if (trimmed != _text.text) _text.text = trimmed;
      _save(allowEmpty: true);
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

  /// Yazının altındaki boş satıra dokununca imleç oraya iner.
  void _writeAtTap() {
    final editable = _focus.context
        ?.findAncestorStateOfType<EditableTextState>()
        ?.renderEditable;
    if (editable == null) return;
    final height = NoteField.lineHeight(context);
    final text = _text.text;
    final end = editable
        .getLocalRectForCaret(TextPosition(offset: text.length))
        .center
        .dy;
    final last = (end / height).floor();
    final tapped = ((_tapY - _top) / height).floor();
    if (tapped <= last) return;
    final padded = text + '\n' * (tapped - last);
    _text.value = TextEditingValue(
      text: padded,
      selection: TextSelection.collapsed(offset: padded.length),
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
    // Dokunarak inilen ama yazılmayan satırlar saklanmaz.
    final text = _text.text.trimRight();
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
    final ruled = skin.isNotebook;
    final height = NoteField.lineHeight(context);
    final leading = ruled ? _ruledHeight : 1.6;
    final style = skin.text(_fontSize, color: skin.title, height: leading);
    final saved = Text(
      'Kaydedildi',
      textAlign: TextAlign.end,
      style: skin.text(12, color: skin.printSoft),
    );
    Widget field = Semantics(
      label: widget.label,
      child: Listener(
        onPointerDown: (event) => _tapY = event.localPosition.dy,
        child: TextField(
          controller: _text,
          focusNode: _focus,
          onChanged: _changed,
          onTap: ruled ? _writeAtTap : null,
          onTapAlwaysCalled: true,
          minLines: widget.minLines,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          style: style,
          // Her satır çizgisine tam otursun.
          strutStyle: ruled
              ? StrutStyle.fromTextStyle(style, forceStrutHeight: true)
              : null,
          decoration: InputDecoration(
            hintText: 'Bugünden ne kalsın?',
            hintStyle: style.copyWith(color: skin.printSoft),
            border: InputBorder.none,
            contentPadding: EdgeInsets.fromLTRB(
              14,
              _top,
              14,
              ruled ? widget.spareLines * height : _top,
            ),
          ),
        ),
      ),
    );
    if (ruled) {
      field = CustomPaint(
        painter: _LinesPainter(skin.rule, height),
        child: field,
      );
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            field,
            if (_saved && !widget.savedInMargin)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
                child: saved,
              ),
          ],
        ),
        if (_saved && widget.savedInMargin)
          Positioned(
            left: 2 - marginX,
            top: 72,
            width: marginX - 4,
            child: FittedBox(fit: BoxFit.scaleDown, child: saved),
          ),
      ],
    );
  }
}

class _LinesPainter extends CustomPainter {
  const _LinesPainter(this.color, this.height);

  final Color color;
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    // En alttaki çizgiyi satırın kendi kenarı çizer.
    for (var y = _top + height; y < size.height - 4; y += height) {
      canvas.drawRect(Rect.fromLTWH(0, y - 1, size.width, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) =>
      old.color != color || old.height != height;
}
