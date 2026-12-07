import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/cambios.dart';
import '../core/formato.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../widgets/comunes.dart';

/// Crear o editar un movimiento (gasto, ingreso o ahorro).
class MovimientoForm extends StatefulWidget {
  final Movimiento? movimiento;
  final DateTime? fechaInicial;
  const MovimientoForm({super.key, this.movimiento, this.fechaInicial});
  @override
  State<MovimientoForm> createState() => _MovimientoFormState();
}

class _MovimientoFormState extends State<MovimientoForm> {
  final _form = GlobalKey<FormState>();
  late String _tipo = widget.movimiento?.tipo ?? 'gasto';
  late final _monto = TextEditingController(
    text: widget.movimiento == null ? '' : widget.movimiento!.monto.toStringAsFixed(2),
  );
  late final _nota = TextEditingController(text: widget.movimiento?.nota ?? '');
  late DateTime _fecha = widget.movimiento?.fecha ?? widget.fechaInicial ?? DateTime.now();
  late int? _categoriaId = widget.movimiento?.categoriaId;
  late int? _metaId = widget.movimiento?.metaId;

  List<Categoria>? _categorias;
  List<Meta>? _metas;
  bool _guardando = false;

  bool get _editando => widget.movimiento != null;

  @override
  void initState() {
    super.initState();
    _cargarOpciones();
  }

  Future<void> _cargarOpciones() async {
    try {
      final r = await Future.wait([Api.instance.categorias(), Api.instance.metas()]);
      if (!mounted) return;
      setState(() {
        _categorias = r[0] as List<Categoria>;
        _metas = r[1] as List<Meta>;
      });
    } on ApiException catch (e) {
      if (mounted) mostrarMensaje(context, e.mensaje, error: true);
    }
  }

  Future<void> _elegirFecha() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_fecha));
    setState(() => _fecha = DateTime(d.year, d.month, d.day, t?.hour ?? _fecha.hour, t?.minute ?? _fecha.minute));
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    if (_tipo != 'ahorro' && _categoriaId == null) {
      mostrarMensaje(context, 'Elige una categoría', error: true);
      return;
    }
    if (_tipo == 'ahorro' && _metaId == null) {
      mostrarMensaje(context, 'Elige una meta', error: true);
      return;
    }
    setState(() => _guardando = true);
    final m = Movimiento(
      id: widget.movimiento?.id,
      tipo: _tipo,
      monto: double.parse(_monto.text.replaceAll(',', '.')),
      categoriaId: _tipo == 'ahorro' ? null : _categoriaId,
      metaId: _tipo == 'ahorro' ? _metaId : null,
      nota: _nota.text.trim(),
      fecha: _fecha,
    );
    try {
      _editando ? await Api.instance.editarMovimiento(m) : await Api.instance.crearMovimiento(m);
      avisarCambio();
      if (!mounted) return;
      mostrarMensaje(context, _editando ? 'Movimiento actualizado' : 'Movimiento registrado');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarMensaje(context, e.mensaje, error: true);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _eliminar() async {
    final m = widget.movimiento!;
    if (!await confirmar(context, 'Eliminar movimiento', '¿Eliminar "${m.titulo}" de ${soles(m.monto)}?')) return;
    try {
      await Api.instance.eliminarMovimiento(m.id!);
      avisarCambio();
      if (!mounted) return;
      mostrarMensaje(context, 'Movimiento eliminado');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarMensaje(context, e.mensaje, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = KColors.porTipo(_tipo);
    final cats = _categorias?.where((c) => c.tipo == _tipo).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar movimiento' : 'Nuevo movimiento'),
        actions: [
          if (_editando)
            IconButton(
              tooltip: 'Eliminar',
              onPressed: _eliminar,
              icon: const Icon(Icons.delete_outline_rounded, color: KColors.gasto),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
          children: [
            SegmentedButton<String>(
              segments: [
                const ButtonSegment(value: 'gasto', label: Text('Gasto'), icon: Icon(Icons.south_east_rounded)),
                const ButtonSegment(value: 'ingreso', label: Text('Ingreso'), icon: Icon(Icons.north_east_rounded)),
                if (_tipo == 'ahorro')
                  const ButtonSegment(value: 'ahorro', label: Text('Ahorro'), icon: Icon(Icons.savings_rounded)),
              ],
              selected: {_tipo},
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: KColors.suavePorTipo(_tipo),
                selectedForegroundColor: color,
                backgroundColor: Colors.white,
              ),
              onSelectionChanged: (s) => setState(() {
                _tipo = s.first;
                _categoriaId = null;
              }),
            ),
            const Etiqueta('Monto'),
            TextFormField(
              controller: _monto,
              autofocus: !_editando,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: color),
              decoration: const InputDecoration(prefixText: 'S/ ', hintText: '0.00'),
              validator: (v) {
                final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                if (n == null) return 'Ingresa un monto';
                if (n <= 0) return 'El monto debe ser mayor a 0';
                if (n > 1000000) return 'Monto demasiado grande';
                return null;
              },
            ),
            if (_tipo == 'ahorro') ...[
              const Etiqueta('Meta'),
              if (_metas == null)
                const LinearProgressIndicator(color: KColors.durazno)
              else
                DropdownButtonFormField<int>(
                  initialValue: _metaId,
                  items: [for (final m in _metas!) DropdownMenuItem(value: m.id, child: Text(m.nombre))],
                  onChanged: (v) => setState(() => _metaId = v),
                ),
            ] else ...[
              const Etiqueta('Categoría'),
              if (cats == null)
                const LinearProgressIndicator(color: KColors.durazno)
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in cats)
                      ChoiceChip(
                        avatar: Icon(icono(c.icono), size: 18, color: KColors.tinta),
                        label: Text(c.nombre),
                        selected: _categoriaId == c.id,
                        showCheckmark: false,
                        selectedColor: KColors.hex(c.color).withValues(alpha: 0.45),
                        backgroundColor: Colors.white,
                        side: BorderSide(color: _categoriaId == c.id ? KColors.hex(c.color) : KColors.borde),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        onSelected: (_) => setState(() => _categoriaId = c.id),
                      ),
                  ],
                ),
            ],
            const Etiqueta('Fecha y hora'),
            Tarjeta(
              onTap: _elegirFecha,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.event_rounded, color: KColors.gris),
                  const SizedBox(width: 12),
                  Expanded(child: Text('${capitalizar(fechaLarga(_fecha))} · ${hora(_fecha)}')),
                  const Icon(Icons.edit_calendar_rounded, color: KColors.gris, size: 20),
                ],
              ),
            ),
            const Etiqueta('Nota (opcional)'),
            TextFormField(
              controller: _nota,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Ej: almuerzo con amigos'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: _guardando
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                    )
                  : Text(_editando ? 'Guardar cambios' : 'Registrar'),
            ),
          ],
        ),
      ),
    );
  }
}
