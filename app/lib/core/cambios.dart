import 'package:material_ui/material_ui.dart';

/// Se incrementa cada vez que se crea, edita o elimina algo,
/// para que las demás pantallas recarguen sus datos.
final cambios = ValueNotifier<int>(0);
void avisarCambio() => cambios.value++;
