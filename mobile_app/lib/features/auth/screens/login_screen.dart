import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/etats.dart';
import '../providers/auth_provider.dart';
import 'register_screen.dart';

/// Écran de connexion commun aux trois rôles.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  bool _obscur = true;
  bool _afficherErreur = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.erreur != null) {
        _afficherErreur = true;
      }
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _seConnecter() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    await auth.connexion(
      email: _email.text,
      motDePasse: _motDePasse.text,
    );
    if (!mounted) return;
    if (auth.erreur != null) {
      setState(() => _afficherErreur = true);
    }
  }

  void _remplir(String email) {
    setState(() {
      _email.text = email;
      _motDePasse.text = 'Passer@123';
    });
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
                                    'GYMFLOW',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          letterSpacing: 2.4,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  Text(
                                    'Gestion & abonnements',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: AppColors.texteSecondaire),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 40),
                          Text(
                            'Bon retour\nà la salle.',
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(height: 1.08),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Connectez-vous pour gérer les membres, les abonnements et les accès.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.texteSecondaire,
                                  height: 1.5,
                                ),
                          ),
                          const SizedBox(height: 30),
                          if (auth.erreur != null && _afficherErreur) ...[
                            BandeauErreur(
                              message: auth.erreur!,
                              onReessayer: () {
                                context.read<AuthProvider>().effacerErreur();
                                setState(() => _afficherErreur = false);
                              },
                            ),
                            const SizedBox(height: 18),
                          ],
                          Text(
                            'Adresse email',
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: AppColors.texteSecondaire,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            autocorrect: false,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              hintText: 'vous@salle.cm',
                              prefixIcon: Icon(Icons.alternate_email_rounded, size: 20),
                            ),
                            validator: (valeur) {
                              final texte = valeur?.trim() ?? '';
                              if (texte.isEmpty) return 'Saisissez votre adresse email.';
                              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(texte)) {
                                return 'Cette adresse email est invalide.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Mot de passe',
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: AppColors.texteSecondaire,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _motDePasse,
                            obscureText: _obscur,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _seConnecter(),
                            decoration: InputDecoration(
                              hintText: '••••••••',
                              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                              suffixIcon: IconButton(
                                tooltip: _obscur
                                    ? 'Afficher le mot de passe'
                                    : 'Masquer le mot de passe',
                                onPressed: () => setState(() => _obscur = !_obscur),
                                icon: Icon(
                                  _obscur
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                              ),
                            ),
                            validator: (valeur) {
                              if (valeur == null || valeur.isEmpty) {
                                return 'Saisissez votre mot de passe.';
                              }
                              if (valeur.length < 6) {
                                return 'Le mot de passe doit contenir au moins 6 caractères.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 26),
                          FilledButton(
                            onPressed: auth.enCours ? null : _seConnecter,
                            child: auth.enCours
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(strokeWidth: 2.4),
                                  )
                                : const Text('Se connecter'),
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton(
                            onPressed: auth.enCours
                                ? null
                                : () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const RegisterScreen(),
                                      ),
                                    ),
                            child: const Text('Créer un compte membre'),
                          ),
                          const SizedBox(height: 30),
                          Row(
                            children: [
                              const Expanded(child: Divider()),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  'COMPTES DE DÉMONSTRATION',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ),
                              const Expanded(child: Divider()),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _CompteDemo(
                                libelle: 'Admin',
                                email: 'admin@gymflow.cm',
                                onTap: () => _remplir('admin@gymflow.cm'),
                              ),
                              _CompteDemo(
                                libelle: 'Réception',
                                email: 'reception@gymflow.cm',
                                onTap: () => _remplir('reception@gymflow.cm'),
                              ),
                              _CompteDemo(
                                libelle: 'Membre',
                                email: 'membre@gymflow.cm',
                                onTap: () => _remplir('membre@gymflow.cm'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Mot de passe commun : Passer@123',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: AppColors.texteDesactive,
                                ),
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

class _CompteDemo extends StatelessWidget {
  const _CompteDemo({
    required this.libelle,
    required this.email,
    required this.onTap,
  });

  final String libelle;
  final String email;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Icons.person_outline_rounded, size: 16),
      label: Text(libelle),
      onPressed: onTap,
      tooltip: 'Utiliser $email',
    );
  }
}
