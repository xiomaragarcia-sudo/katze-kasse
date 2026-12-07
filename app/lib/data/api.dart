import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

/// URL de la API. Por defecto apunta a la PC desde el emulador de Android (10.0.2.2).
/// Para usar la API en la nube: flutter run --dart-define=API_URL=https://xxxx.onrender.com
const String kApiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:3000');

class ApiException implements Exception {
  final String mensaje;
  ApiException(this.mensaje);
  @override
  String toString() => mensaje;
}

/// Cliente HTTP de la API REST de Katze Kasse.
class Api {
  Api._();
  static final instance = Api._();
  final _c = http.Client();
  static const _timeout = Duration(seconds: 60); // Render free tarda en "despertar"

  Uri _u(String path, [Map<String, String>? q]) => Uri.parse('$kApiUrl/api$path').replace(queryParameters: q);

  Future<dynamic> _send(Future<http.Response> Function() req) async {
    http.Response r;
    try {
      r = await req().timeout(_timeout);
    } catch (_) {
      throw ApiException('No se pudo conectar con el servidor. Revisa tu conexión.');
    }
    if (r.statusCode == 204) return null;
    final body = r.body.isEmpty ? null : jsonDecode(utf8.decode(r.bodyBytes));
    if (r.statusCode >= 400) {
      throw ApiException(body is Map && body['error'] != null ? body['error'] : 'Error ${r.statusCode}');
    }
    return body;
  }

  Future<dynamic> _get(String p, [Map<String, String>? q]) => _send(() => _c.get(_u(p, q)));
  Future<dynamic> _post(String p, Map b) =>
      _send(() => _c.post(_u(p), headers: {'Content-Type': 'application/json'}, body: jsonEncode(b)));
  Future<dynamic> _put(String p, Map b) =>
      _send(() => _c.put(_u(p), headers: {'Content-Type': 'application/json'}, body: jsonEncode(b)));
  Future<dynamic> _delete(String p) => _send(() => _c.delete(_u(p)));

  // ---- Movimientos ----
  Future<List<Movimiento>> movimientos({DateTime? desde, DateTime? hasta, String? tipo, int? metaId}) async {
    final q = <String, String>{
      if (desde != null) 'desde': desde.toUtc().toIso8601String(),
      if (hasta != null) 'hasta': hasta.toUtc().toIso8601String(),
      'tipo': ?tipo,
      if (metaId != null) 'meta_id': '$metaId',
    };
    final list = await _get('/movimientos', q) as List;
    return list.map((e) => Movimiento.fromJson(e)).toList();
  }

  Future<Movimiento> crearMovimiento(Movimiento m) async =>
      Movimiento.fromJson(await _post('/movimientos', m.toJson()));
  Future<Movimiento> editarMovimiento(Movimiento m) async =>
      Movimiento.fromJson(await _put('/movimientos/${m.id}', m.toJson()));
  Future<void> eliminarMovimiento(int id) => _delete('/movimientos/$id');

  // ---- Metas ----
  Future<List<Meta>> metas() async => ((await _get('/metas')) as List).map((e) => Meta.fromJson(e)).toList();
  Future<Meta> crearMeta(Meta m) async => Meta.fromJson(await _post('/metas', m.toJson()));
  Future<Meta> editarMeta(Meta m) async => Meta.fromJson(await _put('/metas/${m.id}', m.toJson()));
  Future<void> eliminarMeta(int id) => _delete('/metas/$id');

  // ---- Categorías ----
  Future<List<Categoria>> categorias({String? tipo}) async =>
      ((await _get('/categorias', tipo == null ? null : {'tipo': tipo})) as List)
          .map((e) => Categoria.fromJson(e))
          .toList();
  Future<Categoria> crearCategoria(Categoria c) async => Categoria.fromJson(await _post('/categorias', c.toJson()));
  Future<Categoria> editarCategoria(Categoria c) async =>
      Categoria.fromJson(await _put('/categorias/${c.id}', c.toJson()));
  Future<void> eliminarCategoria(int id) => _delete('/categorias/$id');

  // ---- Resumen ----
  Future<Resumen> resumen({required DateTime desde, required DateTime hasta}) async => Resumen.fromJson(
    await _get('/resumen', {'desde': desde.toUtc().toIso8601String(), 'hasta': hasta.toUtc().toIso8601String()}),
  );
}
