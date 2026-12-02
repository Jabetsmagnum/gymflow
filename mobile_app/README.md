# GOGYM Mobile

Application Android de gestion de salle de sport et d'abonnements, développée avec Flutter.

## Fonctionnalités

### Administrateur (ADMIN)

- Création du premier compte ADMIN au lancement, sans inscription publique
- Onglet Accueil avec indicateurs, graphiques et export PDF
- Liste des membres avec recherche, filtres et pagination
- Création, modification et suppression de membres, photo choisie dans la galerie
- Carte de membre PDF (recto/verso) générée à la création ou depuis la fiche
- Fiche membre avec QR code, abonnements et historique des passages
- Gestion des formules d'abonnement
- Souscription et renouvellement d'abonnement avec reçu PDF
- Scanner QR avec saisie manuelle du matricule en secours
- Historique des accès et alertes d'expiration
- Gestion des comptes du personnel

### Réception (RECEPTIONNISTE)

- Accueil dédié au contrôle de présence
- Scan du QR code ou saisie manuelle du matricule
- Résultat d'accès affiché immédiatement, passage journalisé
- Profil et déconnexion uniquement, sans accès aux données de gestion

### Membre

- Tableau de bord personnel avec jauge des jours restants
- Carte de membre numérique avec QR code, exportable en PDF
- Historique personnel des passages
- Profil et déconnexion

Les anciens comptes membres restent pris en charge ; la création d'un compte `MEMBRE` n'est plus proposée dans l'application.

## Configuration de l'API

L'URL de l'API est définie à la compilation :

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api/v1
```

Valeur par défaut : `http://10.0.2.2:5000/api/v1` (machine hôte vue depuis l'émulateur Android).

Pour un appareil physique, utilisez l'adresse IP locale de la machine :

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000/api/v1
```

Pour une API déployée sur Render :

```bash
flutter run --dart-define=API_BASE_URL=https://mon-api.onrender.com/api/v1
```

## Installation

```bash
flutter pub get
flutter run
```

## Construction de l'APK

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://mon-api.onrender.com/api/v1
```

L'APK est généré dans `build/app/outputs/flutter-apk/app-release.apk`.

## Vérifications

```bash
flutter analyze
flutter test
```

## Configuration Android

- `applicationId` : `com.gymflow.app`
- `minSdk` : 24 (Android 7.0)
- Permissions : `INTERNET` et `CAMERA`
- Trafic HTTP en clair autorisé pour le développement local
- Thème Material 3 sombre : orange `#F97316`, vert `#22C55E`, fond `#0B0F14`
- Polices Outfit et Work Sans

## Structure

```
lib/
├── core/          # Configuration, réseau, stockage, thème, widgets partagés
└── features/
    ├── abonnements/
    ├── acces/
    ├── alertes/
    ├── auth/
    ├── dashboard/
    ├── membre_espace/
    ├── membres/
    ├── plans/
    ├── reception/
    ├── shell/
    ├── splash/
    └── utilisateurs/
```
