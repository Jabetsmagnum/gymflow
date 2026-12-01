import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/utils/format.dart';
import '../../membres/models/membre.dart';
import '../models/statistiques.dart';

final PdfColor _orange = PdfColor.fromInt(0xF97316);
final PdfColor _fond = PdfColor.fromInt(0x0B0F14);
final PdfColor _gris = PdfColor.fromInt(0x64748B);
final PdfColor _grisClair = PdfColor.fromInt(0xF1F5F9);
final PdfColor _bordure = PdfColor.fromInt(0xE2E8F0);
final PdfColor _succes = PdfColor.fromInt(0x16A34A);
final PdfColor _danger = PdfColor.fromInt(0xDC2626);
final PdfColor _avertissement = PdfColor.fromInt(0xD97706);

pw.Widget _enTete(String titre, String sousTitre, String generePar) {
  return pw.Container(
    margin: const pw.EdgeInsets.only(bottom: 16),
    padding: const pw.EdgeInsets.only(bottom: 10),
    decoration: pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: _bordure, width: 0.8)),
    ),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Container(
          width: 30,
          height: 30,
          decoration: pw.BoxDecoration(
            color: _orange,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          alignment: pw.Alignment.center,
          child: pw.Text(
            'G',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: _fond,
            ),
          ),
        ),
        pw.SizedBox(width: 10),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'GYMFLOW',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 1.6,
                  color: _fond,
                ),
              ),
              pw.Text(
                textePdf(titre),
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColor.fromInt(0x475569),
                ),
              ),
            ],
          ),
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              textePdf(sousTitre),
              style: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: _gris,
              ),
            ),
            pw.Text(
              textePdf('Par $generePar'),
              style: const pw.TextStyle(
                fontSize: 8,
                color: PdfColor.fromInt(0x94A3B8),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

pw.Widget _titreSection(String texte) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(top: 14, bottom: 7),
    child: pw.Text(
      textePdf(texte),
      style: pw.TextStyle(
        fontSize: 10,
        fontWeight: pw.FontWeight.bold,
        color: _fond,
        letterSpacing: 0.6,
      ),
    ),
  );
}

pw.Widget _tableauKpis(KpisDashboard kpis) {
  final donnees = [
    [
      'Revenus du mois',
      formatMontant(kpis.revenusMois),
      'Membres actifs',
      '${kpis.membresActifs}',
    ],
    [
      'Revenus cumulés',
      formatMontant(kpis.revenusTotal),
      'Membres expirés',
      '${kpis.membresExpires}',
    ],
    [
      'Entrées du jour',
      '${kpis.entreesJour}',
      'Membres suspendus',
      '${kpis.membresSuspendus}',
    ],
    [
      'Alertes à 7 jours',
      '${kpis.alertesExpiration}',
      'Total membres',
      '${kpis.membresTotal}',
    ],
  ].map((ligne) => ligne.map(textePdf).toList()).toList();

  return pw.TableHelper.fromTextArray(
    data: donnees,
    border: pw.TableBorder.all(color: _bordure, width: 0.6),
    headerCount: 0,
    cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
    cellStyle: const pw.TextStyle(
      fontSize: 8.5,
      color: PdfColor.fromInt(0x334155),
    ),
    cellAlignments: const {
      0: pw.Alignment.centerLeft,
      1: pw.Alignment.centerRight,
      2: pw.Alignment.centerLeft,
      3: pw.Alignment.centerRight,
    },
    cellDecoration: (index, data, rowNum) {
      return pw.BoxDecoration(
        color: rowNum.isEven ? PdfColors.white : _grisClair,
      );
    },
  );
}

pw.Widget _graphiqueRevenus(List<EvolutionRevenu> evolution) {
  if (evolution.isEmpty) {
    return pw.Text(
      'Aucune donnée de revenus disponible.',
      style: pw.TextStyle(fontSize: 9, color: _gris),
    );
  }

  final maximum = evolution
      .map((element) => element.revenus)
      .fold<double>(0, (a, b) => a > b ? a : b);

  return pw.Container(
    height: 120,
    padding: const pw.EdgeInsets.only(top: 10),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
      children: evolution.map((element) {
        final ratio = maximum <= 0
            ? 0.0
            : (element.revenus / maximum).clamp(0.0, 1.0);
        final hauteur = 8 + (ratio * 72);
        return pw.Expanded(
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Text(
                textePdf(formatMontantCompact(element.revenus)),
                style: pw.TextStyle(fontSize: 6.5, color: _gris),
              ),
              pw.SizedBox(height: 3),
              pw.Container(
                width: 18,
                height: hauteur,
                decoration: pw.BoxDecoration(
                  color: _orange,
                  borderRadius: const pw.BorderRadius.vertical(
                    top: pw.Radius.circular(3),
                  ),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                textePdf(
                  element.libelle.length > 4
                      ? element.libelle.substring(0, 4)
                      : element.libelle,
                ),
                style: pw.TextStyle(fontSize: 6.5, color: _gris),
              ),
            ],
          ),
        );
      }).toList(),
    ),
  );
}

pw.Widget _tableauRepartition(List<RepartitionStatut> repartition) {
  final total = repartition.fold<int>(
    0,
    (somme, element) => somme + element.total,
  );
  final donnees = repartition.map((element) {
    final pourcentage = total == 0 ? 0 : (element.total / total * 100).round();
    return [
      textePdf(libelleStatutMembre(element.statut)),
      '${element.total}',
      '$pourcentage %',
    ];
  }).toList();

  return pw.TableHelper.fromTextArray(
    headers: ['Statut', 'Membres', 'Part'],
    data: donnees,
    border: pw.TableBorder.all(color: _bordure, width: 0.6),
    headerDecoration: pw.BoxDecoration(color: _fond),
    headerStyle: pw.TextStyle(
      fontSize: 8.5,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.white,
    ),
    headerAlignment: pw.Alignment.centerLeft,
    cellStyle: const pw.TextStyle(
      fontSize: 8.5,
      color: PdfColor.fromInt(0x334155),
    ),
    cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    cellAlignments: const {
      0: pw.Alignment.centerLeft,
      1: pw.Alignment.center,
      2: pw.Alignment.center,
    },
  );
}

pw.Widget _tableauTopPlans(List<TopPlan> plans) {
  return pw.TableHelper.fromTextArray(
    headers: ['Formule', 'Souscriptions', 'Revenus'],
    data: plans
        .map(
          (plan) => [
            textePdf(plan.nom),
            '${plan.total}',
            textePdf(formatMontant(plan.revenus)),
          ],
        )
        .toList(),
    border: pw.TableBorder.all(color: _bordure, width: 0.6),
    headerDecoration: pw.BoxDecoration(color: _fond),
    headerStyle: pw.TextStyle(
      fontSize: 8.5,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.white,
    ),
    headerAlignment: pw.Alignment.centerLeft,
    cellStyle: const pw.TextStyle(
      fontSize: 8.5,
      color: PdfColor.fromInt(0x334155),
    ),
    cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    cellAlignments: const {
      0: pw.Alignment.centerLeft,
      1: pw.Alignment.center,
      2: pw.Alignment.centerRight,
    },
  );
}

pw.Widget _tableauEntrees(List<dynamic> entrees) {
  if (entrees.isEmpty) {
    return pw.Text(
      'Aucun passage enregistré.',
      style: pw.TextStyle(fontSize: 9, color: _gris),
    );
  }

  return pw.TableHelper.fromTextArray(
    headers: ['Membre', 'Matricule', 'Date et heure', 'Résultat'],
    data: entrees.take(12).map((entree) {
      return [
        textePdf(entree.membreNomComplet ?? 'Badge inconnu'),
        textePdf(entree.membreMatricule ?? '—'),
        textePdf(formatDateHeure(entree.dateHeurePassage?.toIso8601String())),
        entree.autorise ? 'Autorisé' : 'Refusé',
      ];
    }).toList(),
    border: pw.TableBorder.all(color: _bordure, width: 0.6),
    headerDecoration: pw.BoxDecoration(color: _fond),
    headerStyle: pw.TextStyle(
      fontSize: 8,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.white,
    ),
    headerAlignment: pw.Alignment.centerLeft,
    cellStyle: const pw.TextStyle(
      fontSize: 7.5,
      color: PdfColor.fromInt(0x334155),
    ),
    cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
    cellBuilder: (index, valeur, rowNum) {
      if (index == 3) {
        final texte = valeur.toString();
        return pw.Text(
          texte,
          style: pw.TextStyle(
            fontSize: 7.5,
            fontWeight: pw.FontWeight.bold,
            color: texte == 'Autorisé' ? _succes : _danger,
          ),
        );
      }
      return null;
    },
  );
}

List<pw.Widget> _tableauxMembres(List<Membre> membres) {
  final widgets = <pw.Widget>[];
  const tailleLot = 26;

  for (var debut = 0; debut < membres.length; debut += tailleLot) {
    final fin = (debut + tailleLot).clamp(0, membres.length);
    final lot = membres.sublist(debut, fin);
    widgets.add(
      pw.TableHelper.fromTextArray(
        headers: ['Membre', 'Matricule', 'Statut', 'Formule', 'Fin', 'Jours'],
        data: lot.map((membre) {
          return [
            textePdf(membre.nomComplet),
            textePdf(membre.matricule),
            libelleStatutMembre(membre.statut.code),
            textePdf(membre.planActuel?.nom ?? '—'),
            textePdf(
              formatDate(membre.abonnementActuel?.dateFin?.toIso8601String()),
            ),
            membre.abonnementActuel == null
                ? textePdf('—')
                : '${membre.joursRestants}',
          ];
        }).toList(),
        border: pw.TableBorder.all(color: _bordure, width: 0.6),
        headerDecoration: pw.BoxDecoration(color: _fond),
        headerStyle: pw.TextStyle(
          fontSize: 7.5,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
        ),
        headerAlignment: pw.Alignment.centerLeft,
        cellStyle: const pw.TextStyle(
          fontSize: 7,
          color: PdfColor.fromInt(0x334155),
        ),
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        cellAlignments: const {
          0: pw.Alignment.centerLeft,
          1: pw.Alignment.centerLeft,
          2: pw.Alignment.center,
          3: pw.Alignment.centerLeft,
          4: pw.Alignment.center,
          5: pw.Alignment.center,
        },
        cellBuilder: (index, valeur, rowNum) {
          if (index == 2) {
            final texte = valeur.toString();
            final couleur = texte == 'Actif'
                ? _succes
                : texte == 'Suspendu'
                ? _danger
                : _avertissement;
            return pw.Text(
              texte,
              style: pw.TextStyle(
                fontSize: 7,
                fontWeight: pw.FontWeight.bold,
                color: couleur,
              ),
            );
          }
          return null;
        },
      ),
    );
    widgets.add(pw.SizedBox(height: 10));
  }

  return widgets;
}

pw.Widget _piedDePage(pw.Context contexte) {
  return pw.Container(
    margin: const pw.EdgeInsets.only(top: 10),
    padding: const pw.EdgeInsets.only(top: 6),
    decoration: pw.BoxDecoration(
      border: pw.Border(top: pw.BorderSide(color: _bordure, width: 0.6)),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          textePdf('GymFlow • Document confidentiel réservé à la direction'),
          style: const pw.TextStyle(
            fontSize: 7,
            color: PdfColor.fromInt(0x94A3B8),
          ),
        ),
        pw.Text(
          'Page ${contexte.pageNumber} / ${contexte.pagesCount}',
          style: const pw.TextStyle(
            fontSize: 7,
            color: PdfColor.fromInt(0x94A3B8),
          ),
        ),
      ],
    ),
  );
}

/// Export PDF du tableau de bord (accessible à tout le personnel).
Future<void> partagerTableauDeBord({
  required Statistiques statistiques,
  required String generePar,
}) async {
  final document = pw.Document();

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(30, 28, 30, 24),
      header: (contexte) => _enTete(
        'Tableau de bord d’activité',
        'Rapport opérationnel',
        generePar,
      ),
      footer: _piedDePage,
      build: (contexte) => [
        pw.Text(
          textePdf('Synthèse de l’activité'),
          style: pw.TextStyle(
            fontSize: 20,
            fontWeight: pw.FontWeight.bold,
            color: _fond,
          ),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          'Données au ${formatDate(DateTime.now().toIso8601String())}',
          style: pw.TextStyle(fontSize: 9, color: _gris),
        ),
        _titreSection('INDICATEURS CLÉS'),
        _tableauKpis(statistiques.kpis),
        _titreSection('ÉVOLUTION DES REVENUS (6 DERNIERS MOIS)'),
        _graphiqueRevenus(statistiques.evolutionRevenus),
        _titreSection('RÉPARTITION DES MEMBRES'),
        _tableauRepartition(statistiques.repartitionStatuts),
        _titreSection('FORMULES LES PLUS SOUSCRITES'),
        _tableauTopPlans(statistiques.topPlans),
        _titreSection('DERNIERS PASSAGES'),
        _tableauEntrees(statistiques.dernieresEntrees),
      ],
    ),
  );

  final octets = await document.save();
  await Printing.sharePdf(
    bytes: octets,
    filename:
        'gymflow_tableau_de_bord_${DateTime.now().millisecondsSinceEpoch}.pdf',
  );
}

/// Export PDF du rapport global complet (ADMIN uniquement).
Future<void> partagerRapportGlobal({
  required RapportGlobal rapport,
  required String generePar,
}) async {
  final document = pw.Document();
  final statistiques = rapport.statistiques;

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(30, 28, 30, 24),
      header: (contexte) => _enTete(
        'Rapport global d’activité',
        'Document administratif',
        generePar,
      ),
      footer: _piedDePage,
      build: (contexte) => [
        pw.Text(
          'Rapport global GymFlow',
          style: pw.TextStyle(
            fontSize: 22,
            fontWeight: pw.FontWeight.bold,
            color: _fond,
          ),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          'Généré le ${formatDateHeure(rapport.genereLe?.toIso8601String() ?? DateTime.now().toIso8601String())}',
          style: pw.TextStyle(fontSize: 9, color: _gris),
        ),
        _titreSection('INDICATEURS CLÉS'),
        _tableauKpis(statistiques.kpis),
        _titreSection('ÉVOLUTION DES REVENUS (6 DERNIERS MOIS)'),
        _graphiqueRevenus(statistiques.evolutionRevenus),
        _titreSection('RÉPARTITION DES MEMBRES'),
        _tableauRepartition(statistiques.repartitionStatuts),
        _titreSection('FORMULES D’ABONNEMENT'),
        _tableauTopPlans(statistiques.topPlans),
        _titreSection('DERNIERS PASSAGES'),
        _tableauEntrees(statistiques.dernieresEntrees),
        _titreSection('ANNUAIRE DES MEMBRES (${rapport.membres.length})'),
        ..._tableauxMembres(rapport.membres),
      ],
    ),
  );

  final octets = await document.save();
  await Printing.sharePdf(
    bytes: octets,
    filename:
        'gymflow_rapport_global_${DateTime.now().millisecondsSinceEpoch}.pdf',
  );
}
