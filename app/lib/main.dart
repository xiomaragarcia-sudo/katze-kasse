import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const KatzeKasseApp());
}

class KatzeKasseApp extends StatelessWidget {
  const KatzeKasseApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Katze Kasse',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    locale: const Locale('es', 'PE'),
    supportedLocales: const [Locale('es', 'PE'), Locale('es'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: const SplashScreen(),
  );
}
