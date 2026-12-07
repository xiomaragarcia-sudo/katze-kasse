import 'package:intl/intl.dart';

final _dec = NumberFormat('#,##0.00', 'en_US');
final _ent = NumberFormat('#,##0', 'en_US');

String soles(num v) => 'S/ ${_dec.format(v)}';
String solesCorto(num v) => v == v.roundToDouble() ? 'S/ ${_ent.format(v)}' : soles(v);

String hora(DateTime d) => DateFormat('HH:mm').format(d);
String fechaLarga(DateTime d) => DateFormat("EEEE d 'de' MMMM", 'es').format(d);
String fechaCorta(DateTime d) => DateFormat('d MMM yyyy', 'es').format(d);
String mesAnio(DateTime d) => DateFormat('MMMM yyyy', 'es').format(d);

DateTime soloDia(DateTime d) => DateTime(d.year, d.month, d.day);
bool mismoDia(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

String capitalizar(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
String diaSemana(DateTime d) => DateFormat('EEEE', 'es').format(d);
