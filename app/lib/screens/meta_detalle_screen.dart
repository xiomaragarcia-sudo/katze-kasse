import 'package:material_ui/material_ui.dart';

import '../core/cambios.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../widgets/comunes.dart';
import '../widgets/gatito.dart';
import 'meta_form.dart';
import 'metas_screen.dart';
import 'movimiento_form.dart';
import 'shell.dart';

/// Detalle de una meta: progreso e historial de depósitos.
class MetaDetalleScreen extends StatefulWidget {
  final Meta meta;
  const MetaDetalleScreen({super.key, required this.meta});
  @override
  State<MetaDetalleScreen> createState() => _MetaDetalleScreenState();
}

class _MetaDetalleScreenState extends State<MetaDetalleScreen> {
  late Meta _meta = widget.meta;
  List<Movimiento>? _depositos;

  @override
  void initState() {
    super.initState();
    cambios.addListener(_cargar);
    _cargar();
  }

  @override
  void dispose() {
    cambios.removeListener(_cargar);
    super.dispose();
  }

  Future<void> _cargar() async {
    try {
      final r = await Future.wait([Api.instance.metas(), Api.instance.movimientos(metaId: widget.meta.id)]);
      if (!mounted) return;
      final metas = r[0] as List<Meta>;
      final actual = metas.where((m) => m.id == widget.meta.id).firstOrNull;
      if (actual == null) return; // fue eliminada
      setState(() {
        _meta = actual;
        _depositos = r[1] as List<Movimiento>;
      });
    } on ApiException catch (e) {
      if (mounted) mostrarMensaje(context, e.mensaje, error: true);
    }
  }

  Future<void> _eliminar() async {
    if (!await confirmar(
      context,
      'Eliminar meta',
      '¿Eliminar "${_meta.nombre}"? También se borrarán sus ${_depositos?.length ?? 0} depósitos.',
    )) {
      return;
    }
    try {
      await Api.instance.eliminarMeta(_meta.id!);
      avisarCambio();
      if (!mounted) return;
      mostrarMensaje(context, 'Meta eliminada');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) mostrarMensaje(context, e.mensaje, error: true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Meta'),
      actions: [
        IconButton(
          tooltip: 'Editar',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MetaForm(meta: _meta))),
        ),
        IconButton(
          tooltip: 'Eliminar',
          icon: const Icon(Icons.delete_outline_rounded, color: KColors.gasto),
          onPressed: _eliminar,
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 30),
      children: [
        MetaCard(meta: _meta),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            side: const BorderSide(color: KColors.lila),
            foregroundColor: KColors.tinta,
          ),
          onPressed: () {
            tabActual.value = 1;
            Navigator.popUntil(context, (r) => r.isFirst);
          },
          icon: const Icon(Icons.savings_rounded, color: KColors.lila),
          label: const Text('Ir a la alcancía'),
        ),
        const SizedBox(height: 18),
        Text(
          'Depósitos (${_depositos?.length ?? 0})',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        const SizedBox(height: 10),
        if (_depositos == null)
          const Padding(padding: EdgeInsets.only(top: 20), child: Cargando())
        else if (_depositos!.isEmpty)
          const Vacio(titulo: 'Aún no hay depósitos', subtitulo: 'Usa la alcancía para ahorrar en esta meta')
        else
          for (final d in _depositos!)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MovimientoTile(
                m: d,
                mostrarFecha: true,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MovimientoForm(movimiento: d))),
              ),
            ),
        if (_meta.cumplida) ...[
          const SizedBox(height: 10),
          const Center(child: Gatito(size: 110, conMoneda: true)),
          const Center(
            child: Text('¡Lo lograste!', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          ),
        ],
      ],
    ),
  );
}
