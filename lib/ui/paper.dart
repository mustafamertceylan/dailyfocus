import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../app/skin.dart';

/// Kenar boşluğu çizgilerinin soldan uzaklığı ve metnin başladığı yer.
const double marginX = 54;
const double textX = 68;

/// Çizgili defter sayfası: içeriğin üstüne çift kenar çizgisini çizer.
class RuledPage extends StatelessWidget {
  const RuledPage({required this.children, this.glide = false, super.key});

  final List<Widget> children;

  /// Yeri değişen satırlar yeni yerlerine kayar.
  final bool glide;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return CustomPaint(
      foregroundPainter: skin.isNotebook ? _MarginPainter(skin.margin) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: glide
            ? [
                for (final child in children)
                  _Glide(key: child.key, child: child),
              ]
            : children,
      ),
    );
  }
}

/// Sütun içindeki yeri değişince çocuğunu eski yerinden yenisine kaydırır.
class _Glide extends StatefulWidget {
  const _Glide({required this.child, super.key});

  final Widget child;

  @override
  State<_Glide> createState() => _GlideState();
}

class _GlideState extends State<_Glide> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: 1,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _GlideBox(
    _controller,
    enabled: !MediaQuery.disableAnimationsOf(context),
    child: widget.child,
  );
}

class _GlideBox extends SingleChildRenderObjectWidget {
  const _GlideBox(this.controller, {required this.enabled, super.child});

  final AnimationController controller;
  final bool enabled;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGlide(controller, enabled: enabled);

  @override
  void updateRenderObject(BuildContext context, _RenderGlide renderObject) =>
      renderObject.enabled = enabled;
}

class _RenderGlide extends RenderProxyBox {
  _RenderGlide(this._controller, {required this.enabled});

  final AnimationController _controller;
  bool enabled;

  /// Son çizilen yer ve oradan kalan mesafe.
  double? _y;
  double _from = 0;
  bool _starting = false;

  double get _left => _starting
      ? _from
      : _from * (1 - Curves.easeOutCubic.transform(_controller.value));

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _controller.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _controller.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final y = (parentData! as BoxParentData).offset.dy;
    final moved = _y == null ? 0.0 : _y! - y;
    _y = y;
    if (moved != 0 && enabled) {
      _from = _left + moved;
      if (!_starting) {
        _starting = true;
        // Çizim sırasında animasyon başlatılamaz.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _starting = false;
          if (attached) _controller.forward(from: 0);
        });
      }
    }
    super.paint(context, offset + Offset(0, _left));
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

/// Satır çizgisi. Defter dışındaki temalarda [indent] kadar içeriden başlar.
Decoration bottomRule(BuildContext context, {Color? color, double indent = 0}) {
  final skin = Skin.of(context);
  if (skin.isNotebook || indent == 0) {
    return BoxDecoration(
      color: color,
      border: Border(bottom: BorderSide(color: skin.rule)),
    );
  }
  return ShapeDecoration(color: color, shape: _IndentedRule(skin.rule, indent));
}

class _IndentedRule extends ShapeBorder {
  const _IndentedRule(this.color, this.indent);

  final Color color;
  final double indent;

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.only(bottom: 1);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      canvas.drawRect(
        Rect.fromLTRB(
          rect.left + indent,
          rect.bottom - 1,
          rect.right,
          rect.bottom,
        ),
        Paint()..color = color,
      );

  @override
  ShapeBorder scale(double t) => this;
}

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
      padding: EdgeInsets.fromLTRB(indent, 22, 14, 6),
      decoration: indent == textX
          ? bottomRule(context, indent: textX)
          : bottomRule(context),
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
