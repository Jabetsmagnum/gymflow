import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/boutons.dart';
import '../../../core/widgets/champs.dart';
import '../../../core/widgets/etats.dart';
import '../models/plan_abonnement.dart';
import '../providers/plans_provider.dart';

/// Création ou modification d'une formule d'abonnement (ADMIN).
class PlanFormScreen extends StatefulWidget {
  const PlanFormScreen({super.key, this.plan});

  final PlanAbonnement? plan;

  @override
  State<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends State<PlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _description;
  late final TextEditingController _duree;
  late final TextEditingController _prix;
  bool _accesIllimite = true;
  bool _enregistrement = false;
  String? _erreur;

  bool get _modification => widget.plan != null;

  @override
  void initState() {
    super.initState();
    _nom = TextEditingController(text: widget.plan?.nom ?? '');
    _description = TextEditingController(text: widget.plan?.description ?? '');
    _duree = TextEditingController(
      text: widget.plan == null ? '30' : '${widget.plan!.dureeJours}',
    );
    _prix = TextEditingController(
      text: widget.plan == null ? '' : montantPourSaisie(widget.plan!.prix),
    );
    _accesIllimite = widget.plan?.accesIllimite ?? true;
  }

  @override
  void dispose() {
    _nom.dispose();
    _description.dispose();
    _duree.dispose();
    _prix.dispose();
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
      'nom': _nom.text.trim(),
      'description': _description.text.trim().isEmpty
          ? null
          : _description.text.trim(),
      'dureeJours': int.parse(_duree.text),
      'prix': lireMontantSaisie(_prix.text),
      'accesIllimite': _accesIllimite,
    };

    final provider = context.read<PlansProvider>();
    final resultat = _modification
        ? await provider.modifier(widget.plan!.id, donnees)
        : await provider.creer(donnees);

    if (!mounted) return;
    if (resultat != null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _erreur = provider.erreur ?? 'L’enregistrement de la formule a échoué.';
      _enregistrement = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modification ? 'Modifier la formule' : 'Nouvelle formule'),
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
                libelle: 'Nom de la formule',
                controleur: _nom,
                indice: 'Ex. Mensuel Standard',
                icone: Icons.card_membership_outlined,
                texteCapitalisation: TextCapitalization.sentences,
                validateur: (valeur) {
                  final texte = valeur?.trim() ?? '';
                  if (texte.length < 3) return 'Saisissez un nom de formule.';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ChampTexte(
                libelle: 'Description (facultatif)',
                controleur: _description,
                indice: 'Accès salle, cours collectifs, vestiaires…',
                icone: Icons.notes_rounded,
                lignes: 3,
                texteCapitalisation: TextCapitalization.sentences,
              ),
              const SizedBox(height: 16),
              ChampTexte(
                libelle: 'Durée (jours)',
                controleur: _duree,
                indice: '30',
                icone: Icons.timelapse_rounded,
                typeClavier: TextInputType.number,
                formatteurs: [FilteringTextInputFormatter.digitsOnly],
                validateur: (valeur) {
                  final duree = int.tryParse(valeur ?? '');
                  if (duree == null || duree < 1 || duree > 3650) {
                    return 'La durée doit être comprise entre 1 et 3650 jours.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _RaccourciDuree(
                    libelle: '1 mois',
                    jours: 30,
                    controleur: _duree,
                  ),
                  _RaccourciDuree(
                    libelle: '3 mois',
                    jours: 90,
                    controleur: _duree,
                  ),
                  _RaccourciDuree(
                    libelle: '6 mois',
                    jours: 180,
                    controleur: _duree,
                  ),
                  _RaccourciDuree(
                    libelle: '1 an',
                    jours: 365,
                    controleur: _duree,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ChampTexte(
                libelle: 'Prix (USD)',
                controleur: _prix,
                indice: '25.00',
                icone: Icons.payments_outlined,
                typeClavier: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                formatteurs: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                validateur: (valeur) {
                  final prix = lireMontantSaisie(valeur);
                  if (prix == null || prix <= 0) {
                    return 'Saisissez un prix supérieur à zéro.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.bordure),
                ),
                child: SwitchListTile(
                  value: _accesIllimite,
                  onChanged: (valeur) =>
                      setState(() => _accesIllimite = valeur),
                  title: Text(
                    'Accès illimité',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  subtitle: Text(
                    'Le membre peut fréquenter la salle sans restriction de séances.',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  secondary: const Icon(
                    Icons.all_inclusive_rounded,
                    color: AppColors.primaire,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              BoutonChargement(
                libelle: _modification
                    ? 'Enregistrer la formule'
                    : 'Créer la formule',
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

class _RaccourciDuree extends StatelessWidget {
  const _RaccourciDuree({
    required this.libelle,
    required this.jours,
    required this.controleur,
  });

  final String libelle;
  final int jours;
  final TextEditingController controleur;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(libelle),
      onPressed: () {
        controleur.text = '$jours';
        FocusScope.of(context).unfocus();
      },
    );
  }
}
