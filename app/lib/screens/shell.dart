import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'alcancia_screen.dart';
import 'hoy_screen.dart';
import 'metas_screen.dart';
import 'resumen_screen.dart';

final tabActual = ValueNotifier<int>(0);

class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: tabActual,
    builder: (context, tab, _) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: IndexedStack(index: tab, children: const [HoyScreen(), AlcanciaScreen(), MetasScreen(), ResumenScreen()]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) {
            FocusManager.instance.primaryFocus?.unfocus();
            tabActual.value = i;
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Hoy',
            ),
            NavigationDestination(
              icon: Icon(Icons.savings_outlined),
              selectedIcon: Icon(Icons.savings_rounded),
              label: 'Alcancía',
            ),
            NavigationDestination(
              icon: Icon(Icons.flag_outlined),
              selectedIcon: Icon(Icons.flag_rounded),
              label: 'Metas',
            ),
            NavigationDestination(
              icon: Icon(Icons.pie_chart_outline_rounded),
              selectedIcon: Icon(Icons.pie_chart_rounded),
              label: 'Resumen',
            ),
          ],
        ),
      ),
    ),
  );
}
