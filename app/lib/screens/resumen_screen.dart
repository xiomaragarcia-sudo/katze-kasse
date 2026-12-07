import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../core/cambios.dart';
import '../core/formato.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../widgets/comunes.dart';
import 'categorias_screen.dart';

/// Resumen mensual: ingresos, gastos, ahorro y gráfico de gastos por categoría.
class ResumenScreen extends StatefulWidget {
  const ResumenScreen({super.key});
  @override
  State<ResumenScreen> createState() => _ResumenScreenState();
}

class _ResumenScreenState extends State<ResumenScreen> {
  DateTime _mes = DateTime(DateTime.now().year, DateTime.now().month);
  Resumen? _r;
  String? _error;
  int _tocado = -1;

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
      final r = await Api.instance.resumen(desde: _mes, hasta: DateTime(_mes.year, _mes.month + 1));
      if (mounted) {
        setState(() {
          _r = r;
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    }
  }

  void _cambiarMes(int d) {
    setState(() {
      _mes = DateTime(_mes.year, _mes.month + d);
      _r = null;
    });
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    final esMesActual = _mes.year == DateTime.now().year && _mes.month == DateTime.now().month;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumen'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoriasScreen())),
            icon: const Icon(Icons.category_rounded, color: KColors.tinta),
            label: const Text('Categorías', style: TextStyle(color: KColors.tinta)),
          ),
        ],
      ),
      body: _r == null
          ? (_error != null ? VistaError(mensaje: _error!, onReintentar: _cargar) : const Cargando())
          : RefreshIndicator(
              color: KColors.durazno,
              onRefresh: _cargar,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 30),
                children: [
                  Row(
                    children: [
                      IconButton(onPressed: () => _cambiarMes(-1), icon: const Icon(Icons.chevron_left_rounded)),
                      Expanded(
                        child: Text(
                          capitalizar(mesAnio(_mes)),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                      ),
                      IconButton(
                        onPressed: esMesActual ? null : () => _cambiarMes(1),
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _Total(
                        'Ingresos',
                        _r!.ingresosPeriodo,
                        KColors.ingreso,
                        KColors.ingresoSuave,
                        Icons.north_east_rounded,
                      ),
                      const SizedBox(width: 10),
                      _Total('Gastos', _r!.gastosPeriodo, KColors.gasto, KColors.gastoSuave, Icons.south_east_rounded),
                      const SizedBox(width: 10),
                      _Total('Ahorro', _r!.ahorradoPeriodo, KColors.lila, KColors.lilaSuave, Icons.savings_rounded),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Tarjeta(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Gastos por categoría', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text(
                          'Balance del mes: ${soles(_r!.ingresosPeriodo - _r!.gastosPeriodo - _r!.ahorradoPeriodo)}',
                          style: const TextStyle(color: KColors.gris, fontSize: 12.5),
                        ),
                        if (_r!.porCategoria.isEmpty)
                          const Vacio(titulo: 'Sin gastos este mes', subtitulo: '¡Tu gatito está orgulloso!')
                        else ...[
                          SizedBox(
                            height: 210,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 3,
                                centerSpaceRadius: 48,
                                pieTouchData: PieTouchData(
                                  touchCallback: (e, resp) {
                                    if (!e.isInterestedForInteractions || resp?.touchedSection == null) {
                                      setState(() => _tocado = -1);
                                      return;
                                    }
                                    setState(() => _tocado = resp!.touchedSection!.touchedSectionIndex);
                                  },
                                ),
                                sections: [
                                  for (final (i, c) in _r!.porCategoria.indexed)
                                    PieChartSectionData(
                                      value: c.total,
                                      color: KColors.hex(c.color),
                                      radius: i == _tocado ? 58 : 48,
                                      title: '${(c.total * 100 / _r!.gastosPeriodo).round()}%',
                                      titleStyle: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                        color: KColors.tinta,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final c in _r!.porCategoria)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  IconoCirculo(icon: icono(c.icono), color: KColors.hex(c.color), size: 36),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(c.nombre, style: const TextStyle(fontWeight: FontWeight.w500)),
                                  ),
                                  Text(soles(c.total), style: const TextStyle(fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _Total extends StatelessWidget {
  final String titulo;
  final double monto;
  final Color color, suave;
  final IconData icon;
  const _Total(this.titulo, this.monto, this.color, this.suave, this.icon);
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: suave, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            titulo,
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          FittedBox(
            child: Text(
              soles(monto),
              style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
        ],
      ),
    ),
  );
}
