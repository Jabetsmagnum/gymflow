import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/boutons.dart';
import '../../../core/widgets/champs.dart';
import '../../../core/widgets/etats.dart';
import '../providers/auth_provider.dart';

/// Premier lancement : création du compte administrateur de la salle.
class InitialisationScreen extends StatefulWidget {
  const InitialisationScreen({super.key});

  @override
  State<InitialisationScreen> createState() => _InitialisationScreenState();
}

class _InitialisationScreenState extends State<InitialisationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomComplet = TextEditingController();
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  final _confirmation = TextEditingController();
  bool _obscur = true;

  @override
  void dispose() {
    _nomComplet.dispose();
    _email.dispose();
    _motDePasse.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _creerAdministrateur() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    await auth.creerAdministrateur(
      nomComplet: _nomComplet.text,
      email: _email.text,
      motDePasse: _motDePasse.text,
    );
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.fondEcran),
        child: Stack(
          children: [
            Positioned(
              top: -110,
              right: -90,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaire.withValues(alpha: 0.24),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  gradient: AppColors.degradePrincipal,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.fitness_center_rounded,
                                  color: AppColors.fond,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'GOGYM',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          letterSpacing: 2.4,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  Text(
                                    'Configuration initiale',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: AppColors.texteSecondaire,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 40),
                          Text(
                            'Bienvenue dans\nvotre espace.',
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(height: 1.08),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Créez le compte administrateur qui pilotera la salle. '
                            'Il deviendra le compte principal de votre établissement.',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.texteSecondaire,
                                  height: 1.5,
                                ),
                          ),
                          const SizedBox(height: 30),
                          if (auth.erreur != null) ...[
                            BandeauErreur(message: auth.erreur!),
                            const SizedBox(height: 18),
                          ],
                          ChampTexte(
                            libelle: 'Nom complet',
                            controleur: _nomComplet,
                            indice: 'Ex. Jean Mbarga',
                            icone: Icons.badge_outlined,
                            texteCapitalisation: TextCapitalization.words,
                            validateur: (valeur) {
                              final texte = valeur?.trim() ?? '';
                              if (texte.length < 2) {
                                return 'Saisissez votre nom complet.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          ChampTexte(
                            libelle: 'Adresse email',
                            controleur: _email,
                            indice: 'vous@salle.cm',
                            icone: Icons.alternate_email_rounded,
                            typeClavier: TextInputType.emailAddress,
                            validateur: (valeur) {
                              final texte = valeur?.trim() ?? '';
                              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(texte)) {
                                return 'Cette adresse email est invalide.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          ChampTexte(
                            libelle: 'Mot de passe',
                            controleur: _motDePasse,
                            indice: '8 caractères minimum',
                            icone: Icons.lock_outline_rounded,
                            obscur: _obscur,
                            suffixe: IconButton(
                              tooltip: _obscur
                                  ? 'Afficher le mot de passe'
                                  : 'Masquer le mot de passe',
                              onPressed: () =>
                                  setState(() => _obscur = !_obscur),
                              icon: Icon(
                                _obscur
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 20,
                              ),
                            ),
                            validateur: (valeur) {
                              if ((valeur ?? '').length < 8) {
                                return 'Le mot de passe doit contenir au moins 8 caractères.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          ChampTexte(
                            libelle: 'Confirmer le mot de passe',
                            controleur: _confirmation,
                            indice: 'Répétez le mot de passe',
                            icone: Icons.lock_reset_rounded,
                            obscur: _obscur,
                            validateur: (valeur) {
                              if (valeur != _motDePasse.text) {
                                return 'Les deux mots de passe ne correspondent pas.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 26),
                          BoutonChargement(
                            libelle: 'Créer mon compte administrateur',
                            icone: Icons.admin_panel_settings_outlined,
                            chargement: auth.enCours,
                            onPressed: _creerAdministrateur,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Cette configuration n’est possible qu’une seule fois. '
                            'Vous pourrez ensuite ajouter des comptes pour votre équipe.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
