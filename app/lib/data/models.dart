double _num(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

class Categoria {
  final int? id;
  final String nombre;
  final String icono;
  final String color;
  final String tipo; // gasto | ingreso

  Categoria({this.id, required this.nombre, this.icono = 'category', this.color = '#F2A65A', required this.tipo});

  factory Categoria.fromJson(Map<String, dynamic> j) => Categoria(
    id: j['id'],
    nombre: j['nombre'],
    icono: j['icono'] ?? 'category',
    color: j['color'] ?? '#F2A65A',
    tipo: j['tipo'],
  );

  Map<String, dynamic> toJson() => {'nombre': nombre, 'icono': icono, 'color': color, 'tipo': tipo};
}

class Meta {
  final int? id;
  final String nombre;
  final String icono;
  final double montoObjetivo;
  final DateTime? fechaLimite;
  final double ahorrado;
  final int porcentaje;

  Meta({
    this.id,
    required this.nombre,
    this.icono = 'savings',
    required this.montoObjetivo,
    this.fechaLimite,
    this.ahorrado = 0,
    this.porcentaje = 0,
  });

  double get falta => (montoObjetivo - ahorrado).clamp(0, double.infinity);
  bool get cumplida => ahorrado >= montoObjetivo;

  factory Meta.fromJson(Map<String, dynamic> j) => Meta(
    id: j['id'],
    nombre: j['nombre'],
    icono: j['icono'] ?? 'savings',
    montoObjetivo: _num(j['monto_objetivo']),
    fechaLimite: j['fecha_limite'] == null ? null : DateTime.parse(j['fecha_limite']),
    ahorrado: _num(j['ahorrado']),
    porcentaje: (j['porcentaje'] ?? 0) as int,
  );

  Map<String, dynamic> toJson() => {
    'nombre': nombre,
    'icono': icono,
    'monto_objetivo': montoObjetivo,
    'fecha_limite': fechaLimite == null
        ? null
        : '${fechaLimite!.year}-${fechaLimite!.month.toString().padLeft(2, '0')}-${fechaLimite!.day.toString().padLeft(2, '0')}',
  };
}

class Movimiento {
  final int? id;
  final String tipo; // ingreso | gasto | ahorro
  final double monto;
  final int? categoriaId;
  final String? categoria;
  final String? categoriaIcono;
  final String? categoriaColor;
  final int? metaId;
  final String? meta;
  final String? nota;
  final DateTime fecha;

  Movimiento({
    this.id,
    required this.tipo,
    required this.monto,
    this.categoriaId,
    this.categoria,
    this.categoriaIcono,
    this.categoriaColor,
    this.metaId,
    this.meta,
    this.nota,
    required this.fecha,
  });

  String get titulo => switch (tipo) {
    'ahorro' => 'Alcancía: ${meta ?? 'meta'}',
    _ => categoria ?? (tipo == 'ingreso' ? 'Ingreso' : 'Gasto'),
  };

  factory Movimiento.fromJson(Map<String, dynamic> j) => Movimiento(
    id: j['id'],
    tipo: j['tipo'],
    monto: _num(j['monto']),
    categoriaId: j['categoria_id'],
    categoria: j['categoria'],
    categoriaIcono: j['categoria_icono'],
    categoriaColor: j['categoria_color'],
    metaId: j['meta_id'],
    meta: j['meta'],
    nota: j['nota'],
    fecha: DateTime.parse(j['fecha']).toLocal(),
  );

  Map<String, dynamic> toJson() => {
    'tipo': tipo,
    'monto': monto,
    'categoria_id': categoriaId,
    'meta_id': metaId,
    'nota': nota,
    'fecha': fecha.toUtc().toIso8601String(),
  };
}

class Resumen {
  final double disponible, ingresosPeriodo, gastosPeriodo, ahorradoPeriodo, ahorrado;
  final List<({String nombre, String icono, String color, double total})> porCategoria;

  Resumen.fromJson(Map<String, dynamic> j)
    : disponible = _num(j['disponible']),
      ingresosPeriodo = _num(j['ingresos_periodo']),
      gastosPeriodo = _num(j['gastos_periodo']),
      ahorradoPeriodo = _num(j['ahorrado_periodo']),
      ahorrado = _num(j['ahorrado']),
      porCategoria = [
        for (final c in (j['gastos_por_categoria'] as List))
          (
            nombre: c['nombre'] as String,
            icono: c['icono'] as String,
            color: c['color'] as String,
            total: _num(c['total']),
          ),
      ];
}
