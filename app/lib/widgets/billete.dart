import 'package:material_ui/material_ui.dart';

import 'gatito.dart';

/// Billete ilustrado (no es una reproducción del billete real): color y valor en soles.
class Billete extends StatelessWidget {
  final int valor;
  final double ancho;
  const Billete({super.key, required this.valor, this.ancho = 150});

  static const valores = [10, 20, 50, 100, 200];

  static (Color, Color) colores(int v) => switch (v) {
    10 => (const Color(0xFF8BCF9B), const Color(0xFF3E8E5A)),
    20 => (const Color(0xFFF6C08A), const Color(0xFFB86E2B)),
    50 => (const Color(0xFFF4A3A3), const Color(0xFFB54848)),
    100 => (const Color(0xFF9EC5F0), const Color(0xFF2F6BB0)),
    _ => (const Color(0xFFD5B6EE), const Color(0xFF7D4BA8)),
  };

  @override
  Widget build(BuildContext context) {
    final (claro, oscuro) = colores(valor);
    final alto = ancho * 0.5;
    return Container(
      width: ancho,
      height: alto,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [claro, Color.lerp(claro, Colors.white, 0.45)!, claro]),
        borderRadius: BorderRadius.circular(ancho * 0.05),
        border: Border.all(color: oscuro.withValues(alpha: 0.6), width: 1.2),
        boxShadow: [BoxShadow(color: oscuro.withValues(alpha: 0.18), blurRadius: 6, offset: const Offset(0, 3))],
      ),
      padding: EdgeInsets.all(ancho * 0.04),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ancho * 0.03),
          border: Border.all(color: oscuro.withValues(alpha: 0.35), width: 1),
        ),
        child: Stack(
          children: [
            Positioned(
              left: ancho * 0.03,
              top: ancho * 0.02,
              child: Text(
                '$valor',
                style: TextStyle(fontSize: ancho * 0.11, fontWeight: FontWeight.w800, color: oscuro),
              ),
            ),
            Positioned(
              right: ancho * 0.03,
              bottom: ancho * 0.01,
              child: Text(
                'S/ $valor',
                style: TextStyle(fontSize: ancho * 0.13, fontWeight: FontWeight.w800, color: oscuro),
              ),
            ),
            Positioned(
              right: ancho * 0.05,
              top: ancho * 0.03,
              child: Text(
                'KATZE KASSE',
                style: TextStyle(
                  fontSize: ancho * 0.045,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w700,
                  color: oscuro.withValues(alpha: 0.7),
                ),
              ),
            ),
            Positioned(
              left: ancho * 0.04,
              bottom: 0,
              child: Opacity(
                opacity: 0.85,
                child: Gatito(size: ancho * 0.22, color: Color.lerp(claro, Colors.white, 0.5)!),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
