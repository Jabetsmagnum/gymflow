import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/parse.dart';
import '../../../core/widgets/app_carte.dart';
import '../../../core/widgets/boutons.dart';
import '../../../core/widgets/champs.dart';
import '../../../core/widgets/etats.dart';
import '../../auth/providers/auth_provider.dart';
import '../../membres/models/membre.dart';
import '../../plans/models/plan_abonnement.dart';
import '../../plans/providers/plans_provider.dart';
import '../../plans/screens/plan_form_screen.dart';
import '../models/abonnement.dart';

/// Souscription d'un nouvel abonnement ou renouvellement d'un abonnement existant.
class AbonnementFormScreen extends StatefulWidget {
  const AbonnementFormScreen({
    super.key,
    required this.membre,
    this.abonnementARenouveler,
  });

  final Membre membre;
  final Abonnement? abonnementARenouveler;

  bool get estRenouvellement => abonnementARenouveler != null;

  @override
  State<AbonnementFormScreen> createState() => _AbonnementFormScreenState();
}

class _AbonnementFormScreenState extends State<AbonnementFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montant = TextEditingController();
  final ApiClient _api = ApiClient.instance;

  PlanAbonnement? _plan;
  String _modePaiement = 'ESPECES';
  DateTime _dateDebut = DateTime.now();
  bool _enregistrement = false;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _preparer();
    });
  }

  Future<void> _preparer() async {
    final provider = context.read<PlansProvider>();
    // On rafraîchit systématiquement le catalogue : une formule créée depuis
    // un autre écran doit être visible immédiatement pour la souscription.
    await provider.charger(silencieux: provider.plans.isNotEmpty);
    if (!mounted) return;

    final plans = provider.plans;
    if (plans.isEmpty) return;

    final planIdActuel = widget.abonnementARenouveler?.planId;
    final planActuel = widget.membre.abonnementActuel?.planId;
    setState(() {
      _plan = plans.firstWhere(
        (plan) => plan.id == (planIdActuel ?? planActuel),
        orElse: () => plans.first,
      );
      _montant.text = montantPourSaisie(_plan!.prix);
      if (widget.estRenouvellement) {
        final fin = widget.abonnementARenouveler!.dateFin;
        final maintenant = DateTime.now();
        final aujourdHui = DateTime(
          maintenant.year,
          maintenant.month,
          maintenant.day,
        );
        final lendemain = fin == null
            ? aujourdHui
            : DateTime(
                fin.year,
                fin.month,
                fin.day,
              ).add(const Duration(days: 1));
        // Le backend repart de GREATEST(date_fin + 1, CURRENT_DATE) :
        // l'aperçu doit refléter la même règle pour un abonnement déjà expiré.
        _dateDebut = lendemain.isBefore(aujourdHui) ? aujourdHui : lendemain;
      }
    });
  }

  @override
  void dispose() {
    _montant.dispose();
    super.dispose();
  }

  Future<void> _creerFormule() async {
    final cree = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const PlanFormScreen()),
    );
    if (!mounted || cree != true) return;
    await _preparer();
  }

  void _selectionnerPlan(PlanAbonnement plan) {
    setState(() {
      _plan = plan;
      _montant.text = montantPourSaisie(plan.prix);
    });
  }

  Future<void> _choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateDebut,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Début de l’abonnement',
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (date != null) setState(() => _dateDebut = date);
  }

  Future<void> _enregistrer() async {
    FocusScope.of(context).unfocus();
    if (_plan == null) {
      setState(() => _erreur = 'Sélectionnez une formule d’abonnement.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _enregistrement = true;
      _erreur = null;
    });

    final montant = lireMontantSaisie(_montant.text);
    final corps = <String, dynamic>{
      'planId': _plan!.id,
      'modePaiement': _modePaiement,
      'montantPaye': ?montant,
      if (!widget.estRenouvellement)
        'dateDebut': _dateDebut.toIso8601String().substring(0, 10),
    };

    try {
      final reponse = widget.estRenouvellement
          ? await _api.post(
              '/abonnements/${widget.abonnementARenouveler!.id}/renouveler',
              corps: corps,
            )
          : await _api.post(
              '/abonnements',
              corps: {...corps, 'membreId': widget.membre.id},
            );

      final abonnement = Abonnement.fromJson(
        lireMap(reponse['donnees']) ?? const <String, dynamic>{},
      );
      if (!mounted) return;
      Navigator.of(context).pop(abonnement);
    } on ApiException catch (exception) {
      if (!mounted) return;
      setState(() {
        _erreur = exception.message;
        _enregistrement = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _erreur = 'L’enregistrement de l’abonnement a échoué.';
        _enregistrement = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final plansProvider = context.watch<PlansProvider>();
    final auth = context.watch<AuthProvider>();
    final plan = _plan;
    final dateFin = plan == null
        ? null
        : _dateDebut.add(Duration(days: plan.dureeJours));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.estRenouvellement
              ? 'Renouveler l’abonnement'
              : 'Nouvel abonnement',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              AppCarte(
                couleur: AppColors.surfaceHaute,
                child: Row(
                  children: [
                    const Icon(
                      Icons.person_pin_circle_outlined,
                      color: AppColors.primaire,
                      size: 26,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.membre.nomComplet,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            widget.membre.matricule,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    if (widget.estRenouvellement)
                      Text(
                        'Renouvellement',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.primaire,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (_erreur != null) ...[
                BandeauErreur(message: _erreur!),
                const SizedBox(height: 18),
              ],
              Text(
                'FORMULE',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.primaire,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (plansProvider.chargement && plansProvider.plans.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Chargement(message: 'Chargement des formules…'),
                )
              else if (plansProvider.plans.isEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BandeauErreur(
                      message: plansProvider.erreur ??
                          (auth.estAdmin
                              ? 'Aucune formule disponible. Créez une formule avant de souscrire.'
                              : 'Aucune formule disponible. Demandez à un administrateur de créer une formule.'),
                      onReessayer: _preparer,
                    ),
                    if (auth.estAdmin) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _creerFormule,
                        icon: const Icon(Icons.add_card_outlined),
                        label: const Text('Créer une formule'),
                      ),
                    ],
                  ],
                )
              else
                ...plansProvider.plans.map(
                  (element) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _CartePlan(
                      plan: element,
                      selectionne: element.id == plan?.id,
                      onTap: () => _selectionnerPlan(element),
                    ),
                  ),
                ),
              const SizedBox(height: 22),
              Text(
                'PAIEMENT',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.primaire,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ChoixPaiement(
                    libelle: 'Espèces',
                    icone: Icons.payments_outlined,
                    selectionne: _modePaiement == 'ESPECES',
                    onTap: () => setState(() => _modePaiement = 'ESPECES'),
                  ),
                  _ChoixPaiement(
                    libelle: 'Mobile Money',
                    icone: Icons.phone_android_rounded,
                    selectionne: _modePaiement == 'MOBILE_MONEY',
                    onTap: () => setState(() => _modePaiement = 'MOBILE_MONEY'),
                  ),
                  _ChoixPaiement(
                    libelle: 'Carte',
                    icone: Icons.credit_card_rounded,
                    selectionne: _modePaiement == 'CARTE',
                    onTap: () => setState(() => _modePaiement = 'CARTE'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ChampTexte(
                libelle: 'Montant encaissé (USD)',
                controleur: _montant,
                indice: '25.00',
                icone: Icons.payments_outlined,
                typeClavier: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                formatteurs: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                validateur: (valeur) {
                  final montant = lireMontantSaisie(valeur);
                  if (montant == null || montant <= 0) {
                    return 'Saisissez un montant valide.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              if (widget.estRenouvellement)
                _LigneRecapitulatif(
                  libelle: 'Début du renouvellement',
                  valeur: formatDateObjet(_dateDebut),
                  icone: Icons.event_available_outlined,
                )
              else
                InkWell(
                  onTap: _choisirDate,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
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
                                'Date de début',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formatDateObjet(_dateDebut),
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
              const SizedBox(height: 18),
              AppCarte(
                couleur: AppColors.primaire.withValues(alpha: 0.08),
                bordure: AppColors.primaire.withValues(alpha: 0.3),
                child: Column(
                  children: [
                    _LigneRecapitulatif(
                      libelle: 'Formule',
                      valeur: plan?.nom ?? '—',
                      icone: Icons.card_membership_outlined,
                    ),
                    const SizedBox(height: 12),
                    _LigneRecapitulatif(
                      libelle: 'Période',
                      valeur: dateFin == null
                          ? '—'
                          : '${formatDateObjet(_dateDebut)} → ${formatDateObjet(dateFin)}',
                      icone: Icons.date_range_outlined,
                    ),
                    const SizedBox(height: 12),
                    _LigneRecapitulatif(
                      libelle: 'Durée',
                      valeur: plan == null ? '—' : '${plan.dureeJours} jours',
                      icone: Icons.timelapse_rounded,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              BoutonChargement(
                libelle: widget.estRenouvellement
                    ? 'Enregistrer le renouvellement'
                    : 'Enregistrer l’abonnement',
                icone: Icons.check_circle_outline_rounded,
                chargement: _enregistrement,
                onPressed: plan == null ? null : _enregistrer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartePlan extends StatelessWidget {
  const _CartePlan({
    required this.plan,
    required this.selectionne,
    required this.onTap,
  });

  final PlanAbonnement plan;
  final bool selectionne;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCarte(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      couleur: selectionne
          ? AppColors.primaire.withValues(alpha: 0.1)
          : AppColors.surface,
      bordure: selectionne ? AppColors.primaire : AppColors.bordure,
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selectionne
                    ? AppColors.primaire
                    : AppColors.texteDesactive,
                width: 2,
              ),
            ),
            child: selectionne
                ? const Center(
                    child: SizedBox(
                      width: 10,
                      height: 10,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.primaire,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.nom,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${plan.dureeLibelle} • ${pluriel(plan.nombreAbonnes, 'abonné')}',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
          Text(
            formatMontant(plan.prix),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.primaire,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoixPaiement extends StatelessWidget {
  const _ChoixPaiement({
    required this.libelle,
    required this.icone,
    required this.selectionne,
    required this.onTap,
  });

  final String libelle;
  final IconData icone;
  final bool selectionne;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selectionne
          ? AppColors.primaire.withValues(alpha: 0.12)
          : AppColors.surfaceHaute,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selectionne ? AppColors.primaire : AppColors.bordure,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icone,
                size: 18,
                color: selectionne
                    ? AppColors.primaire
                    : AppColors.texteSecondaire,
              ),
              const SizedBox(width: 7),
              Text(
                libelle,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: selectionne ? AppColors.primaire : AppColors.texte,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LigneRecapitulatif extends StatelessWidget {
  const _LigneRecapitulatif({
    required this.libelle,
    required this.valeur,
    required this.icone,
  });

  final String libelle;
  final String valeur;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icone, size: 18, color: AppColors.texteSecondaire),
        const SizedBox(width: 10),
        Expanded(
          child: Text(libelle, style: Theme.of(context).textTheme.bodySmall),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            valeur,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
