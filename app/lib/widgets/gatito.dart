import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

enum Animo { feliz, dormido, sorprendido }

/// Mascota de Katze Kasse: un gatito redondo dibujado a mano con CustomPainter.
class Gatito extends StatelessWidget {
  final double size;
  final Animo animo;
  final Color color;
  final bool conMoneda;
  const Gatito({
    super.key,
    this.size = 120,
    this.animo = Animo.feliz,
    this.color = const Color(0xFFFFE2C4),
    this.conMoneda = false,
  });

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _GatitoPainter(animo, color, conMoneda));
}

class _GatitoPainter extends CustomPainter {
  final Animo animo;
  final Color color;
  final bool conMoneda;
  _GatitoPainter(this.animo, this.color, this.conMoneda);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final linea = Paint()
      ..color = KColors.tinta
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.03
      ..strokeCap = StrokeCap.round;
    final relleno = Paint()..color = color;
    final interior = Paint()..color = const Color(0xFFFFB8C2);

    // Orejas
    for (final dir in [-1.0, 1.0]) {
      final oreja = Path()
        ..moveTo(w * (0.5 + dir * 0.36), w * 0.42)
        ..lineTo(w * (0.5 + dir * 0.32), w * 0.10)
        ..lineTo(w * (0.5 + dir * 0.08), w * 0.27)
        ..close();
      canvas.drawPath(oreja, relleno);
      canvas.drawPath(oreja, linea);
      final dentro = Path()
        ..moveTo(w * (0.5 + dir * 0.30), w * 0.33)
        ..lineTo(w * (0.5 + dir * 0.29), w * 0.18)
        ..lineTo(w * (0.5 + dir * 0.17), w * 0.27)
        ..close();
      canvas.drawPath(dentro, interior);
    }

    // Cabeza (óvalo ancho)
    final cabeza = Rect.fromCenter(center: Offset(w * 0.5, w * 0.56), width: w * 0.86, height: w * 0.70);
    canvas.drawOval(cabeza, relleno);
    canvas.drawOval(cabeza, linea);

    // Manchita en la frente
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, w * 0.30), width: w * 0.16, height: w * 0.08),
      Paint()..color = KColors.durazno.withValues(alpha: 0.55),
    );

    // Ojos
    final ojoY = w * 0.54;
    for (final x in [0.33, 0.67]) {
      final c = Offset(w * x, ojoY);
      switch (animo) {
        case Animo.feliz:
          canvas.drawArc(Rect.fromCenter(center: c, width: w * 0.12, height: w * 0.10), math.pi, math.pi, false, linea);
        case Animo.dormido:
          canvas.drawArc(
            Rect.fromCenter(center: c.translate(0, -w * 0.02), width: w * 0.12, height: w * 0.08),
            0,
            math.pi,
            false,
            linea,
          );
        case Animo.sorprendido:
          canvas.drawCircle(c, w * 0.045, Paint()..color = KColors.tinta);
          canvas.drawCircle(c.translate(w * 0.015, -w * 0.015), w * 0.014, Paint()..color = Colors.white);
      }
    }

    // Cachetes
    final rubor = Paint()..color = const Color(0xFFFF9AA8).withValues(alpha: 0.6);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.22, w * 0.64), width: w * 0.13, height: w * 0.07), rubor);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.78, w * 0.64), width: w * 0.13, height: w * 0.07), rubor);

    // Nariz y boca (forma de "w")
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, w * 0.61), width: w * 0.06, height: w * 0.04),
      Paint()..color = const Color(0xFFFF8FA0),
    );
    final boca = Path()
      ..moveTo(w * 0.42, w * 0.65)
      ..quadraticBezierTo(w * 0.46, w * 0.70, w * 0.5, w * 0.645)
      ..quadraticBezierTo(w * 0.54, w * 0.70, w * 0.58, w * 0.65);
    canvas.drawPath(boca, linea..strokeWidth = w * 0.022);

    // Bigotes
    final bigote = Paint()
      ..color = KColors.tinta.withValues(alpha: 0.7)
      ..strokeWidth = w * 0.015
      ..strokeCap = StrokeCap.round;
    for (final dir in [-1.0, 1.0]) {
      canvas.drawLine(Offset(w * (0.5 + dir * 0.30), w * 0.60), Offset(w * (0.5 + dir * 0.46), w * 0.57), bigote);
      canvas.drawLine(Offset(w * (0.5 + dir * 0.30), w * 0.65), Offset(w * (0.5 + dir * 0.46), w * 0.67), bigote);
    }

    if (animo == Animo.dormido) {
      final tp = TextPainter(
        text: TextSpan(
          text: 'z z',
          style: TextStyle(color: KColors.lila, fontSize: w * 0.14, fontWeight: FontWeight.w700),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(w * 0.86, -w * 0.04));
    }

    if (conMoneda) {
      final c = Offset(w * 0.5, w * 0.92);
      canvas.drawCircle(c, w * 0.11, Paint()..color = const Color(0xFFF7C948));
      canvas.drawCircle(c, w * 0.11, linea..strokeWidth = w * 0.022);
      final tp = TextPainter(
        text: TextSpan(
          text: 'S/',
          style: TextStyle(color: KColors.tinta, fontSize: w * 0.09, fontWeight: FontWeight.w800),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _GatitoPainter old) => old.animo != animo || old.color != color;
}
