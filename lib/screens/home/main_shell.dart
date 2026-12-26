import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../admin/admin_screen.dart';
import '../anuario/anuario_screen.dart';
import '../colegio/colegio_screen.dart';
import '../delegado/delegado_screen.dart';
import '../galeria/galeria_screen.dart';
import '../muros/muros_screen.dart';
import '../perfil/perfil_screen.dart';
import 'home_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  String? _promoWallId;

  void _goToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  void _openColegio(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ColegioScreen(
          onSelectPromocion: (Promocion promo) {
            Navigator.of(context).pop();
            setState(() {
              _promoWallId = promo.id;
              _selectedIndex = 1; // Muros -> Promociones
            });
          },
        ),
      ),
    );
  }

  void _openDelegado(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const DelegadoScreen()),
    );
  }

  void _openAdmin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AdminScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(
        onOpenGaleria: () => _goToTab(3),
        onOpenColegio: () => _openColegio(context),
        onOpenDelegado: () => _openDelegado(context),
        onOpenAdmin: () => _openAdmin(context),
      ),
      MurosScreen(initialPromocionId: _promoWallId),
      const AnuarioScreen(),
      const GaleriaScreen(),
      const PerfilScreen(),
    ];

    final safeIndex = _selectedIndex >= pages.length ? 0 : _selectedIndex;

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: _goToTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Mi Promo',
          ),
          NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum_rounded),
            label: 'Muros',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Anuario',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon: Icon(Icons.photo_library_rounded),
            label: 'Galería',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
