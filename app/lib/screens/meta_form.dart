import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/cambios.dart';
import '../core/formato.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../widgets/comunes.dart';

const _iconosMeta = [
  'savings',
  'laptop',
  'flight',
  'shield',
  'home',
  'phone_iphone',
  'school',
  'celebration',
  'pets',
  'checkroom',
  'favorite',
  'sports_esports',
];

/// Crear o editar una meta de ahorro.
class MetaForm extends StatefulWidget {
  final Meta? meta;
  const MetaForm({super.key, this.meta});
  @override
  State<MetaForm> createState() => _MetaFormState();
}

class _MetaFormState extends State<MetaForm> {
  final _form = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.meta?.nombre ?? '');
  late final _monto = TextEditingController(text: widget.meta?.montoObjetivo.toStringAsFixed(2) ?? '');
  late String _icono = widget.meta?.icono ?? 'savings';
  late DateTime? _fecha = widget.meta?.fechaLimite;
  bool _guardando = false;
  bool get _editando => widget.meta != null;

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _guardando = true);
    final m = Meta(
      id: widget.meta?.id,
      nombre: _nombre.text.trim(),
      icono: _icono,
      montoObjetivo: double.parse(_monto.text.replaceAll(',', '.')),
      fechaLimite: _fecha,
    );
    try {
      _editando ? await Api.instance.editarMeta(m) : await Api.instance.crearMeta(m);
      avisarCambio();
      if (!mounted) return;
      mostrarMensaje(context, _editando ? 'Meta actualizada' : 'Meta creada');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarMensaje(context, e.mensaje, error: true);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_editando ? 'Editar meta' : 'Nueva meta')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        children: [
          const Etiqueta('Nombre de la meta'),
          TextFormField(
            controller: _nombre,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Ej: Laptop nueva'),
            validator: (v) => (v ?? '').trim().length < 2 ? 'Escribe un nombre' : null,
          ),
          const Etiqueta('¿Cuánto quieres ahorrar?'),
          TextFormField(
            controller: _monto,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: KColors.lila),
            decoration: const InputDecoration(prefixText: 'S/ ', hintText: '0.00'),
            validator: (v) {
              final n = double.tryParse((v ?? '').replaceAll(',', '.'));
              if (n == null) return 'Ingresa un monto';
              if (n <= 0) return 'Debe ser mayor a 0';
              return null;
            },
          ),
          const Etiqueta('Fecha límite (opcional)'),
          Tarjeta(
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _fecha ?? DateTime.now().add(const Duration(days: 30)),
                firstDate: DateTime(2024),
                lastDate: DateTime(2035),
              );
              if (d != null) setState(() => _fecha = d);
            },
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.event_rounded, color: KColors.gris),
                const SizedBox(width: 12),
                Expanded(child: Text(_fecha == null ? 'Sin fecha límite' : capitalizar(fechaLarga(_fecha!)))),
                if (_fecha != null)
                  IconButton(
                    onPressed: () => setState(() => _fecha = null),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
              ],
            ),
          ),
          const Etiqueta('Icono'),
          SelectorIcono(
            valor: _icono,
            color: KColors.lila,
            opciones: _iconosMeta,
            onChanged: (v) => setState(() => _icono = v),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _guardando ? null : _guardar,
            child: _guardando
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                  )
                : Text(_editando ? 'Guardar cambios' : 'Crear meta'),
          ),
        ],
      ),
    ),
  );
}
