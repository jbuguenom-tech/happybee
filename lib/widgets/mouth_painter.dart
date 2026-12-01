import 'package:flutter/material.dart';
import 'package:happybee/core/theme/brand_colors.dart';

/// Guía visual de zonas y movimiento de barrido (RF-07).
/// zone: 0 arriba-fuera, 1 arriba-dentro, 2 abajo-fuera, 3 abajo-dentro,
///       4 muelas, 5 lengua.   sweep: 0..1 (vaivén del cepillo).
class MouthPainter extends CustomPainter {
  MouthPainter({required this.zone, required this.sweep});

  final int zone;
  final double sweep;

  static const int _teeth = 8;

  bool get _upperActive => zone == 0 || zone == 1;
  bool get _lowerActive => zone == 2 || zone == 3;
  bool get _molars => zone == 4;
  bool get _tongue => zone == 5;
  bool get _inside => zone == 1 || zone == 3;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Boca
    final mouth = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      Radius.circular(h * 0.3),
    );
    canvas.drawRRect(mouth, Paint()..color = const Color(0xFFF29C9C));

    final padX = w * 0.08;
    final usable = w - 2 * padX;
    final gap = w * 0.012;
    final toothW = (usable - gap * (_teeth - 1)) / _teeth;
    final toothH = h * 0.26;
    final upperTop = h * 0.14;
    final lowerTop = h - h * 0.14 - toothH;

    // Lengua
    final tongueRect = Rect.fromCenter(
      center: Offset(w / 2, h / 2),
      width: w * 0.5,
      height: h * 0.2,
    );
    canvas.drawOval(
      tongueRect,
      Paint()..color = _tongue ? const Color(0xFFE5737A) : const Color(0xFFE88890),
    );
    if (_tongue) {
      canvas.drawOval(
        tongueRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = BrandColors.yellow,
      );
    }

    final activeColor = _inside ? BrandColors.sky : BrandColors.yellow;
    for (var i = 0; i < _teeth; i++) {
      final x = padX + i * (toothW + gap);
      final isMolar = i < 2 || i > 5;
      _tooth(
        canvas,
        Rect.fromLTWH(x, upperTop, toothW, toothH),
        active: _upperActive || (_molars && isMolar),
        activeColor: activeColor,
        topRow: true,
      );
      _tooth(
        canvas,
        Rect.fromLTWH(x, lowerTop, toothW, toothH),
        active: _lowerActive || (_molars && isMolar),
        activeColor: activeColor,
        topRow: false,
      );
    }

    // Cepillo: se mueve de lado a lado sobre la zona activa.
    final bx = padX + sweep * usable;
    double by;
    if (zone == 0) {
      by = upperTop + toothH * 0.5;
    } else if (zone == 1) {
      by = upperTop + toothH * 1.05;
    } else if (zone == 2) {
      by = lowerTop + toothH * 0.5;
    } else if (zone == 3) {
      by = lowerTop - toothH * 0.05;
    } else {
      by = h / 2;
    }
    _brush(canvas, Offset(bx, by), faded: _inside);
  }

  void _tooth(
    Canvas c,
    Rect r, {
    required bool active,
    required Color activeColor,
    required bool topRow,
  }) {
    final big = Radius.circular(r.width * 0.35);
    const small = Radius.circular(4);
    final rr = topRow
        ? RRect.fromRectAndCorners(r,
            bottomLeft: big, bottomRight: big, topLeft: small, topRight: small)
        : RRect.fromRectAndCorners(r,
            topLeft: big, topRight: big, bottomLeft: small, bottomRight: small);
    c.drawRRect(rr, Paint()..color = active ? activeColor : Colors.white);
    c.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = active ? 3 : 1.5
        ..color = active ? BrandColors.black : BrandColors.skyDark,
    );
  }

  void _brush(Canvas c, Offset center, {required bool faded}) {
    final alpha = faded ? 0.75 : 1.0;
    c.save();
    c.translate(center.dx, center.dy);
    c.rotate(-0.6);
    final handle = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(0, 34), width: 14, height: 70),
      const Radius.circular(7),
    );
    c.drawRRect(handle, Paint()..color = BrandColors.blue.withValues(alpha: alpha));
    final head = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(0, -8), width: 24, height: 36),
      const Radius.circular(6),
    );
    c.drawRRect(head, Paint()..color = BrandColors.yellow.withValues(alpha: alpha));
    c.drawRRect(
      head,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = BrandColors.black.withValues(alpha: alpha),
    );
    final bristle = Paint()
      ..color = BrandColors.black.withValues(alpha: alpha)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final x = -7.5 + i * 5.0;
      c.drawLine(Offset(x, -26), Offset(x, -34), bristle);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(MouthPainter old) => old.zone != zone || old.sweep != sweep;
}
