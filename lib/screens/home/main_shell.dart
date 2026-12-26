import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../services/app_state.dart';
import '../admin/admin_screen.dart';
import '../anuario/anuario_screen.dart';
import '../delegado/delegado_screen.dart';
import '../galeria/galeria_screen.dart';
import '../perfil/perfil_screen.dart';
import 'home_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  void _goToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final esDelegado = state.esDelegado;
    final esAdmin = state.esAdmin;
    final pendientesCount = state.solicitudesPendientes.length;

    final pages = <Widget>[
      HomeScreen(onOpenGaleria: () => _goToTab(2)),
      const AnuarioScreen(),
      const GaleriaScreen(),
      const PerfilScreen(),
      if (esDelegado) const DelegadoScreen(),
      if (esAdmin) const AdminScreen(),
    ];

    final safeIndex = _selectedIndex >= pages.length ? 0 : _selectedIndex;

    final destinations = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Mi Promo',
      ),
      const NavigationDestination(
        icon: Icon(Icons.menu_book_outlined),
        selectedIcon: Icon(Icons.menu_book_rounded),
        label: 'Anuario',
      ),
      const NavigationDestination(
        icon: Icon(Icons.photo_library_outlined),
        selectedIcon: Icon(Icons.photo_library_rounded),
        label: 'Galería',
      ),
      const NavigationDestination(
        icon: Icon(Icons.person_outline_rounded),
        selectedIcon: Icon(Icons.person_rounded),
        label: 'Perfil',
      ),
      if (esDelegado)
        NavigationDestination(
          icon: Badge(
            isLabelVisible: pendientesCount > 0,
            backgroundColor: AppColors.secondary,
            label: Text('$pendientesCount'),
            child: const Icon(Icons.verified_user_outlined),
          ),
          selectedIcon: Badge(
            isLabelVisible: pendientesCount > 0,
            backgroundColor: AppColors.secondary,
            label: Text('$pendientesCount'),
            child: const Icon(Icons.verified_user_rounded),
          ),
          label: 'Delegado',
        ),
      if (esAdmin)
        const NavigationDestination(
          icon: Icon(Icons.admin_panel_settings_outlined),
          selectedIcon: Icon(Icons.admin_panel_settings_rounded),
          label: 'Admin',
        ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: _goToTab,
        destinations: destinations,
      ),
    );
  }
}
