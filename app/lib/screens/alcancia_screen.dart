import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/cambios.dart';
import '../core/formato.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../widgets/billete.dart';
import '../widgets/comunes.dart';
import '../widgets/gatito.dart';

/// Alcancía: toca billetes para apilarlos y deposítalos en una meta (crea un movimiento "ahorro").
class AlcanciaScreen extends StatefulWidget {
  const AlcanciaScreen({super.key});
  @override
  State<AlcanciaScreen> createState() => _AlcanciaScreenState();
}

class _Toque {
  final int valor, cantidad;
  final double giro, dx;
  _Toque(this.valor, this.cantidad, this.giro, this.dx);
}

class _AlcanciaScreenState extends State<AlcanciaScreen> {
  final _rnd = math.Random();
  List<Meta>? _metas;
  String? _error;
  int? _metaId;
  int _mult = 1;
  final _pila = <_Toque>[];
  bool _guardando = false;
  bool _celebrar = false;

  double get _total => _pila.fold(0, (a, t) => a + t.valor * t.cantidad);
  Meta? get _meta => _metas?.where((m) => m.id == _metaId).firstOrNull;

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
      final metas = await Api.instance.metas();
      if (!mounted) return;
      setState(() {
        _error = null;
        _metas = metas;
        if (_meta == null) _metaId = (metas.where((m) => !m.cumplida).firstOrNull ?? metas.firstOrNull)?.id;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    }
  }

  void _agregar(int valor) {
    HapticFeedback.lightImpact();
    setState(() {
      _celebrar = false;
      _pila.add(_Toque(valor, _mult, (_rnd.nextDouble() - 0.5) * 0.25, (_rnd.nextDouble() - 0.5) * 40));
    });
  }

  Future<void> _depositar() async {
    if (_meta == null || _pila.isEmpty) return;
    final conteo = <int, int>{};
    for (final t in _pila) {
      conteo[t.valor] = (conteo[t.valor] ?? 0) + t.cantidad;
    }
    final detalle = (conteo.keys.toList()..sort((a, b) => b - a)).map((v) => '${conteo[v]}x S/$v').join(', ');
    setState(() => _guardando = true);
    try {
      await Api.instance.crearMovimiento(
        Movimiento(tipo: 'ahorro', monto: _total, metaId: _metaId, nota: 'Alcancía: $detalle', fecha: DateTime.now()),
      );
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      mostrarMensaje(context, '${soles(_total)} guardados en "${_meta!.nombre}"');
      setState(() {
        _pila.clear();
        _celebrar = true;
      });
      avisarCambio();
    } on ApiException catch (e) {
      if (mounted) mostrarMensaje(context, e.mensaje, error: true);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_metas == null) {
      return SafeArea(
        child: _error != null ? VistaError(mensaje: _error!, onReintentar: _cargar) : const Cargando(),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Alcancía')),
      body: _metas!.isEmpty
          ? const Vacio(
              titulo: 'Primero crea una meta',
              subtitulo: 'Ve a la pestaña Metas y crea tu primera meta de ahorro',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
              children: [
                // Selector de meta
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _metas!.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final m = _metas![i];
                      return ChoiceChip(
                        avatar: Icon(icono(m.icono), size: 18, color: KColors.tinta),
                        label: Text(m.nombre),
                        selected: m.id == _metaId,
                        showCheckmark: false,
                        selectedColor: KColors.lilaSuave,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: m.id == _metaId ? KColors.lila : KColors.borde),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        onSelected: (_) => setState(() => _metaId = m.id),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                if (_meta != null) _ProgresoMeta(meta: _meta!, extra: _total),
                const SizedBox(height: 14),
                // Mesa donde se apilan los billetes
                Container(
                  height: 230,
                  decoration: BoxDecoration(
                    color: KColors.papel,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: KColors.borde, width: 1.5),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (_pila.isEmpty)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Gatito(size: 96, animo: _celebrar ? Animo.feliz : Animo.dormido, conMoneda: _celebrar),
                            const SizedBox(height: 8),
                            Text(
                              _celebrar ? '¡Bien hecho! Sigue ahorrando' : 'Toca un billete para empezar',
                              style: const TextStyle(color: KColors.gris),
                            ),
                          ],
                        ),
                      for (final (i, t) in (_pila.length > 12 ? _pila.sublist(_pila.length - 12) : _pila).indexed)
                        TweenAnimationBuilder<double>(
                          key: ValueKey(t),
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 380),
                          curve: Curves.easeOutBack,
                          builder: (_, v, child) => Transform.translate(
                            offset: Offset(t.dx, -60 * (1 - v) - i * 2.5 + 20),
                            child: Transform.rotate(
                              angle: t.giro,
                              child: Opacity(opacity: v.clamp(0, 1), child: child),
                            ),
                          ),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Billete(valor: t.valor, ancho: 190),
                              if (t.cantidad > 1)
                                Positioned(
                                  right: -8,
                                  top: -8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: KColors.tinta,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'x${t.cantidad}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      if (_pila.isNotEmpty)
                        Positioned(
                          right: 10,
                          top: 10,
                          child: Material(
                            color: Colors.white,
                            shape: const StadiumBorder(side: BorderSide(color: KColors.borde)),
                            child: InkWell(
                              customBorder: const StadiumBorder(),
                              onTap: () => setState(() => _pila.removeLast()),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                child: Row(
                                  children: [
                                    Icon(Icons.undo_rounded, size: 18),
                                    SizedBox(width: 4),
                                    Text('Deshacer', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        left: 14,
                        bottom: 10,
                        child: Text(
                          'Por depositar: ${solesCorto(_total)}',
                          style: const TextStyle(fontWeight: FontWeight.w700, color: KColors.tinta),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Multiplicador
                Row(
                  children: [
                    const Text('Cantidad por toque', style: TextStyle(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 1, label: Text('x1')),
                        ButtonSegment(value: 5, label: Text('x5')),
                        ButtonSegment(value: 10, label: Text('x10')),
                      ],
                      selected: {_mult},
                      showSelectedIcon: false,
                      style: SegmentedButton.styleFrom(
                        selectedBackgroundColor: KColors.tinta,
                        selectedForegroundColor: Colors.white,
                        backgroundColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                      ),
                      onSelectionChanged: (s) => setState(() => _mult = s.first),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Billetes para tocar
                SizedBox(
                  height: 92,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: Billete.valores.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, i) {
                      final v = Billete.valores[i];
                      final n = _pila.where((t) => t.valor == v).fold(0, (a, t) => a + t.cantidad);
                      return GestureDetector(
                        onTap: () => _agregar(v),
                        child: Column(
                          children: [
                            Billete(valor: v, ancho: 116),
                            const SizedBox(height: 6),
                            Text(
                              n == 0 ? 'S/ $v' : 'S/ $v  x $n',
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _pila.isEmpty || _guardando || _meta == null ? null : _depositar,
                  icon: _guardando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                        )
                      : const Icon(Icons.savings_rounded),
                  label: Text(_pila.isEmpty ? 'Depositar' : 'Depositar ${solesCorto(_total)}'),
                ),
              ],
            ),
    );
  }
}

class _ProgresoMeta extends StatelessWidget {
  final Meta meta;
  final double extra;
  const _ProgresoMeta({required this.meta, this.extra = 0});

  @override
  Widget build(BuildContext context) {
    final actual = (meta.ahorrado / meta.montoObjetivo).clamp(0.0, 1.0);
    final conExtra = ((meta.ahorrado + extra) / meta.montoObjetivo).clamp(0.0, 1.0);
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconoCirculo(icon: icono(meta.icono), color: KColors.lila, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meta.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(
                      '${soles(meta.ahorrado)} de ${soles(meta.montoObjetivo)}',
                      style: const TextStyle(color: KColors.gris, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              Text(
                '${(conExtra * 100).round()}%',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: KColors.lila),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: 12,
              child: Stack(
                children: [
                  Container(color: KColors.lilaSuave),
                  FractionallySizedBox(
                    widthFactor: conExtra,
                    child: Container(color: KColors.lila.withValues(alpha: 0.4)),
                  ),
                  FractionallySizedBox(
                    widthFactor: actual,
                    child: Container(color: KColors.lila),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
