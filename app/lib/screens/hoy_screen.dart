import 'package:material_ui/material_ui.dart';

import '../core/cambios.dart';
import '../core/formato.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../widgets/comunes.dart';
import '../widgets/gatito.dart';
import 'movimiento_form.dart';

/// Pantalla principal: saldo disponible y movimientos del día elegido.
class HoyScreen extends StatefulWidget {
  const HoyScreen({super.key});
  @override
  State<HoyScreen> createState() => _HoyScreenState();
}

class _HoyScreenState extends State<HoyScreen> {
  DateTime _dia = soloDia(DateTime.now());
  List<Movimiento>? _movs;
  double? _disponible;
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
    setState(() => _error = null);
    try {
      final fin = _dia.add(const Duration(days: 1));
      final r = await Future.wait([
        Api.instance.movimientos(desde: _dia, hasta: fin),
        Api.instance.resumen(desde: _dia, hasta: fin),
      ]);
      if (!mounted) return;
      setState(() {
        _movs = r[0] as List<Movimiento>;
        _disponible = (r[1] as Resumen).disponible;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    }
  }

  void _cambiarDia(int d) {
    setState(() {
      _dia = soloDia(_dia.add(Duration(days: d)));
      _movs = null;
    });
    _cargar();
  }

  Future<void> _elegirDia() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dia,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) {
      setState(() {
        _dia = d;
        _movs = null;
      });
      _cargar();
    }
  }

  Future<void> _abrirForm([Movimiento? m]) async {
    final ahora = DateTime.now();
    final fecha = mismoDia(_dia, ahora) ? ahora : _dia.add(const Duration(hours: 12));
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MovimientoForm(movimiento: m, fechaInicial: fecha),
      ),
    );
  }

  Future<bool> _eliminar(Movimiento m) async {
    if (!await confirmar(context, 'Eliminar movimiento', '¿Eliminar "${m.titulo}" de ${soles(m.monto)}?')) return false;
    try {
      await Api.instance.eliminarMovimiento(m.id!);
      if (mounted) mostrarMensaje(context, 'Movimiento eliminado');
      avisarCambio();
      return true;
    } on ApiException catch (e) {
      if (mounted) mostrarMensaje(context, e.mensaje, error: true);
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final esHoy = mismoDia(_dia, DateTime.now());
    final ingresos = _movs?.where((m) => m.tipo == 'ingreso').fold(0.0, (a, m) => a + m.monto) ?? 0;
    final gastos = _movs?.where((m) => m.tipo == 'gasto').fold(0.0, (a, m) => a + m.monto) ?? 0;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirForm(),
        backgroundColor: KColors.tinta,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      body: SafeArea(
        child: _error != null && _movs == null
            ? VistaError(mensaje: _error!, onReintentar: _cargar)
            : RefreshIndicator(
                color: KColors.durazno,
                onRefresh: _cargar,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
                  children: [
                    // Encabezado con saldo
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFFFFD9B3), Color(0xFFE5DAF5)]),
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Katze Kasse', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                                const SizedBox(height: 10),
                                const Text(
                                  'Disponible para gastar',
                                  style: TextStyle(color: KColors.tinta, fontSize: 13),
                                ),
                                FittedBox(
                                  child: Text(
                                    _disponible == null ? 'S/ ...' : soles(_disponible!),
                                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Gatito(size: 92, conMoneda: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Selector de día
                    Row(
                      children: [
                        _BotonDia(icon: Icons.chevron_left_rounded, onTap: () => _cambiarDia(-1)),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: _elegirDia,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Column(
                                children: [
                                  Text(
                                    esHoy ? 'Hoy' : capitalizar(diaSemana(_dia)),
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                                  ),
                                  Text(fechaCorta(_dia), style: const TextStyle(color: KColors.gris, fontSize: 12.5)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        _BotonDia(icon: Icons.chevron_right_rounded, onTap: esHoy ? null : () => _cambiarDia(1)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _MiniTotal(
                            titulo: 'Ingresos',
                            monto: ingresos,
                            color: KColors.ingreso,
                            suave: KColors.ingresoSuave,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MiniTotal(
                            titulo: 'Gastos',
                            monto: gastos,
                            color: KColors.gasto,
                            suave: KColors.gastoSuave,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text('Movimientos', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 10),
                    if (_movs == null)
                      const Padding(padding: EdgeInsets.only(top: 30), child: Cargando())
                    else if (_movs!.isEmpty)
                      Vacio(
                        titulo: esHoy ? 'Aún no hay movimientos hoy' : 'Sin movimientos este día',
                        subtitulo: 'Toca + para registrar un gasto o ingreso',
                      )
                    else
                      for (final m in _movs!)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Dismissible(
                            key: ValueKey('mov-${m.id}'),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (_) => _eliminar(m),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 22),
                              decoration: BoxDecoration(
                                color: KColors.gastoSuave,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: const Icon(Icons.delete_outline_rounded, color: KColors.gasto),
                            ),
                            child: MovimientoTile(m: m, onTap: () => _abrirForm(m)),
                          ),
                        ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _BotonDia extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _BotonDia({required this.icon, this.onTap});
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: KColors.borde),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: SizedBox(width: 46, height: 46, child: Icon(icon, color: onTap == null ? KColors.borde : KColors.tinta)),
    ),
  );
}

class _MiniTotal extends StatelessWidget {
  final String titulo;
  final double monto;
  final Color color, suave;
  const _MiniTotal({required this.titulo, required this.monto, required this.color, required this.suave});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(color: suave, borderRadius: BorderRadius.circular(18)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.w600),
        ),
        FittedBox(
          child: Text(
            soles(monto),
            style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 18),
          ),
        ),
      ],
    ),
  );
}
