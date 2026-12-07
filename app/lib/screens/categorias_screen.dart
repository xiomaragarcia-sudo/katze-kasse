import 'package:material_ui/material_ui.dart';

import '../core/cambios.dart';
import '../core/theme.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../widgets/comunes.dart';

/// CRUD de categorías de gastos e ingresos.
class CategoriasScreen extends StatefulWidget {
  const CategoriasScreen({super.key});
  @override
  State<CategoriasScreen> createState() => _CategoriasScreenState();
}

class _CategoriasScreenState extends State<CategoriasScreen> {
  List<Categoria>? _cats;
  String? _error;
  String _tipo = 'gasto';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final c = await Api.instance.categorias();
      if (mounted) {
        setState(() {
          _cats = c;
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    }
  }

  Future<void> _abrir([Categoria? c]) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: KColors.papel,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _CategoriaSheet(categoria: c, tipo: _tipo),
    );
    if (ok == true) {
      avisarCambio();
      _cargar();
    }
  }

  Future<void> _eliminar(Categoria c) async {
    if (!await confirmar(
      context,
      'Eliminar categoría',
      '¿Eliminar "${c.nombre}"? Los movimientos que la usan quedarán sin categoría.',
    )) {
      return;
    }
    try {
      await Api.instance.eliminarCategoria(c.id!);
      avisarCambio();
      _cargar();
      if (mounted) mostrarMensaje(context, 'Categoría eliminada');
    } on ApiException catch (e) {
      if (mounted) mostrarMensaje(context, e.mensaje, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lista = _cats?.where((c) => c.tipo == _tipo).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Categorías')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrir(),
        backgroundColor: KColors.tinta,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'gasto', label: Text('Gastos')),
                ButtonSegment(value: 'ingreso', label: Text('Ingresos')),
              ],
              selected: {_tipo},
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: KColors.duraznoSuave,
                backgroundColor: Colors.white,
              ),
              onSelectionChanged: (s) => setState(() => _tipo = s.first),
            ),
          ),
          Expanded(
            child: lista == null
                ? (_error != null ? VistaError(mensaje: _error!, onReintentar: _cargar) : const Cargando())
                : lista.isEmpty
                ? const Vacio(titulo: 'Sin categorías', subtitulo: 'Toca + para crear una')
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 100),
                    itemCount: lista.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final c = lista[i];
                      return Tarjeta(
                        onTap: () => _abrir(c),
                        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                        child: Row(
                          children: [
                            IconoCirculo(icon: icono(c.icono), color: KColors.hex(c.color)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(c.nombre, style: const TextStyle(fontWeight: FontWeight.w600)),
                            ),
                            IconButton(
                              onPressed: () => _eliminar(c),
                              icon: const Icon(Icons.delete_outline_rounded, color: KColors.gris),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _CategoriaSheet extends StatefulWidget {
  final Categoria? categoria;
  final String tipo;
  const _CategoriaSheet({this.categoria, required this.tipo});
  @override
  State<_CategoriaSheet> createState() => _CategoriaSheetState();
}

class _CategoriaSheetState extends State<_CategoriaSheet> {
  final _form = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.categoria?.nombre ?? '');
  late String _icono = widget.categoria?.icono ?? 'category';
  late String _color = widget.categoria?.color ?? kColoresCategoria.first;
  late final String _tipo = widget.categoria?.tipo ?? widget.tipo;
  bool _guardando = false;

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _guardando = true);
    final c = Categoria(
      id: widget.categoria?.id,
      nombre: _nombre.text.trim(),
      icono: _icono,
      color: _color,
      tipo: _tipo,
    );
    try {
      widget.categoria == null ? await Api.instance.crearCategoria(c) : await Api.instance.editarCategoria(c);
      if (!mounted) return;
      mostrarMensaje(context, widget.categoria == null ? 'Categoría creada' : 'Categoría actualizada');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) mostrarMensaje(context, e.mensaje, error: true);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
    child: Form(
      key: _form,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${widget.categoria == null ? 'Nueva' : 'Editar'} categoría de ${_tipo == 'gasto' ? 'gasto' : 'ingreso'}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const Etiqueta('Nombre'),
            TextFormField(
              controller: _nombre,
              maxLength: 50,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Ej: Mascotas'),
              validator: (v) => (v ?? '').trim().length < 2 ? 'Escribe un nombre' : null,
            ),
            const Etiqueta('Color'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in kColoresCategoria)
                  GestureDetector(
                    onTap: () => setState(() => _color = c),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: KColors.hex(c),
                        shape: BoxShape.circle,
                        border: Border.all(color: c == _color ? KColors.tinta : Colors.white, width: 3),
                      ),
                    ),
                  ),
              ],
            ),
            const Etiqueta('Icono'),
            SelectorIcono(valor: _icono, color: KColors.hex(_color), onChanged: (v) => setState(() => _icono = v)),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: _guardando
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                    )
                  : const Text('Guardar'),
            ),
          ],
        ),
      ),
    ),
  );
}
