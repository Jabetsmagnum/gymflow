import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../acces/screens/scanner_screen.dart';
import '../../alertes/providers/alertes_provider.dart';
import '../../alertes/screens/alertes_screen.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../dashboard/screens/dashboard_screen.dart';
import '../../membres/screens/membres_screen.dart';
import 'plus_screen.dart';

/// Coquille de navigation du personnel : tableau de bord, membres, scanner, alertes.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AlertesProvider>().charger(silencieux: true);
    });
  }

  Future<void> _ouvrirScanner() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ScannerScreen()),
    );
    if (!mounted) return;
    context.read<DashboardProvider>().charger(silencieux: true);
    context.read<AlertesProvider>().charger(silencieux: true);
  }

  void _changerOnglet(int index) {
    if (index == 2) {
      _ouvrirScanner();
      return;
    }
    setState(() => _index = index);
    if (index == 0) {
      context.read<DashboardProvider>().charger(silencieux: true);
    }
    if (index == 3) {
      context.read<AlertesProvider>().charger(silencieux: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final alertes = context.watch<AlertesProvider>().total;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          DashboardScreen(onAllerAlertes: () => _changerOnglet(3)),
          const MembresScreen(),
          // Le scanner s'ouvre en plein écran : cet emplacement conserve
          // l'alignement entre les onglets de navigation et les pages.
          const SizedBox.shrink(),
          const AlertesScreen(),
          const PlusScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _changerOnglet,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard_rounded),
            label: 'Tableau de bord',
          ),
          const NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Membres',
          ),
          const NavigationDestination(
            icon: _IconeScanner(),
            label: 'Scanner',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: alertes,
              isLabelVisible: alertes > 0,
              backgroundColor: AppColors.danger,
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge.count(
              count: alertes,
              isLabelVisible: alertes > 0,
              backgroundColor: AppColors.danger,
              child: const Icon(Icons.notifications_rounded),
            ),
            label: 'Alertes',
          ),
          const NavigationDestination(
            icon: Icon(Icons.more_horiz_rounded),
            selectedIcon: Icon(Icons.more_horiz_rounded),
            label: 'Plus',
          ),
        ],
      ),
    );
  }
}

class _IconeScanner extends StatelessWidget {
  const _IconeScanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        gradient: AppColors.degradePrincipal,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaire.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(
        Icons.qr_code_scanner_rounded,
        color: AppColors.fond,
        size: 23,
      ),
    );
  }
}
