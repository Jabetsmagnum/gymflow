import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_carte.dart';
import '../../../core/widgets/etats.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/espace_provider.dart';
import 'membre_accueil_screen.dart';
import 'membre_carte_screen.dart';
import 'membre_historique_screen.dart';
import 'membre_profil_screen.dart';

/// Coquille de l'espace personnel du membre : accueil, carte, historique, profil.
class MembreShell extends StatefulWidget {
  const MembreShell({super.key});

  @override
  State<MembreShell> createState() => _MembreShellState();
}

class _MembreShellState extends State<MembreShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final espace = context.read<EspaceProvider>();
      if (espace.espace == null && !espace.chargement) {
        espace.charger();
      }
    });
  }

  Future<void> _rafraichir() async {
    await context.read<EspaceProvider>().charger(silencieux: true);
  }

  Future<void> _deconnexion() async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (contexte) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text(
          'Vous devrez vous reconnecter pour retrouver votre carte de membre numérique.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexte).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexte).pop(true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );

    if (confirme != true || !mounted) return;
    context.read<EspaceProvider>().reinitialiser();
    await context.read<AuthProvider>().deconnexion();
  }

  @override
  Widget build(BuildContext context) {
    final espace = context.watch<EspaceProvider>();

    if (espace.espace == null) {
      return _etatSansDonnees(context, espace);
    }

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          MembreAccueilScreen(
            onRafraichir: _rafraichir,
            onOuvrirCarte: () => _changerOnglet(1),
            onOuvrirHistorique: () => _changerOnglet(2),
          ),
          MembreCarteScreen(onRafraichir: _rafraichir),
          MembreHistoriqueScreen(onRafraichir: _rafraichir),
          MembreProfilScreen(onDeconnexion: _deconnexion),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _changerOnglet,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_2_outlined),
            selectedIcon: Icon(Icons.qr_code_2_rounded),
            label: 'Ma carte',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Historique',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  void _changerOnglet(int index) {
    setState(() => _index = index);
    if (index == 0) {
      context.read<EspaceProvider>().charger(silencieux: true);
    }
  }

  Widget _etatSansDonnees(BuildContext context, EspaceProvider espace) {
    // Au premier affichage, aucune erreur n'est encore connue : on montre le
    // chargement plutôt qu'un faux message d'échec pendant l'appel réseau.
    if (espace.chargement || espace.erreur == null) {
      return const Scaffold(
        body: SafeArea(
          child: Chargement(message: 'Chargement de votre espace membre…'),
        ),
      );
    }

    if (espace.ficheIntrouvable) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Mon espace'),
          actions: [
            IconButton(
              tooltip: 'Se déconnecter',
              onPressed: _deconnexion,
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.primaire.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: AppColors.primaire.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.badge_outlined,
                        size: 38,
                        color: AppColors.primaire,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Votre compte n’est pas encore rattaché',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Présentez-vous à l’accueil de la salle avec votre adresse email. '
                      'Un réceptionniste créera votre fiche membre et associera votre compte. '
                      'Votre carte QR et votre abonnement apparaîtront ensuite ici.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.texteSecondaire,
                            height: 1.5,
                          ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _rafraichir,
                        icon: const Icon(Icons.refresh_rounded, size: 19),
                        label: const Text('Vérifier à nouveau'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              AppCarte(
                couleur: AppColors.surfaceHaute,
                child: Row(
                  children: [
                    const Icon(
                      Icons.phone_outlined,
                      size: 19,
                      color: AppColors.primaire,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Besoin d’aide ? Adressez-vous directement au comptoir de l’accueil.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon espace'),
        actions: [
          IconButton(
            tooltip: 'Se déconnecter',
            onPressed: _deconnexion,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 40),
            BandeauErreur(
              message: espace.erreur ?? 'Impossible de charger votre espace membre.',
              onReessayer: _rafraichir,
            ),
          ],
        ),
      ),
    );
  }
}
