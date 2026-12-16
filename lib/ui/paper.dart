import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/skin.dart';

/// Kenar boşluğu çizgilerinin soldan uzaklığı ve metnin başladığı yer.
const double marginX = 54;
const double textX = 68;

/// Çizgili defter sayfası: içeriğin üstüne çift kenar çizgisini çizer.
class RuledPage extends StatelessWidget {
  const RuledPage({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return CustomPaint(
      foregroundPainter: skin.isNotebook ? _MarginPainter(skin.margin) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _MarginPainter extends CustomPainter {
  const _MarginPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    canvas.drawRect(Rect.fromLTWH(marginX, 0, 1, size.height), paint);
    canvas.drawRect(Rect.fromLTWH(marginX + 2, 0, 1, size.height), paint);
  }

  @override
  bool shouldRepaint(_MarginPainter old) => old.color != color;
}

/// Sayfanın altındaki boş satırlar.
class BlankLines extends StatelessWidget {
  const BlankLines({this.count = 4, super.key});

  /// Kısa listede çizgiler ekranın altına kadar iner.
  const BlankLines.fill({required int rows, super.key})
    : count = rows > 11 ? 3 : 14 - rows;

  final int count;

  @override
  Widget build(BuildContext context) => Skin.of(context).isNotebook
      ? Column(
          children: [
            for (var i = 0; i < count; i++)
              Container(height: 50, decoration: bottomRule(context)),
          ],
        )
      : const SizedBox(height: 32);
}

BoxDecoration bottomRule(BuildContext context, {Color? color}) => BoxDecoration(
  color: color,
  border: Border(bottom: BorderSide(color: Skin.of(context).rule)),
);

class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.text, {
    this.trailing,
    this.color,
    this.indent = textX,
    super.key,
  });

  final String text;
  final Widget? trailing;
  final Color? color;
  final double indent;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(indent, 11, 14, 4),
      decoration: bottomRule(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: skin.heading(
                  16,
                  color:
                      color ??
                      (skin.style == AppStyle.ritim
                          ? skin.print
                          : skin.printSoft),
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Fosforlu kalem izi; [progress] kadar uzar.
class Highlighter extends StatelessWidget {
  const Highlighter({required this.progress, this.height = 34, super.key});

  final double progress;
  final double height;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: progress),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 550),
    curve: Curves.easeOutCubic,
    builder: (context, value, _) => CustomPaint(
      size: Size(double.infinity, height),
      painter: _HighlighterPainter(
        value,
        Skin.of(context).mark,
        rough: Skin.of(context).isNotebook,
      ),
    ),
  );
}

class _HighlighterPainter extends CustomPainter {
  const _HighlighterPainter(this.progress, this.color, {required this.rough});

  final double progress;
  final Color color;

  /// Kalem izi gibi pürüzlü mü, düz şerit mi?
  final bool rough;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final w = size.width * progress;
    final h = size.height;
    if (!rough) {
      const corner = Radius.circular(8);
      canvas.drawRRect(
        RRect.fromLTRBAndCorners(
          0,
          0,
          w,
          h,
          topRight: corner,
          bottomRight: corner,
        ),
        Paint()..color = color,
      );
      return;
    }
    final path = Path()
      ..moveTo(0, h * .08)
      ..lineTo(w - 9, h * .05)
      ..quadraticBezierTo(w - 1, h * .07, w - 3, h * .24)
      ..lineTo(w - 4, h * .42)
      ..lineTo(w, h * .45)
      ..lineTo(w - 4, h * .86)
      ..quadraticBezierTo(w - 6, h, w - 14, h * .97)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HighlighterPainter old) =>
      old.progress != progress || old.color != color || old.rough != rough;
}

/// Sayfanın delikli köşesi; gün bitince kopar.
class PageCorner extends StatelessWidget {
  const PageCorner({required this.torn, super.key});

  final bool torn;

  @override
  Widget build(BuildContext context) => !Skin.of(context).isNotebook
      ? const SizedBox.shrink()
      : IgnorePointer(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: torn ? 1 : 0),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 750),
            builder: (context, value, _) => CustomPaint(
              size: const Size.square(46),
              painter: _CornerPainter(value, Skin.of(context)),
            ),
          ),
        );
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter(this.t, this.skin);

  final double t;
  final Skin skin;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final triangle = Path()
      ..moveTo(s, 0)
      ..lineTo(s, s)
      ..lineTo(0, s)
      ..close();
    if (t > 0) canvas.drawPath(triangle, Paint()..color = skin.cover);
    if (t >= 1) return;
    final fall = Curves.easeIn.transform(t);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(26 * fall, 74 * fall)
      ..translate(s / 2, s / 2)
      ..rotate(fall * math.pi / 3)
      ..translate(-s / 2, -s / 2)
      ..drawPath(
        triangle,
        Paint()..color = skin.paper.withValues(alpha: 1 - fall),
      );
    final dot = Paint()..color = skin.edge.withValues(alpha: 1 - fall);
    for (var x = 2.0; x < s; x += 4.5) {
      canvas.drawCircle(Offset(x, s - x), .9, dot);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CornerPainter old) => old.t != t || old.skin != skin;
}
