import 'package:material_ui/material_ui.dart';

import '../core/formato.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'gatito.dart';

/// Tarjeta blanca redondeada usada en toda la app.
class Tarjeta extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final VoidCallback? onTap;
  const Tarjeta({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: KColors.borde),
        ),
        child: child,
      ),
    ),
  );
}

class Cargando extends StatelessWidget {
  final String texto;
  const Cargando({super.key, this.texto = 'Cargando...'});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Gatito(size: 90, animo: Animo.dormido),
        const SizedBox(height: 12),
        const SizedBox(width: 120, child: LinearProgressIndicator(minHeight: 4, color: KColors.durazno)),
        const SizedBox(height: 10),
        Text(texto, style: const TextStyle(color: KColors.gris)),
      ],
    ),
  );
}

class VistaError extends StatelessWidget {
  final String mensaje;
  final VoidCallback onReintentar;
  const VistaError({super.key, required this.mensaje, required this.onReintentar});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Gatito(size: 100, animo: Animo.sorprendido),
          const SizedBox(height: 16),
          const Text('Ups, algo salió mal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(color: KColors.gris),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: 180,
            child: FilledButton.icon(
              onPressed: onReintentar,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ),
        ],
      ),
    ),
  );
}

class Vacio extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  const Vacio({super.key, required this.titulo, this.subtitulo = ''});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
    child: Column(
      children: [
        const Gatito(size: 96, animo: Animo.dormido),
        const SizedBox(height: 12),
        Text(titulo, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        if (subtitulo.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            subtitulo,
            textAlign: TextAlign.center,
            style: const TextStyle(color: KColors.gris),
          ),
        ],
      ],
    ),
  );
}

/// Círculo de color con el icono de una categoría o meta.
class IconoCirculo extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const IconoCirculo({super.key, required this.icon, required this.color, this.size = 46});
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(size * 0.36)),
    child: Icon(icon, color: Color.lerp(color, KColors.tinta, 0.45), size: size * 0.5),
  );
}

/// Fila de un movimiento (ingreso, gasto o ahorro).
class MovimientoTile extends StatelessWidget {
  final Movimiento m;
  final VoidCallback? onTap;
  final bool mostrarFecha;
  const MovimientoTile({super.key, required this.m, this.onTap, this.mostrarFecha = false});

  @override
  Widget build(BuildContext context) {
    final esAhorro = m.tipo == 'ahorro';
    final color = esAhorro ? KColors.lila : KColors.hex(m.categoriaColor);
    final signo = m.tipo == 'ingreso' ? '+' : '-';
    return Tarjeta(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          IconoCirculo(icon: esAhorro ? Icons.savings_rounded : icono(m.categoriaIcono), color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  [
                    mostrarFecha ? fechaCorta(m.fecha) : null,
                    hora(m.fecha),
                    if (m.nota?.isNotEmpty == true) m.nota,
                  ].whereType<String>().join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: KColors.gris, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$signo ${soles(m.monto)}',
            style: TextStyle(fontWeight: FontWeight.w700, color: KColors.porTipo(m.tipo), fontSize: 15),
          ),
        ],
      ),
    );
  }
}

void mostrarMensaje(BuildContext context, String texto, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto), backgroundColor: error ? KColors.gasto : KColors.tinta));
}

Future<bool> confirmar(BuildContext context, String titulo, String mensaje) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: KColors.papel,
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: KColors.gasto),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    ) ??
    false;

/// Selector de icono en cuadrícula.
class SelectorIcono extends StatelessWidget {
  final String valor;
  final Color color;
  final ValueChanged<String> onChanged;
  final List<String>? opciones;
  const SelectorIcono({
    super.key,
    required this.valor,
    required this.onChanged,
    this.color = KColors.durazno,
    this.opciones,
  });

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final k in opciones ?? kIconos.keys)
        GestureDetector(
          onTap: () => onChanged(k),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: k == valor ? color.withValues(alpha: 0.3) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: k == valor ? Color.lerp(color, KColors.tinta, 0.3)! : KColors.borde,
                width: 1.5,
              ),
            ),
            child: Icon(kIconos[k], color: KColors.tinta, size: 22),
          ),
        ),
    ],
  );
}

class Etiqueta extends StatelessWidget {
  final String texto;
  const Etiqueta(this.texto, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 18),
    child: Text(
      texto,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, color: KColors.gris),
    ),
  );
}
