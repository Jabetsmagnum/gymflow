import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/boutons.dart';
import '../../../core/widgets/etats.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/verification_acces.dart';
import '../providers/acces_provider.dart';

/// Scanner de contrôle d'accès : QR code, secours manuel et résultat plein écran.
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  late final MobileScannerController _controleur;
  bool _traitement = false;
  bool _torcheAllumee = false;
  VerificationAcces? _resultat;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _controleur = MobileScannerController(
      formats: const [BarcodeFormat.qrCode],
      detectionSpeed: DetectionSpeed.normal,
      autoStart: true,
    );
  }

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  Future<void> _arreterCamera() async {
    try {
      await _controleur.stop();
    } catch (_) {
      // La caméra peut déjà être arrêtée (permission refusée, etc.).
    }
  }

  Future<void> _demarrerCamera() async {
    try {
      await _controleur.start();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _erreur =
            'Impossible de démarrer la caméra. Vérifiez l’autorisation dans les réglages Android.';
      });
    }
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_traitement || _resultat != null) return;

    final valeur = capture.barcodes
        .map((code) => code.rawValue)
        .whereType<String>()
        .firstWhere((texte) => texte.trim().isNotEmpty, orElse: () => '');

    if (valeur.isEmpty) return;

    final accesProvider = context.read<AccesProvider>();
    setState(() {
      _traitement = true;
      _erreur = null;
    });
    await _arreterCamera();

    final verification = await accesProvider.verifier(
          qrCodeToken: valeur.trim(),
        );

    if (!mounted) return;
    setState(() {
      _traitement = false;
      _resultat = verification;
      _erreur = verification == null ? accesProvider.erreurVerification : null;
    });
  }

  Future<void> _saisieManuelle() async {
    final controleur = TextEditingController();
    final matricule = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (contexte) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 8,
          bottom: MediaQuery.of(contexte).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Saisie manuelle',
              style: Theme.of(contexte).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Utilisez le matricule inscrit sur la carte du membre lorsque le QR code est illisible.',
              style: Theme.of(contexte).textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            TextField(
              controller: controleur,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onSubmitted: (valeur) {
                if (valeur.trim().isNotEmpty) {
                  Navigator.of(contexte).pop(valeur.trim());
                }
              },
              decoration: const InputDecoration(
                hintText: 'GYM-2026-001',
                prefixIcon: Icon(Icons.badge_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                if (controleur.text.trim().isNotEmpty) {
                  Navigator.of(contexte).pop(controleur.text.trim());
                }
              },
              icon: const Icon(Icons.search_rounded, size: 19),
              label: const Text('Vérifier l’accès'),
            ),
          ],
        ),
      ),
    );

    controleur.dispose();
    if (!mounted || matricule == null || matricule.isEmpty) return;

    final accesProvider = context.read<AccesProvider>();
    setState(() {
      _traitement = true;
      _erreur = null;
    });
    await _arreterCamera();

    final verification = await accesProvider.verifier(
          matricule: matricule,
        );

    if (!mounted) return;
    setState(() {
      _traitement = false;
      _resultat = verification;
      _erreur = verification == null ? accesProvider.erreurVerification : null;
    });
  }

  Future<void> _scannerSuivant() async {
    context.read<AccesProvider>().reinitialiserVerification();
    setState(() {
      _resultat = null;
      _erreur = null;
      _traitement = false;
    });
    await _demarrerCamera();
  }

  Future<void> _basculerTorche() async {
    try {
      await _controleur.toggleTorch();
      if (!mounted) return;
      setState(() => _torcheAllumee = !_torcheAllumee);
    } catch (_) {
      // Certains appareils ne disposent pas de flash.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_resultat != null) {
      return _VueResultat(
        verification: _resultat!,
        onSuivant: _scannerSuivant,
        onFermer: () => Navigator.of(context).pop(),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controleur,
            onDetect: _onDetect,
            errorBuilder: (contexte, erreur, enfant) => _ErreurCamera(
              message: erreur.errorCode == MobileScannerErrorCode.permissionDenied
                  ? 'L’accès à la caméra a été refusé. Autorisez la caméra dans les réglages de l’application pour scanner les badges.'
                  : 'La caméra n’est pas disponible sur cet appareil. Utilisez la saisie manuelle.',
              onReessayer: _demarrerCamera,
            ),
          ),
          const _MasqueScan(),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      BoutonIcone(
                        icone: Icons.close_rounded,
                        infoBulle: 'Fermer',
                        fond: Colors.black.withValues(alpha: 0.45),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Contrôle d’accès',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      BoutonIcone(
                        icone: _torcheAllumee
                            ? Icons.flashlight_on_rounded
                            : Icons.flashlight_off_rounded,
                        infoBulle: 'Torche',
                        fond: Colors.black.withValues(alpha: 0.45),
                        couleur: _torcheAllumee ? AppColors.primaire : Colors.white,
                        onPressed: _basculerTorche,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                  ),
                  child: Column(
                    children: [
                      if (_traitement) ...[
                        const SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Vérification du badge…',
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ] else ...[
                        Text(
                          'Placez le QR code du membre dans le cadre',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'La vérification est instantanée et journalisée.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Colors.white70,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                    child: Column(
                      children: [
                        if (_erreur != null) ...[
                          BandeauErreur(
                            message: _erreur!,
                            compact: true,
                            onReessayer: _scannerSuivant,
                          ),
                          const SizedBox(height: 10),
                        ],
                        OutlinedButton.icon(
                          onPressed: _traitement ? null : _saisieManuelle,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                            minimumSize: const Size.fromHeight(50),
                            backgroundColor: Colors.black.withValues(alpha: 0.4),
                          ),
                          icon: const Icon(Icons.keyboard_alt_outlined, size: 19),
                          label: const Text('Saisir un matricule manuellement'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MasqueScan extends StatelessWidget {
  const _MasqueScan();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: SizedBox(
          width: 260,
          height: 260,
          child: CustomPaint(painter: _PeintreMasque()),
        ),
      ),
    );
  }
}

class _PeintreMasque extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fond = Paint()..color = Colors.black.withValues(alpha: 0.55);
    final zone = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(24),
    );
    final chemin = Path()
      ..addRect(Rect.fromLTWH(-1000, -1000, 3000, 3000))
      ..addRRect(zone)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(chemin, fond);

    final bordure = Paint()
      ..color = AppColors.primaire
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final rayon = const Radius.circular(24);

    // Coins du cadre uniquement, pour un rendu de viseur.
    const longueur = 34.0;
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final chemins = [
      Path()
        ..moveTo(rect.left, rect.top + longueur)
        ..lineTo(rect.left, rect.top + rayon.y)
        ..quadraticBezierTo(rect.left, rect.top, rect.left + rayon.x, rect.top)
        ..lineTo(rect.left + longueur, rect.top),
      Path()
        ..moveTo(rect.right - longueur, rect.top)
        ..lineTo(rect.right - rayon.x, rect.top)
        ..quadraticBezierTo(rect.right, rect.top, rect.right, rect.top + rayon.y)
        ..lineTo(rect.right, rect.top + longueur),
      Path()
        ..moveTo(rect.right, rect.bottom - longueur)
        ..lineTo(rect.right, rect.bottom - rayon.y)
        ..quadraticBezierTo(rect.right, rect.bottom, rect.right - rayon.x, rect.bottom)
        ..lineTo(rect.right - longueur, rect.bottom),
      Path()
        ..moveTo(rect.left + longueur, rect.bottom)
        ..lineTo(rect.left + rayon.x, rect.bottom)
        ..quadraticBezierTo(rect.left, rect.bottom, rect.left, rect.bottom - rayon.y)
        ..lineTo(rect.left, rect.bottom - longueur),
    ];

    for (final cheminCoin in chemins) {
      canvas.drawPath(cheminCoin, bordure);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ErreurCamera extends StatelessWidget {
  const _ErreurCamera({required this.message, required this.onReessayer});

  final String message;
  final VoidCallback onReessayer;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.fond,
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.no_photography_outlined,
              size: 52,
              color: AppColors.texteDesactive,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 200,
              child: FilledButton(
                onPressed: onReessayer,
                child: const Text('Réessayer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VueResultat extends StatelessWidget {
  const _VueResultat({
    required this.verification,
    required this.onSuivant,
    required this.onFermer,
  });

  final VerificationAcces verification;
  final VoidCallback onSuivant;
  final VoidCallback onFermer;

  @override
  Widget build(BuildContext context) {
    final autorise = verification.autorise;
    final couleur = autorise ? AppColors.succes : AppColors.danger;
    final membre = verification.membre;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              couleur.withValues(alpha: 0.32),
              AppColors.fond,
              AppColors.fond,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: BoutonIcone(
                    icone: Icons.close_rounded,
                    infoBulle: 'Fermer',
                    onPressed: onFermer,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 116,
                  height: 116,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: couleur.withValues(alpha: 0.16),
                    border: Border.all(color: couleur, width: 3),
                  ),
                  child: Icon(
                    autorise ? Icons.check_rounded : Icons.close_rounded,
                    size: 64,
                    color: couleur,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  autorise ? 'ACCÈS AUTORISÉ' : 'ACCÈS REFUSÉ',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: couleur,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  verification.motif ??
                      (autorise ? 'Bon entraînement !' : 'Vérifiez la situation du membre.'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.texteSecondaire,
                      ),
                ),
                const SizedBox(height: 28),
                if (membre != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: couleur.withValues(alpha: 0.35)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          membre.nomComplet,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          membre.matricule,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: AppColors.texteSecondaire,
                                letterSpacing: 1,
                              ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _info(
                              context,
                              'Formule',
                              membre.planActuel?.nom ?? 'Aucune',
                            ),
                            Container(
                              width: 1,
                              height: 32,
                              color: AppColors.bordure,
                            ),
                            _info(
                              context,
                              'Jours restants',
                              '${verification.joursRestants}',
                              couleur: couleurJoursRestants(verification.joursRestants),
                            ),
                          ],
                        ),
                        if (membre.telephone.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            membre.telephone,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.bordure),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.help_outline_rounded,
                          color: AppColors.texteSecondaire,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Aucun membre ne correspond à ce badge.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  'Vérifié à ${formatHeure(verification.dateHeure?.toIso8601String())}'
                  '${context.read<AuthProvider>().utilisateur == null ? '' : ' par ${context.read<AuthProvider>().utilisateur!.nomComplet}'}',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onSuivant,
                    style: FilledButton.styleFrom(
                      backgroundColor: couleur,
                      foregroundColor: AppColors.fond,
                    ),
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    label: const Text('Scanner le badge suivant'),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: onFermer,
                  child: const Text('Terminer le contrôle'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _info(BuildContext context, String libelle, String valeur, {Color? couleur}) {
    return Column(
      children: [
        Text(
          valeur,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: couleur ?? AppColors.texte,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 2),
        Text(libelle, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
