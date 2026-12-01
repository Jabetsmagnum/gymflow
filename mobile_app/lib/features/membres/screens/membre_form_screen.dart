import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/avatar_membre.dart';
import '../../../core/widgets/boutons.dart';
import '../../../core/widgets/champs.dart';
import '../../../core/widgets/etats.dart';
import '../models/membre.dart';
import '../providers/membres_provider.dart';

/// Formulaire de création ou de modification d'une fiche membre.
class MembreFormScreen extends StatefulWidget {
  const MembreFormScreen({super.key, this.membre});

  final Membre? membre;

  @override
  State<MembreFormScreen> createState() => _MembreFormScreenState();
}

class _MembreFormScreenState extends State<MembreFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _prenom;
  late final TextEditingController _nom;
  late final TextEditingController _telephone;
  late final TextEditingController _email;
  late final TextEditingController _photoUrl;
  DateTime? _dateInscription;
  bool _enregistrement = false;
  String? _erreur;

  bool get _modification => widget.membre != null;

  @override
  void initState() {
    super.initState();
    final membre = widget.membre;
    _prenom = TextEditingController(text: membre?.prenom ?? '');
    _nom = TextEditingController(text: membre?.nom ?? '');
    _telephone = TextEditingController(text: membre?.telephone ?? '');
    _email = TextEditingController(text: membre?.email ?? '');
    _photoUrl = TextEditingController(text: membre?.photoUrl ?? '');
    _dateInscription = membre?.dateInscription ?? DateTime.now();
  }

  @override
  void dispose() {
    _prenom.dispose();
    _nom.dispose();
    _telephone.dispose();
    _email.dispose();
    _photoUrl.dispose();
    super.dispose();
  }

  Future<void> _choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateInscription ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      helpText: 'Date d’inscription',
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (date != null) setState(() => _dateInscription = date);
  }

  Future<void> _enregistrer() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _enregistrement = true;
      _erreur = null;
    });

    final provider = context.read<MembresProvider>();
    final donnees = <String, dynamic>{
      'prenom': _prenom.text.trim(),
      'nom': _nom.text.trim(),
      'telephone': _telephone.text.trim(),
      'email': _email.text.trim().isEmpty ? null : _email.text.trim(),
      'photoUrl': _photoUrl.text.trim().isEmpty ? null : _photoUrl.text.trim(),
      if (!_modification && _dateInscription != null)
        'dateInscription':
            _dateInscription!.toIso8601String().substring(0, 10),
    };

    if (_modification) {
      final succes = await provider.modifier(widget.membre!.id, donnees);
      if (!mounted) return;
      if (succes) {
        Navigator.of(context).pop(true);
        return;
      }
      setState(() {
        _erreur = provider.erreurDetail ?? 'La modification a échoué.';
        _enregistrement = false;
      });
    } else {
      final membre = await provider.creer(donnees);
      if (!mounted) return;
      if (membre != null) {
        Navigator.of(context).pop(true);
        return;
      }
      setState(() {
        _erreur = provider.erreur ?? 'La création du membre a échoué.';
        _enregistrement = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final apercu = '${_prenom.text.trim()} ${_nom.text.trim()}'.trim();

    return Scaffold(
      appBar: AppBar(
        title: Text(_modification ? 'Modifier le membre' : 'Nouveau membre'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              Center(
                child: Column(
                  children: [
                    AvatarMembre(
                      nomComplet: apercu.isEmpty ? 'Nouveau Membre' : apercu,
                      photoUrl: _photoUrl.text.trim().isEmpty
                          ? null
                          : _photoUrl.text.trim(),
                      taille: 88,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _modification
                          ? 'Matricule ${widget.membre!.matricule}'
                          : 'Le matricule et le QR code seront générés automatiquement.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              if (_erreur != null) ...[
                BandeauErreur(message: _erreur!),
                const SizedBox(height: 18),
              ],
              Text(
                'IDENTITÉ',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.primaire,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 14),
              ChampTexte(
                libelle: 'Prénom',
                controleur: _prenom,
                indice: 'Ex. Amina',
                icone: Icons.person_outline_rounded,
                texteCapitalisation: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                validateur: (valeur) {
                  final texte = valeur?.trim() ?? '';
                  if (texte.length < 2) return 'Saisissez un prénom valide.';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ChampTexte(
                libelle: 'Nom de famille',
                controleur: _nom,
                indice: 'Ex. Nkoumou',
                icone: Icons.badge_outlined,
                texteCapitalisation: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                validateur: (valeur) {
                  final texte = valeur?.trim() ?? '';
                  if (texte.length < 2) return 'Saisissez un nom valide.';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ChampTexte(
                libelle: 'Téléphone',
                controleur: _telephone,
                indice: '6XX XX XX XX',
                icone: Icons.phone_outlined,
                typeClavier: TextInputType.phone,
                formatteurs: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
                ],
                validateur: (valeur) {
                  final chiffres =
                      (valeur ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                  if (chiffres.length < 8) {
                    return 'Saisissez un numéro de téléphone valide.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ChampTexte(
                libelle: 'Adresse email (facultatif)',
                controleur: _email,
                indice: 'membre@exemple.cm',
                icone: Icons.alternate_email_rounded,
                typeClavier: TextInputType.emailAddress,
                validateur: (valeur) {
                  final texte = valeur?.trim() ?? '';
                  if (texte.isEmpty) return null;
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(texte)) {
                    return 'Cette adresse email est invalide.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ChampTexte(
                libelle: 'Photo (URL, facultatif)',
                controleur: _photoUrl,
                indice: 'https://…',
                icone: Icons.image_outlined,
                typeClavier: TextInputType.url,
                onChanged: (_) => setState(() {}),
                validateur: (valeur) {
                  final texte = valeur?.trim() ?? '';
                  if (texte.isEmpty) return null;
                  final uri = Uri.tryParse(texte);
                  final estValide = uri != null &&
                      (uri.scheme == 'http' || uri.scheme == 'https') &&
                      uri.host.isNotEmpty;
                  if (!estValide) {
                    return 'Saisissez une URL valide (http:// ou https://).';
                  }
                  return null;
                },
              ),
              if (!_modification) ...[
                const SizedBox(height: 16),
                InkWell(
                  onTap: _choisirDate,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHaute,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.bordure),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.event_outlined,
                          size: 20,
                          color: AppColors.texteSecondaire,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Date d’inscription',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formatDateObjet(_dateInscription),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.edit_calendar_outlined,
                          size: 19,
                          color: AppColors.primaire,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 30),
              BoutonChargement(
                libelle: _modification ? 'Enregistrer les modifications' : 'Créer le membre',
                icone: _modification ? Icons.save_outlined : Icons.person_add_alt_1_rounded,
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
