import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/etats.dart';
import '../providers/auth_provider.dart';

/// Inscription publique : crée uniquement un compte de rôle MEMBRE.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomComplet = TextEditingController();
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  final _confirmation = TextEditingController();
  bool _obscur = true;
  bool _accepte = false;
  String? _erreurLocale;

  @override
  void dispose() {
    _nomComplet.dispose();
    _email.dispose();
    _motDePasse.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _sInscrire() async {
    FocusScope.of(context).unfocus();
    setState(() => _erreurLocale = null);

    if (!_formKey.currentState!.validate()) return;
    if (!_accepte) {
      setState(() {
        _erreurLocale =
            'Vous devez accepter le règlement intérieur pour créer votre compte.';
      });
      return;
    }

    final auth = context.read<AuthProvider>();
    final succes = await auth.inscription(
      nomComplet: _nomComplet.text,
      email: _email.text,
      motDePasse: _motDePasse.text,
    );

    if (!mounted) return;
    if (succes) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      setState(() => _erreurLocale = auth.erreur);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Créer un compte')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.primaire.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.primaire.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.primaire,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Votre compte vous donne accès à votre carte de membre numérique. '
                          'Présentez-vous ensuite à l’accueil avec la même adresse email '
                          'pour associer votre fiche et votre abonnement.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.texte,
                                height: 1.5,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                if (_erreurLocale != null) ...[
                  BandeauErreur(message: _erreurLocale!),
                  const SizedBox(height: 18),
                ],
                _Etiquette('Nom complet'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nomComplet,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Prénom et nom',
                    prefixIcon: Icon(Icons.badge_outlined, size: 20),
                  ),
                  validator: (valeur) {
                    final texte = valeur?.trim() ?? '';
                    if (texte.length < 3) return 'Saisissez votre nom complet.';
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                _Etiquette('Adresse email'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'vous@exemple.cm',
                    prefixIcon: Icon(Icons.alternate_email_rounded, size: 20),
                  ),
                  validator: (valeur) {
                    final texte = valeur?.trim() ?? '';
                    if (texte.isEmpty) return 'Saisissez votre adresse email.';
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(texte)) {
                      return 'Cette adresse email est invalide.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                _Etiquette('Mot de passe'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _motDePasse,
                  obscureText: _obscur,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: '8 caractères minimum',
                    prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                    suffixIcon: IconButton(
                      tooltip: _obscur ? 'Afficher' : 'Masquer',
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
                    if (valeur == null || valeur.length < 8) {
                      return 'Le mot de passe doit contenir au moins 8 caractères.';
                    }
                    if (!RegExp(r'[A-Za-z]').hasMatch(valeur) ||
                        !RegExp(r'\d').hasMatch(valeur)) {
                      return 'Ajoutez au moins une lettre et un chiffre.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                _Etiquette('Confirmer le mot de passe'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _confirmation,
                  obscureText: _obscur,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _sInscrire(),
                  decoration: const InputDecoration(
                    hintText: 'Retapez votre mot de passe',
                    prefixIcon: Icon(Icons.lock_reset_rounded, size: 20),
                  ),
                  validator: (valeur) {
                    if (valeur != _motDePasse.text) {
                      return 'Les deux mots de passe ne correspondent pas.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                CheckboxListTile(
                  value: _accepte,
                  onChanged: (valeur) => setState(() => _accepte = valeur ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'J’accepte le règlement intérieur et la politique de confidentialité de la salle.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.texteSecondaire,
                          height: 1.4,
                        ),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: auth.enCours ? null : _sInscrire,
                  child: auth.enCours
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        )
                      : const Text('Créer mon compte'),
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('J’ai déjà un compte'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Etiquette extends StatelessWidget {
  const _Etiquette(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) {
    return Text(
      texte,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.texteSecondaire,
            fontWeight: FontWeight.w600,
          ),
    );
  }
}
