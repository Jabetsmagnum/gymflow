import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/utilisateur.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/boutons.dart';
import '../../../core/widgets/champs.dart';
import '../../../core/widgets/etats.dart';
import '../providers/utilisateurs_provider.dart';

/// Création ou modification d'un compte utilisateur (ADMIN).
class UtilisateurFormScreen extends StatefulWidget {
  const UtilisateurFormScreen({super.key, this.utilisateur});

  final Utilisateur? utilisateur;

  @override
  State<UtilisateurFormScreen> createState() => _UtilisateurFormScreenState();
}

class _UtilisateurFormScreenState extends State<UtilisateurFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomComplet;
  late final TextEditingController _email;
  final _motDePasse = TextEditingController();
  late RoleUtilisateur _role;
  late bool _actif;
  bool _obscur = true;
  bool _enregistrement = false;
  String? _erreur;

  bool get _modification => widget.utilisateur != null;

  /// Les nouveaux comptes sont réservés au personnel. Le rôle MEMBRE n'est
  /// proposé que pour modifier un ancien compte membre déjà existant.
  List<RoleUtilisateur> get _rolesDisponibles {
    final ancienMembre = widget.utilisateur?.role == RoleUtilisateur.membre;
    if (_modification && ancienMembre) {
      return RoleUtilisateur.values;
    }
    return const [RoleUtilisateur.admin, RoleUtilisateur.receptionniste];
  }

  @override
  void initState() {
    super.initState();
    _nomComplet = TextEditingController(text: widget.utilisateur?.nomComplet ?? '');
    _email = TextEditingController(text: widget.utilisateur?.email ?? '');
    _role = widget.utilisateur?.role ?? RoleUtilisateur.receptionniste;
    _actif = widget.utilisateur?.actif ?? true;
  }

  @override
  void dispose() {
    _nomComplet.dispose();
    _email.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _enregistrement = true;
      _erreur = null;
    });

    final donnees = <String, dynamic>{
      'nomComplet': _nomComplet.text.trim(),
      'email': _email.text.trim(),
      'role': _role.code,
      if (_modification) 'actif': _actif,
      if (!_modification) 'motDePasse': _motDePasse.text,
    };

    final provider = context.read<UtilisateursProvider>();
    final resultat = _modification
        ? await provider.modifier(widget.utilisateur!.id, donnees)
        : await provider.creer(donnees);

    if (!mounted) return;
    if (resultat != null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _erreur = provider.erreur ?? 'L’enregistrement du compte a échoué.';
      _enregistrement = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modification ? 'Modifier le compte' : 'Nouveau compte'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              if (_erreur != null) ...[
                BandeauErreur(message: _erreur!),
                const SizedBox(height: 18),
              ],
              ChampTexte(
                libelle: 'Nom complet',
                controleur: _nomComplet,
                indice: 'Prénom et nom',
                icone: Icons.badge_outlined,
                texteCapitalisation: TextCapitalization.words,
                validateur: (valeur) {
                  if ((valeur?.trim() ?? '').length < 3) {
                    return 'Saisissez le nom complet.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ChampTexte(
                libelle: 'Adresse email',
                controleur: _email,
                indice: 'utilisateur@salle.cm',
                icone: Icons.alternate_email_rounded,
                typeClavier: TextInputType.emailAddress,
                validateur: (valeur) {
                  final texte = valeur?.trim() ?? '';
                  if (texte.isEmpty) return 'Saisissez une adresse email.';
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(texte)) {
                    return 'Cette adresse email est invalide.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Rôle du compte',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.texteSecondaire,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<RoleUtilisateur>(
                initialValue: _role,
                items: _rolesDisponibles
                    .map(
                      (role) => DropdownMenuItem(
                        value: role,
                        child: Text(role.libelle),
                      ),
                    )
                    .toList(),
                onChanged: (valeur) {
                  if (valeur != null) setState(() => _role = valeur);
                },
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.shield_outlined, size: 20),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Les comptes créés servent uniquement à l’administration et à la réception.',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(height: 1.4),
              ),
              if (!_modification) ...[
                const SizedBox(height: 16),
                ChampTexte(
                  libelle: 'Mot de passe initial',
                  controleur: _motDePasse,
                  indice: '8 caractères minimum',
                  icone: Icons.lock_outline_rounded,
                  obscur: _obscur,
                  suffixe: IconButton(
                    tooltip: _obscur ? 'Afficher' : 'Masquer',
                    onPressed: () => setState(() => _obscur = !_obscur),
                    icon: Icon(
                      _obscur
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                  ),
                  validateur: (valeur) {
                    final texte = valeur ?? '';
                    if (texte.length < 8) {
                      return 'Le mot de passe doit contenir au moins 8 caractères.';
                    }
                    if (!RegExp(r'[A-Za-z]').hasMatch(texte) ||
                        !RegExp(r'\d').hasMatch(texte)) {
                      return 'Ajoutez au moins une lettre et un chiffre.';
                    }
                    return null;
                  },
                ),
              ],
              if (_modification) ...[
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.bordure),
                  ),
                  child: SwitchListTile(
                    value: _actif,
                    onChanged: (valeur) => setState(() => _actif = valeur),
                    title: Text(
                      'Compte actif',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      'Un compte inactif ne peut plus se connecter.',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    secondary: Icon(
                      _actif
                          ? Icons.check_circle_outline_rounded
                          : Icons.block_rounded,
                      color: _actif ? AppColors.succes : AppColors.danger,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 28),
              BoutonChargement(
                libelle: _modification ? 'Enregistrer le compte' : 'Créer le compte',
                icone: Icons.save_outlined,
                chargement: _enregistrement,
                onPressed: _enregistrer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
