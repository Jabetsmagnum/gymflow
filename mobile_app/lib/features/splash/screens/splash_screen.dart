import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Écran d'attente pendant la restauration de session et le réveil du serveur.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _minuteur;
  String _message = 'Préparation de votre espace…';

  @override
  void initState() {
    super.initState();
    _minuteur = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      setState(() {
        _message =
            'Réveil du serveur en cours. La première connexion peut prendre jusqu’à 60 secondes.';
      });
    });
  }

  @override
  void dispose() {
    _minuteur?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.fondEcran),
        child: Stack(
          children: [
            Positioned(
              top: -120,
              right: -80,
              child: _Halo(couleur: AppColors.primaire, taille: 300),
            ),
            Positioned(
              bottom: -140,
              left: -100,
              child: _Halo(couleur: AppColors.primaireSombre, taille: 320),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        gradient: AppColors.degradePrincipal,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaire.withValues(alpha: 0.35),
                            blurRadius: 32,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.fitness_center_rounded,
                        size: 48,
                        color: AppColors.fond,
                      ),
                    ),
                    const SizedBox(height: 26),
                    Text(
                      'GYMFLOW',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            letterSpacing: 4,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Votre salle, sous contrôle.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.texteSecondaire,
                            letterSpacing: 0.4,
                          ),
                    ),
                    const SizedBox(height: 48),
                    const SizedBox(
                      width: 180,
                      child: LinearProgressIndicator(minHeight: 4),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.texteDesactive,
                            height: 1.5,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.couleur, required this.taille});

  final Color couleur;
  final double taille;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: taille,
      height: taille,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [couleur.withValues(alpha: 0.22), Colors.transparent],
        ),
      ),
    );
  }
}
