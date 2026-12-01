import 'package:barcode/barcode.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/config/api_config.dart';
import '../../../core/utils/format.dart';
import '../../abonnements/models/abonnement.dart';
import '../../membres/models/membre.dart';

final PdfColor _orange = PdfColor.fromInt(0xF97316);
final PdfColor _fondSombre = PdfColor.fromInt(0x0B0F14);
final PdfColor _gris = PdfColor.fromInt(0x64748B);
final PdfColor _grisClair = PdfColor.fromInt(0xF1F5F9);
final PdfColor _bordure = PdfColor.fromInt(0xE2E8F0);

/// Génère et partage le reçu PDF d'un abonnement (ou d'un renouvellement).
Future<void> partagerRecuAbonnement({
  required Membre membre,
  required Abonnement abonnement,
  String? enregistrePar,
}) async {
  final document = pw.Document();
  final numero = abonnement.id.replaceAll('-', '').toUpperCase();
  final reference = numero.length >= 8 ? numero.substring(0, 8) : numero;

  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (contexte) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.all(22),
              decoration: pw.BoxDecoration(
                color: _fondSombre,
                borderRadius: pw.BorderRadius.circular(14),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'GYMFLOW',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        'Gestion de salle de sport & abonnements',
                        style: const pw.TextStyle(
                          color: PdfColor.fromInt(0x94A3B8),
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: pw.BoxDecoration(
                      color: _orange,
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Text(
                      textePdf('REÇU D’ABONNEMENT'),
                      style: pw.TextStyle(
                        color: _fondSombre,
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _blocInfo('RÉFÉRENCE', 'AB-${reference.toUpperCase()}'),
                _blocInfo(
                  'DATE D’ÉMISSION',
                  formatDate(
                    abonnement.creeLe?.toIso8601String() ??
                        DateTime.now().toIso8601String(),
                  ),
                ),
                _blocInfo('MATRICULE', membre.matricule),
              ],
            ),
            pw.SizedBox(height: 24),
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: _grisClair,
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: _bordure),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'MEMBRE',
                    style: pw.TextStyle(
                      fontSize: 8.5,
                      fontWeight: pw.FontWeight.bold,
                      color: _gris,
                      letterSpacing: 1.1,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    textePdf(membre.nomComplet),
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: _fondSombre,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    textePdf(
                      '${membre.telephone}${membre.email == null ? '' : '  •  ${membre.email}'}',
                    ),
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColor.fromInt(0x475569),
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 18),
            pw.Text(
              'DÉTAIL DE LA SOUSCRIPTION',
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: _gris,
                letterSpacing: 1.1,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Table(
              border: pw.TableBorder.all(color: _bordure),
              columnWidths: const {
                0: pw.FlexColumnWidth(2),
                1: pw.FlexColumnWidth(3),
              },
              children: [
                _ligneTableau('Formule', abonnement.planNom),
                _ligneTableau('Durée', '${abonnement.dureeJours} jours'),
                _ligneTableau(
                  'Date de début',
                  formatDate(abonnement.dateDebut?.toIso8601String()),
                ),
                _ligneTableau(
                  'Date de fin',
                  formatDate(abonnement.dateFin?.toIso8601String()),
                ),
                _ligneTableau(
                  'Mode de paiement',
                  libelleModePaiement(abonnement.modePaiement),
                ),
                _ligneTableau(
                  'Statut',
                  libelleStatutAbonnement(abonnement.statut),
                ),
                if (enregistrePar != null && enregistrePar.isNotEmpty)
                  _ligneTableau('Enregistré par', enregistrePar),
              ],
            ),
            pw.SizedBox(height: 16),
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: _orange,
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'MONTANT RÉGLÉ',
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: _fondSombre,
                      letterSpacing: 1,
                    ),
                  ),
                  pw.Text(
                    textePdf(formatMontant(abonnement.montantPaye)),
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: _fondSombre,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 24),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: _bordure),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.BarcodeWidget(
                    barcode: Barcode.qrCode(),
                    data: membre.qrCodeToken,
                    width: 96,
                    height: 96,
                    color: _fondSombre,
                  ),
                ),
                pw.SizedBox(width: 16),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Votre badge numérique',
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                          color: _fondSombre,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        textePdf(
                          'Scannez ce QR code à l’entrée de la salle. Il est également disponible '
                          'à tout moment dans votre application ${ApiConfig.nomApplication}.',
                        ),
                        style: const pw.TextStyle(
                          fontSize: 9,
                          color: PdfColor.fromInt(0x475569),
                          lineSpacing: 2,
                        ),
                      ),
                      pw.SizedBox(height: 10),
                      pw.Text(
                        textePdf(
                          'Ce reçu est généré électroniquement et tient lieu de preuve de paiement. '
                          'Conservez-le jusqu’à la fin de votre abonnement.',
                        ),
                        style: const pw.TextStyle(
                          fontSize: 8,
                          color: PdfColor.fromInt(0x64748B),
                          lineSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            pw.Spacer(),
            pw.Divider(color: _bordure),
            pw.SizedBox(height: 4),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  textePdf('GymFlow • Merci de votre confiance'),
                  style: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColor.fromInt(0x64748B),
                  ),
                ),
                pw.Text(
                  textePdf(
                    'Émis le ${formatDate(DateTime.now().toIso8601String())}',
                  ),
                  style: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColor.fromInt(0x64748B),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );

  final octets = await document.save();
  await Printing.sharePdf(
    bytes: octets,
    filename: 'recu_${membre.matricule}_$reference.pdf',
  );
}

pw.Widget _blocInfo(String libelle, String valeur) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        textePdf(libelle),
        style: pw.TextStyle(
          fontSize: 7.5,
          fontWeight: pw.FontWeight.bold,
          color: _gris,
          letterSpacing: 1,
        ),
      ),
      pw.SizedBox(height: 3),
      pw.Text(
        textePdf(valeur),
        style: pw.TextStyle(
          fontSize: 11,
          fontWeight: pw.FontWeight.bold,
          color: _fondSombre,
        ),
      ),
    ],
  );
}

pw.TableRow _ligneTableau(String libelle, String valeur) {
  return pw.TableRow(
    children: [
      pw.Container(
        color: _grisClair,
        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: pw.Text(
          textePdf(libelle),
          style: pw.TextStyle(
            fontSize: 9.5,
            fontWeight: pw.FontWeight.bold,
            color: PdfColor.fromInt(0x475569),
          ),
        ),
      ),
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: pw.Text(
          textePdf(valeur),
          style: pw.TextStyle(fontSize: 9.5, color: _fondSombre),
        ),
      ),
    ],
  );
}
