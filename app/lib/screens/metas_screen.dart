import 'package:material_ui/material_ui.dart';

import '../core/cambios.dart';
import '../core/formato.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../widgets/comunes.dart';
import 'meta_detalle_screen.dart';
import 'meta_form.dart';

/// Lista de metas de ahorro con su progreso.
class MetasScreen extends StatefulWidget {
  const MetasScreen({super.key});
  @override
  State<MetasScreen> createState() => _MetasScreenState();
}

class _MetasScreenState extends State<MetasScreen> {
  List<Meta>? _metas;
  String? _error;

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
      final m = await Api.instance.metas();
      if (mounted) {
        setState(() {
          _metas = m;
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _metas?.fold(0.0, (a, m) => a + m.ahorrado) ?? 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Metas de ahorro')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MetaForm())),
        backgroundColor: KColors.tinta,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nueva meta'),
      ),
      body: _metas == null
          ? (_error != null ? VistaError(mensaje: _error!, onReintentar: _cargar) : const Cargando())
          : RefreshIndicator(
              color: KColors.durazno,
              onRefresh: _cargar,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: KColors.lilaSuave, borderRadius: BorderRadius.circular(22)),
                    child: Row(
                      children: [
                        const Icon(Icons.savings_rounded, color: KColors.lila, size: 34),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Total en tus metas', style: TextStyle(color: KColors.tinta, fontSize: 13)),
                              Text(soles(total), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22)),
                            ],
                          ),
                        ),
                        Text(
                          '${_metas!.where((m) => m.cumplida).length}/${_metas!.length}\ncumplidas',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: KColors.gris, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_metas!.isEmpty)
                    const Vacio(
                      titulo: 'Aún no tienes metas',
                      subtitulo: 'Crea una meta y empieza a llenar tu alcancía',
                    )
                  else
                    for (final m in _metas!)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: MetaCard(
                          meta: m,
                          onTap: () =>
                              Navigator.push(context, MaterialPageRoute(builder: (_) => MetaDetalleScreen(meta: m))),
                        ),
                      ),
                ],
              ),
            ),
    );
  }
}

class MetaCard extends StatelessWidget {
  final Meta meta;
  final VoidCallback? onTap;
  const MetaCard({super.key, required this.meta, this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = (meta.ahorrado / meta.montoObjetivo).clamp(0.0, 1.0);
    final color = meta.cumplida ? KColors.ingreso : KColors.lila;
    return Tarjeta(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconoCirculo(icon: icono(meta.icono), color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meta.nombre, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                    Text(
                      meta.cumplida
                          ? '¡Meta cumplida!'
                          : meta.fechaLimite == null
                          ? 'Faltan ${soles(meta.falta)}'
                          : 'Faltan ${soles(meta.falta)} · hasta ${fechaCorta(meta.fechaLimite!)}',
                      style: TextStyle(color: meta.cumplida ? KColors.ingreso : KColors.gris, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              Text(
                '${(p * 100).round()}%',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: color),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: p,
              minHeight: 10,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(soles(meta.ahorrado), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const Spacer(),
              Text(soles(meta.montoObjetivo), style: const TextStyle(color: KColors.gris, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }
}
