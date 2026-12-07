import 'package:material_ui/material_ui.dart';

/// Paleta de Katze Kasse: crema, durazno y lila, estilo kawaii.
abstract class KColors {
  static const crema = Color(0xFFFFF8EF);
  static const papel = Color(0xFFFFFDF9);
  static const durazno = Color(0xFFF2A65A);
  static const duraznoSuave = Color(0xFFFDE7D2);
  static const lila = Color(0xFF9B87C9);
  static const lilaSuave = Color(0xFFEEE8F8);
  static const tinta = Color(0xFF3D3047);
  static const gris = Color(0xFF948A9C);
  static const borde = Color(0xFFF0E6DA);
  static const ingreso = Color(0xFF3FA37A);
  static const ingresoSuave = Color(0xFFE2F4EC);
  static const gasto = Color(0xFFE06C75);
  static const gastoSuave = Color(0xFFFBE6E8);
  static const ahorro = Color(0xFF9B87C9);

  static Color porTipo(String tipo) => switch (tipo) {
    'ingreso' => ingreso,
    'gasto' => gasto,
    _ => ahorro,
  };

  static Color suavePorTipo(String tipo) => switch (tipo) {
    'ingreso' => ingresoSuave,
    'gasto' => gastoSuave,
    _ => lilaSuave,
  };

  static Color hex(String? h, [Color fallback = durazno]) {
    if (h == null || !h.startsWith('#')) return fallback;
    final v = int.tryParse(h.substring(1), radix: 16);
    if (v == null) return fallback;
    return Color(h.length == 7 ? 0xFF000000 | v : v);
  }
}

/// Iconos disponibles para categorías y metas (se guardan por nombre en la BD).
const kIconos = <String, IconData>{
  'restaurant': Icons.restaurant_rounded,
  'directions_bus': Icons.directions_bus_rounded,
  'icecream': Icons.icecream_rounded,
  'school': Icons.school_rounded,
  'sports_esports': Icons.sports_esports_rounded,
  'shopping_bag': Icons.shopping_bag_rounded,
  'favorite': Icons.favorite_rounded,
  'work': Icons.work_rounded,
  'redeem': Icons.redeem_rounded,
  'paid': Icons.paid_rounded,
  'pets': Icons.pets_rounded,
  'home': Icons.home_rounded,
  'local_cafe': Icons.local_cafe_rounded,
  'phone_iphone': Icons.phone_iphone_rounded,
  'laptop': Icons.laptop_mac_rounded,
  'flight': Icons.flight_rounded,
  'shield': Icons.shield_rounded,
  'savings': Icons.savings_rounded,
  'celebration': Icons.celebration_rounded,
  'checkroom': Icons.checkroom_rounded,
  'category': Icons.category_rounded,
};

IconData icono(String? nombre) => kIconos[nombre] ?? Icons.category_rounded;

const kColoresCategoria = [
  '#F2A65A',
  '#7FB3D5',
  '#F5B7B1',
  '#A9CCE3',
  '#C39BD3',
  '#F9E79F',
  '#E6B0AA',
  '#82E0AA',
  '#A3E4D7',
  '#F0B27A',
];

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    colorScheme: ColorScheme.fromSeed(
      seedColor: KColors.durazno,
      primary: KColors.tinta,
      secondary: KColors.durazno,
      surface: KColors.papel,
    ),
    scaffoldBackgroundColor: KColors.crema,
  );
  final t = base.textTheme.apply(bodyColor: KColors.tinta, displayColor: KColors.tinta);
  return base.copyWith(
    textTheme: t,
    appBarTheme: const AppBarTheme(
      backgroundColor: KColors.crema,
      surfaceTintColor: Colors.transparent,
      foregroundColor: KColors.tinta,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.w700, color: KColors.tinta),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: KColors.borde),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: KColors.borde),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: KColors.durazno, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: KColors.tinta,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: KColors.duraznoSuave,
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w500),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: KColors.tinta,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
