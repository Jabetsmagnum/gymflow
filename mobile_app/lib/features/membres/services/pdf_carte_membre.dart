import 'dart:convert';
import 'dart:typed_data';

import 'package:barcode/barcode.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/config/api_config.dart';
import '../../../core/utils/format.dart';
import '../models/membre.dart';

final PdfColor _orange = PdfColor.fromInt(0xF97316);
final PdfColor _fond = PdfColor.fromInt(0x0B0F14);
final PdfColor _carte = PdfColor.fromInt(0x1B2530);
final PdfColor _gris = PdfColor.fromInt(0x94A3B8);
final PdfColor _grisFonce = PdfColor.fromInt(0x475569);
final PdfColor _bordure = PdfColor.fromInt(0xE2E8F0);
final PdfColor _succes = PdfColor.fromInt(0x22C55E);
final PdfColor _danger = PdfColor.fromInt(0xEF4444);

const double _largeurCarte = 242.65; // 85,6 mm (format carte bancaire)
const double _hauteurCarte = 153.07; // 54 mm

/// Génère et partage la carte de membre au format PDF (recto et verso).
///
/// Le QR code encode exactement le jeton utilisé par le scanner d'accueil.
Future<void> partagerCarteMembrePdf({required Membre membre}) async {
  final document = pw.Document();
  final photo = _photo(membre.photoUrl);
  final abonnement = membre.abonnementActuel;
  final valide =
      membre.abonnementValide && membre.statut == StatutMembre.actif;
  final validite = abonnement?.dateFin == null
      ? 'Abonnement non valide'
      : 'Valide jusqu\'au ${formatDate(abonnement!.dateFin!.toIso8601String())}';

  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (contexte) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Text(
              textePdf('CARTE DE MEMBRE ${ApiConfig.nomApplication}'),
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: _grisFonce,
                letterSpacing: 2,
              ),
            ),
            pw.SizedBox(height: 18),
            _recto(membre, photo, valide, validite),
            pw.SizedBox(height: 22),
            _verso(membre, photo, valide, validite),
            pw.SizedBox(height: 22),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromInt(0xF8FAFC),
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: _bordure),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    textePdf('CONSEILS D\'IMPRESSION'),
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                      color: _grisFonce,
                      letterSpacing: 1.1,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    textePdf(
                      'Imprimez cette page au format A4, sans mise à l\'échelle '
                      '(100 %), puis découpez les deux cartes en suivant le format '
                      'carte bancaire (85,6 x 54 mm). Le recto porte le QR code utilisé '
                      'au scanner de l\'accueil ; le verso rappelle les consignes d\'usage.',
                    ),
                    style: pw.TextStyle(
                      fontSize: 8.5,
                      color: _grisFonce,
                      lineSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );

  final octets = await document.save();
  await Printing.sharePdf(
    bytes: octets,
    filename: 'carte_${membre.matricule}.pdf',
  );
}

pw.Widget _recto(
  Membre membre,
  pw.MemoryImage? photo,
  bool valide,
  String validite,
) {
  return pw.Container(
    width: _largeurCarte,
    height: _hauteurCarte,
    padding: const pw.EdgeInsets.all(13),
    decoration: pw.BoxDecoration(
      color: _carte,
      borderRadius: pw.BorderRadius.circular(12),
      border: pw.Border.all(color: _orange, width: 0.9),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          children: [
            pw.Container(
              width: 18,
              height: 18,
              decoration: pw.BoxDecoration(
                color: _orange,
                borderRadius: pw.BorderRadius.circular(5),
              ),
              alignment: pw.Alignment.center,
              child: pw.Text(
                'G',
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                  color: _fond,
                ),
              ),
            ),
            pw.SizedBox(width: 7),
            pw.Text(
              'GOGYM',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                letterSpacing: 2,
              ),
            ),
            pw.Spacer(),
            pw.Text(
              textePdf('CARTE DE MEMBRE'),
              style: pw.TextStyle(
                fontSize: 6.5,
                fontWeight: pw.FontWeight.bold,
                color: _orange,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        pw.Spacer(),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            _avatar(membre, photo),
            pw.SizedBox(width: 9),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    textePdf(membre.nomComplet),
                    maxLines: 2,
                    style: pw.TextStyle(
                      fontSize: 11.5,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                      lineSpacing: 1.5,
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    textePdf(membre.matricule),
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                      color: _orange,
                      letterSpacing: 1.2,
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    textePdf(membre.abonnementActuel?.planNom ?? 'Aucun abonnement'),
                    maxLines: 1,
                    style: pw.TextStyle(fontSize: 7, color: _gris),
                  ),
                ],
              ),
            ),
            pw.SizedBox(width: 6),
            pw.Container(
              padding: const pw.EdgeInsets.all(4),
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.BarcodeWidget(
                barcode: Barcode.qrCode(),
                data: membre.qrCodeToken,
                width: 52,
                height: 52,
                color: _fond,
              ),
            ),
          ],
        ),
        pw.Spacer(),
        pw.Row(
          children: [
            pw.Container(
              width: 5,
              height: 5,
              decoration: pw.BoxDecoration(
                color: valide ? _succes : _danger,
                shape: pw.BoxShape.circle,
              ),
            ),
            pw.SizedBox(width: 5),
            pw.Text(
              textePdf(validite),
              style: pw.TextStyle(
                fontSize: 6.8,
                fontWeight: pw.FontWeight.bold,
                color: valide ? _succes : _danger,
              ),
            ),
            pw.Spacer(),
            pw.Text(
              textePdf('${ApiConfig.nomApplication} ${DateTime.now().year}'),
              style: pw.TextStyle(fontSize: 6.5, color: _gris),
            ),
          ],
        ),
      ],
    ),
  );
}

pw.Widget _verso(
  Membre membre,
  pw.MemoryImage? photo,
  bool valide,
  String validite,
) {
  return pw.Container(
    width: _largeurCarte,
    height: _hauteurCarte,
    padding: const pw.EdgeInsets.all(13),
    decoration: pw.BoxDecoration(
      color: PdfColors.white,
      borderRadius: pw.BorderRadius.circular(12),
      border: pw.Border.all(color: _orange, width: 0.9),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          children: [
            pw.Text(
              'GOGYM',
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: _fond,
                letterSpacing: 2,
              ),
            ),
            pw.Spacer(),
            pw.Text(
              textePdf('CARTE PERSONNELLE'),
              style: pw.TextStyle(
                fontSize: 6.5,
                fontWeight: pw.FontWeight.bold,
                color: _grisFonce,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 5),
        pw.Divider(color: _bordure, height: 1),
        pw.SizedBox(height: 6),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _avatarClair(membre, photo),
            pw.SizedBox(width: 8),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _ligne('Membre', membre.nomComplet),
                  _ligne('Matricule', membre.matricule),
                  _ligne(
                    'Formule',
                    membre.abonnementActuel?.planNom ?? 'Aucune formule',
                  ),
                  _ligne('Validité', validite),
                ],
              ),
            ),
          ],
        ),
        pw.Spacer(),
        pw.Text(
          textePdf(
            'Carte strictement personnelle. Présentez le QR code au scanner de '
            'l\'accueil. En cas de perte, contactez la réception.',
          ),
          style: pw.TextStyle(
            fontSize: 6.4,
            color: _grisFonce,
            lineSpacing: 1.6,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Row(
          children: [
            pw.Text(
              textePdf(membre.telephone),
              style: pw.TextStyle(
                fontSize: 7,
                fontWeight: pw.FontWeight.bold,
                color: _fond,
              ),
            ),
            pw.Spacer(),
            pw.Text(
              textePdf(valide ? 'ACCÈS AUTORISÉ' : 'ACCÈS NON VALIDE'),
              style: pw.TextStyle(
                fontSize: 6.5,
                fontWeight: pw.FontWeight.bold,
                color: valide ? _succes : _danger,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

pw.Widget _avatar(Membre membre, pw.MemoryImage? photo) {
  return pw.Container(
    width: 40,
    height: 40,
    decoration: pw.BoxDecoration(
      shape: pw.BoxShape.circle,
      color: PdfColor.fromInt(0x0F1720),
      border: pw.Border.all(color: _orange, width: 0.8),
      image: photo == null
          ? null
          : pw.DecorationImage(image: photo, fit: pw.BoxFit.cover),
    ),
    alignment: pw.Alignment.center,
    child: photo != null
        ? null
        : pw.Text(
            textePdf(initiales(membre.nomComplet)),
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: _orange,
            ),
          ),
  );
}

pw.Widget _avatarClair(Membre membre, pw.MemoryImage? photo) {
  return pw.Container(
    width: 34,
    height: 34,
    decoration: pw.BoxDecoration(
      shape: pw.BoxShape.circle,
      color: PdfColor.fromInt(0xF1F5F9),
      border: pw.Border.all(color: _bordure, width: 0.8),
      image: photo == null
          ? null
          : pw.DecorationImage(image: photo, fit: pw.BoxFit.cover),
    ),
    alignment: pw.Alignment.center,
    child: photo != null
        ? null
        : pw.Text(
            textePdf(initiales(membre.nomComplet)),
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: _grisFonce,
            ),
          ),
  );
}

pw.Widget _ligne(String libelle, String valeur) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 2.5),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 44,
          child: pw.Text(
            textePdf(libelle),
            style: pw.TextStyle(
              fontSize: 6.8,
              fontWeight: pw.FontWeight.bold,
              color: _grisFonce,
            ),
          ),
        ),
        pw.Expanded(
          child: pw.Text(
            textePdf(valeur),
            maxLines: 1,
            style: pw.TextStyle(
              fontSize: 7,
              fontWeight: pw.FontWeight.bold,
              color: _fond,
            ),
          ),
        ),
      ],
    ),
  );
}

pw.MemoryImage? _photo(String? valeur) {
  final texte = valeur?.trim();
  if (texte == null || !texte.startsWith('data:image/')) return null;
  final separateur = texte.indexOf(',');
  if (separateur < 0) return null;
  try {
    final octets = Uint8List.fromList(
      base64Decode(texte.substring(separateur + 1)),
    );
    if (octets.isEmpty) return null;
    return pw.MemoryImage(octets);
  } catch (_) {
    return null;
  }
}
