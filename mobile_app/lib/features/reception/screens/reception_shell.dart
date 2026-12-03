import 'package:flutter/material.dart';

import '../../membres/screens/membres_screen.dart';
import '../../shell/screens/plus_screen.dart';
import 'reception_accueil_screen.dart';

/// Coquille de la réception : accueil, inscription des clients et compte.
///
/// La réception peut créer un membre et enregistrer son abonnement, mais
/// n'accède ni aux formules, ni aux alertes, ni aux statistiques.
class ReceptionShell extends StatefulWidget {
  const ReceptionShell({super.key});

  @override
  State<ReceptionShell> createState() => _ReceptionShellState();
}

class _ReceptionShellState extends State<ReceptionShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          ReceptionAccueilScreen(),
          MembresScreen(),
          PlusScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Membres',
          ),
          NavigationDestination(
            icon: Icon(Icons.more_horiz_rounded),
            selectedIcon: Icon(Icons.more_horiz_rounded),
            label: 'Plus',
          ),
        ],
      ),
    );
  }
}
