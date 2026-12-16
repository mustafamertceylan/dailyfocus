import 'package:flutter/material.dart';

import '../app/skin.dart';
import '../domain/models.dart';
import 'format.dart';

/// Türüne göre kutu, daire ya da bayrak; işareti kutudan taşar.
class CheckMark extends StatelessWidget {
  const CheckMark({
    required this.type,
    required this.done,
    this.strong = false,
    this.late = false,
    super.key,
  });

  final ItemType type;
  final bool done;
  final bool strong;
  final bool late;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: done ? 1 : 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      builder: (context, value, _) => CustomPaint(
        size: const Size.square(26),
        painter: _CheckPainter(
          type: type,
          progress: value,
          shape: late && !done
              ? skin.late
              : done || strong
              ? skin.ink
              : skin.edge,
          tick: skin.ink,
          onTick: skin.isNotebook ? null : skin.onInk,
          width: strong || late ? 3 : 1.8,
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter({
    required this.type,
    required this.progress,
    required this.shape,
    required this.tick,
    required this.onTick,
    required this.width,
  });

  final ItemType type;
  final double progress;
  final Color shape;
  final Color tick;

  /// Doluysa kutu boyanır, işaret bu renkle içine çizilir.
  final Color? onTick;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = shape
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    switch (type) {
      case ItemType.task:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 3, 20, 20),
            Radius.circular(onTick == null ? 1.5 : 7),
          ),
          outline,
        );
      case ItemType.habit:
        canvas.drawCircle(const Offset(13, 13), 11, outline);
      case ItemType.goal:
        canvas.drawPath(
          Path()
            ..moveTo(5, 25)
            ..lineTo(5, 3)
            ..lineTo(22, 3)
            ..lineTo(17, 9)
            ..lineTo(22, 15)
            ..lineTo(5, 15),
          outline,
        );
    }
    if (progress == 0) return;
    if (onTick != null && type != ItemType.goal) {
      final fill = Paint()..color = tick.withValues(alpha: progress);
      type == ItemType.habit
          ? canvas.drawCircle(const Offset(13, 13), 11, fill)
          : canvas.drawRRect(
              RRect.fromRectAndRadius(
                const Rect.fromLTWH(3, 3, 20, 20),
                const Radius.circular(7),
              ),
              fill,
            );
      final check = Path()
        ..moveTo(8, 13.5)
        ..lineTo(11.5, 17)
        ..lineTo(18, 9.5);
      final metric = check.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * progress),
        Paint()
          ..color = onTick!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      return;
    }
    final mark = type == ItemType.goal
        ? (Path()
            ..moveTo(8, 9)
            ..lineTo(11.5, 13)
            ..lineTo(24, -1))
        : (Path()
            ..moveTo(7.5, 13.5)
            ..lineTo(12.5, 19)
            ..lineTo(25, 2));
    final metric = mark.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..color = tick
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.progress != progress ||
      old.shape != shape ||
      old.tick != tick ||
      old.onTick != onTick ||
      old.width != width;
}

/// Yan yana seçenekler.
class Segments<T> extends StatelessWidget {
  const Segments({
    required this.options,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: Border.all(color: skin.edge, width: 1.5),
        borderRadius: BorderRadius.circular(skin.corner),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, option) in options.entries.indexed)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: option.key == selected,
                  child: Material(
                    color: option.key == selected
                        ? skin.ink
                        : Colors.transparent,
                    child: InkWell(
                      onTap: () => onSelect(option.key),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        alignment: Alignment.center,
                        decoration: index == 0
                            ? null
                            : BoxDecoration(
                                border: Border(
                                  left: BorderSide(color: skin.edge),
                                ),
                              ),
                        child: Text(
                          option.value,
                          textAlign: TextAlign.center,
                          style: skin.text(
                            15,
                            color: option.key == selected ? skin.onInk : null,
                            weight: option.key == selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Alışkanlığın haftalık sayısı.
class FrequencyStepper extends StatelessWidget {
  const FrequencyStepper({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    Widget button(IconData icon, String label, int next) => IconButton.outlined(
      tooltip: label,
      onPressed: next < 1 || next > 7 ? null : () => onChanged(next),
      icon: Icon(icon),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(48),
        foregroundColor: skin.print,
        side: BorderSide(color: skin.edge, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(skin.corner),
        ),
      ),
    );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Text('Sıklık', style: skin.text(16, color: skin.printSoft)),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            button(Icons.remove, 'Azalt', value - 1),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 104),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  frequency(value),
                  textAlign: TextAlign.center,
                  style: skin.text(
                    16,
                    color: skin.ink,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            button(Icons.add, 'Artır', value + 1),
          ],
        ),
      ],
    );
  }
}

/// Sayfanın tek ana düğmesi.
class InkAction extends StatelessWidget {
  const InkAction(this.label, {required this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        backgroundColor: skin.ink,
        foregroundColor: skin.onInk,
        textStyle: skin.text(16, weight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(skin.corner),
        ),
      ),
      child: Text(label),
    );
  }
}

/// Satır içi metin düğmesi: "Bugüne al", "Yarına".
class TextAction extends StatelessWidget {
  const TextAction(
    this.label, {
    required this.onPressed,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final String? semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        foregroundColor: skin.ink,
        textStyle: skin.text(14, weight: FontWeight.w600),
      ),
      child: Text(label, semanticsLabel: semanticLabel),
    );
  }
}

Future<DateTime?> pickDate(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
}) => showDatePicker(
  context: context,
  initialDate: initial.isBefore(first) ? first : initial,
  firstDate: first,
  lastDate: DateTime(first.year + 10, 12, 31),
);
