import 'package:flutter/material.dart';

/// Koo brand colours (from branding/koo-mark.svg).
const kooGreen = Color(0xff177e73);
const kooAmber = Color(0xfff2a24a);
const kooInk = Color(0xff162321);
const kooAmberDark = Color(0xffb86a14);

/// The Koo app mark: green rounded tile with a white "k" and an amber
/// upward arrow. Drawn from the same 120-unit geometry as the SVG logo, so it
/// stays sharp at any size.
class KooMark extends StatelessWidget {
  const KooMark({super.key, this.size = 64});
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Koo',
    image: true,
    child: CustomPaint(size: Size.square(size), painter: _MarkPainter()),
  );
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 120);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 120, 120),
        const Radius.circular(30),
      ),
      Paint()..color = kooGreen,
    );
    final white = _stroke(Colors.white, 12);
    canvas.drawLine(const Offset(40, 28), const Offset(40, 92), white);
    canvas.drawLine(const Offset(46, 70), const Offset(82, 94), white);
    final arrow = Path()
      ..moveTo(42, 64)
      ..lineTo(84, 32)
      ..moveTo(64, 32)
      ..lineTo(84, 32)
      ..lineTo(84, 52);
    canvas.drawPath(arrow, _stroke(kooAmber, 12));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The "koo" wordmark (dark "ko", amber last "o"), drawn like the SVG logo.
class KooWordmark extends StatelessWidget {
  const KooWordmark({super.key, this.height = 34, this.light = false});
  final double height;

  /// White letters for dark backgrounds.
  final bool light;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(height * 200 / 104, height),
      painter: _WordmarkPainter(light),
    ),
  );
}

class _WordmarkPainter extends CustomPainter {
  _WordmarkPainter(this.light);
  final bool light;

  @override
  void paint(Canvas canvas, Size size) {
    // SVG wordmark spans x 165..365, y 25..117 (stroke included).
    canvas.scale(size.height / 104);
    canvas.translate(-165, -19);
    final ink = _stroke(light ? Colors.white : kooInk, 13);
    canvas.drawLine(const Offset(178, 32), const Offset(178, 110), ink);
    canvas.drawLine(const Offset(178, 92), const Offset(212, 64), ink);
    canvas.drawLine(const Offset(194, 80), const Offset(216, 110), ink);
    canvas.drawCircle(const Offset(264, 86), 25, ink);
    canvas.drawCircle(
      const Offset(334, 86),
      25,
      _stroke(light ? kooAmber : kooAmberDark, 13),
    );
  }

  @override
  bool shouldRepaint(covariant _WordmarkPainter oldDelegate) =>
      oldDelegate.light != light;
}

/// Mark and wordmark side by side.
class KooLogo extends StatelessWidget {
  const KooLogo({super.key, this.size = 56, this.light = false});
  final double size;
  final bool light;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Koo',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: KooMark(size: size)),
        SizedBox(width: size * .28),
        KooWordmark(height: size * .62, light: light),
      ],
    ),
  );
}

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
