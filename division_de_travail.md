# GOGYM — Division du travail en cinq parties

Ce document répartit le projet en cinq lots cohérents, attribuables à cinq personnes. Chaque lot couvre une partie du code, mais tous les membres doivent connaître l'ensemble de l'application pour répondre aux questions de l'examen.

## 1. Vue d'ensemble

| Partie | Domaine | Livrable principal | Personne |
|---|---|---|---|
| 1 | Base de données, configuration et sécurité | Schéma PostgreSQL, socle Express, JWT, rôles, Render | Étudiant 1 |
| 2 | API : authentification, utilisateurs et formules | Initialisation, connexion, comptes, CRUD des formules | Étudiant 2 |
| 3 | API : membres, abonnements, accès, alertes, tableau de bord | Logique métier complète de la salle | Étudiant 3 |
| 4 | Mobile : socle, authentification, navigation, réception et scanner | Application connectée, routage par rôle, scan | Étudiant 4 |
| 5 | Mobile : gestion, PDF/QR, espace membre, qualité et documentation | Écrans de gestion, documents, tests, APK, dossier | Étudiant 5 |

Les cinq parties se rejoignent autour de trois contrats :

- les réponses API respectent le format `{ succes, donnees, message?, pagination? }` ;
- les rôles sont `ADMIN`, `RECEPTIONNISTE` et `MEMBRE` ;
- les identifiants, les messages et la documentation restent en français, sans emoji.

## 2. Partie 1 — Base de données, configuration et sécurité

### 2.1 Périmètre

Cette partie pose le socle technique : la base PostgreSQL, la configuration de l'API, l'authentification JWT, le contrôle des rôles, la gestion des erreurs et le déploiement Render.

### 2.2 Fichiers principaux

```
backend/database/schema.sql
backend/database/seed.sql
backend/database/appliquer-sql.js
backend/src/config/env.js
backend/src/config/db.js
backend/src/utils/jwt.js
backend/src/middlewares/auth.middleware.js
backend/src/middlewares/error.middleware.js
backend/src/app.js
backend/src/server.js
backend/.env.example
render.yaml
```

### 2.3 Tâches

- Concevoir les tables `users`, `plans_abonnement`, `membres`, `abonnements` et `logs_acces`.
- Définir les clés primaires UUID, les clés étrangères, les contraintes `CHECK`, les index et le trigger `maj_le`.
- Écrire `seed.sql` : remise à zéro sans aucun compte ni donnée de démonstration.
- Écrire `appliquer-sql.js` pour appliquer le schéma ou le seed via `DATABASE_URL`, avec SSL hors localhost.
- Configurer le pool PostgreSQL (`pg`), les transactions et la sonde `/sante`.
- Charger et valider les variables d'environnement ; rendre `JWT_SECRET` obligatoire en production.
- Signer et vérifier les jetons JWT avec l'émetteur `gymflow-api` et une expiration de 12 heures.
- Écrire `verifyToken` (relecture de l'utilisateur en base) et `authorizeRoles`.
- Centraliser les erreurs, traduire les erreurs PostgreSQL et masquer les traces en production.
- Configurer Helmet, CORS, la limite JSON de 8 Mo, le rate limiting global et celui de `/auth`.
- Rédiger `render.yaml` et la procédure de déploiement.

### 2.4 Points à expliquer à l'examen

- Pourquoi PostgreSQL et pourquoi des UUID.
- Le rôle des contraintes et des index dans l'intégrité et la performance.
- Le cycle d'un jeton : connexion, signature, envoi `Authorization: Bearer`, vérification, relecture en base.
- La différence entre `401` (non authentifié) et `403` (authentifié mais rôle insuffisant).
- Le hachage bcrypt et pourquoi le mot de passe n'est jamais stocké en clair.
- La protection contre les injections SQL par requêtes paramétrées.
- Le verrou d'initialisation qui empêche deux créations simultanées du premier ADMIN.
- Pourquoi `JWT_SECRET` et `DATABASE_URL` ne sont jamais versionnés.
- Le forçage SSL en production et le fonctionnement de `/sante`.

### 2.5 Validation

```powershell
cd backend
npm.cmd run db:schema
npm.cmd run db:seed
npm.cmd start
```

Vérifier `/sante`, une route protégée sans jeton (`401`) et une route protégée avec un rôle insuffisant (`403`).

## 3. Partie 2 — API : authentification, utilisateurs et formules

### 3.1 Périmètre

Cette partie couvre l'initialisation du premier ADMIN, la connexion, le profil, la gestion des comptes du personnel et le CRUD des formules d'abonnement.

### 3.2 Fichiers principaux

```
backend/src/routes/auth.routes.js
backend/src/controllers/auth.controller.js
backend/src/services/auth.service.js
backend/src/validators/auth.validator.js
backend/src/routes/utilisateur.routes.js
backend/src/controllers/utilisateur.controller.js
backend/src/services/utilisateur.service.js
backend/src/validators/utilisateur.validator.js
backend/src/routes/plan.routes.js
backend/src/controllers/plan.controller.js
backend/src/services/plan.service.js
backend/src/validators/plan.validator.js
```

### 3.3 Tâches

- `GET /auth/initialisation` : indiquer si un ADMIN existe déjà.
- `POST /auth/initialisation` : créer le premier ADMIN, renvoyer un jeton, refuser ensuite avec `409`.
- `POST /auth/login` : vérifier l'email et le mot de passe, refuser un compte désactivé, renvoyer le jeton et le profil.
- `GET /auth/me` : renvoyer l'utilisateur connecté et sa fiche membre éventuelle.
- Créer, lister, modifier et désactiver les comptes `ADMIN` et `RECEPTIONNISTE`.
- Interdire à un ADMIN de se désactiver lui-même ou de retirer le dernier ADMIN actif.
- CRUD des formules : nom unique, durée positive, prix positif, accès illimité.
- Refuser la suppression d'une formule utilisée par un abonnement (`409`).
- Autoriser la lecture des formules à l'ADMIN, à la réception et au MEMBRE ; réserver les mutations à l'ADMIN.
- Écrire les schémas Zod et les messages d'erreur en français.

### 3.4 Points à expliquer à l'examen

- Le scénario de premier lancement et le verrouillage définitif de l'initialisation.
- La différence entre un compte `ADMIN`, `RECEPTIONNISTE` et `MEMBRE`.
- Pourquoi l'interface ne propose plus de créer un compte MEMBRE.
- La désactivation logique d'un compte et son effet immédiat sur les requêtes.
- La protection du dernier ADMIN actif.
- L'unicité du nom de formule insensible à la casse.
- La contrainte `409` sur une formule déjà utilisée.

### 3.5 Validation

- Créer le premier ADMIN, vérifier le `409` à la deuxième tentative.
- Se connecter avec un mauvais mot de passe (`401`).
- Créer un compte RECEPTIONNISTE, le désactiver, vérifier le refus de connexion (`403`).
- Créer une formule, la modifier, tenter une suppression utilisée (`409`).
- Vérifier qu'un RECEPTIONNISTE peut lire les formules mais pas les créer (`403`).

## 4. Partie 3 — API : membres, abonnements, accès, alertes et tableau de bord

### 4.1 Périmètre

Cette partie porte le cœur métier : inscription des membres, souscription et renouvellement, calcul des statuts, contrôle d'accès QR/matricule, alertes et statistiques.

### 4.2 Fichiers principaux

```
backend/src/routes/membre.routes.js
backend/src/controllers/membre.controller.js
backend/src/services/membre.service.js
backend/src/validators/membre.validator.js
backend/src/routes/abonnement.routes.js
backend/src/controllers/abonnement.controller.js
backend/src/services/abonnement.service.js
backend/src/validators/abonnement.validator.js
backend/src/routes/acces.routes.js
backend/src/controllers/acces.controller.js
backend/src/services/acces.service.js
backend/src/validators/acces.validator.js
backend/src/routes/alerte.routes.js
backend/src/services/alerte.service.js
backend/src/routes/dashboard.routes.js
backend/src/services/dashboard.service.js
backend/src/services/statut.service.js
backend/src/utils/matricule.js
backend/src/utils/mappers.js
backend/src/utils/pagination.js
```

### 4.3 Tâches

- Liste des membres : pagination, recherche par nom, prénom, téléphone ou matricule, filtres `ACTIF`, `EXPIRE`, `SUSPENDU`, `BIENTOT_EXPIRE` et par formule.
- Création d'un membre : matricule `GYM-AAAA-XXX`, jeton QR unique, photo data URI, statut initial `EXPIRE`.
- Fiche détaillée : membre, abonnements, derniers passages.
- Modification, suspension, réactivation et suppression d'un membre.
- Souscription : vérifier la formule et le membre, refuser un deuxième abonnement `EN_COURS` (`409`), calculer `date_fin = date_debut + duree_jours`.
- Renouvellement : démarrer à `GREATEST(date_fin + 1 jour, CURRENT_DATE)`.
- Annulation et suppression d'un abonnement, réservées à l'ADMIN.
- `POST /acces/verifier` : accepter `qrCodeToken`, `qr_code_token` ou `matricule`, renvoyer `autorise`, `joursRestants` et `motif`, journaliser chaque tentative.
- Motifs de refus : `Badge invalide`, `Compte suspendu`, `Abonnement expiré`, `Aucun abonnement actif`.
- `synchroniserStatuts()` : abonnements échus, membres actifs ou expirés, sans réactivation automatique d'un suspendu.
- Alertes : abonnements à 0 à 7 jours et abonnements expirés.
- Tableau de bord : KPI, revenus sur six mois, répartition des statuts, dernières entrées, données du rapport.

### 4.4 Points à expliquer à l'examen

- Le cycle de vie d'un abonnement et la synchronisation des statuts.
- Pourquoi `BIENTOT_EXPIRE` est un filtre calculé et non un statut stocké.
- La règle d'unicité d'un abonnement `EN_COURS`.
- Le calcul du renouvellement avec `GREATEST`.
- La différence entre un abonnement expiré, annulé et un membre suspendu.
- Le fonctionnement du scan et la journalisation des refus.
- Les raisons pour lesquelles la réception peut créer un membre et souscrire, mais pas modifier ni supprimer.
- Le calcul des revenus et la répartition des statuts.

### 4.5 Validation

- Exécuter la suite API complète : 92 vérifications.
- Vérifier les refus `401`, `403`, `409`, `422`.
- Vérifier les quatre motifs de refus au scan.
- Vérifier qu'un membre sans abonnement est `EXPIRE`, qu'une souscription le passe `ACTIF` et qu'une suspension bloque l'accès.
- Vérifier les dates de renouvellement.

## 5. Partie 4 — Mobile : socle, authentification, navigation, réception et scanner

### 5.1 Périmètre

Cette partie construit l'application Flutter : démarrage, thème, réseau, stockage du jeton, connexion, initialisation, routage par rôle, coquilles de navigation, accueil de la réception et scanner.

### 5.2 Fichiers principaux

```
mobile_app/lib/main.dart
mobile_app/lib/app.dart
mobile_app/lib/core/config/api_config.dart
mobile_app/lib/core/network/api_client.dart
mobile_app/lib/core/network/api_exception.dart
mobile_app/lib/core/theme/app_theme.dart
mobile_app/lib/core/theme/app_colors.dart
mobile_app/lib/core/widgets/
mobile_app/lib/features/auth/
mobile_app/lib/features/splash/
mobile_app/lib/features/shell/screens/main_shell.dart
mobile_app/lib/features/shell/screens/plus_screen.dart
mobile_app/lib/features/reception/
mobile_app/lib/features/acces/screens/scanner_screen.dart
```

### 5.3 Tâches

- Initialiser Flutter, `Intl` en français et les providers.
- Configurer `dio`, l'URL de base, le timeout de 60 s et l'injection du JWT.
- Stocker le jeton dans `flutter_secure_storage` et déconnecter automatiquement sur `401`.
- Construire le thème Material 3 sombre : fond `#0B0F14`, orange `#F97316`, vert `#22C55E`, polices Outfit et Work Sans.
- Écran de démarrage, écran d'initialisation du premier ADMIN, écran de connexion.
- Routage `app.dart` : ADMIN vers `MainShell`, RECEPTIONNISTE vers `ReceptionShell`, MEMBRE vers `MembreShell`.
- `MainShell` ADMIN : 5 onglets, dont le scanner en plein écran à l'index 2.
- `ReceptionShell` : 3 onglets Accueil, Membres et Plus ; l'accueil ne charge aucune donnée de gestion.
- Accueil réception : bouton de scan, rappel de saisie manuelle et accès aux inscriptions.
- Scanner : caméra, saisie du matricule, résultat plein écran, gestion des erreurs.
- Menu Plus : profil, compte, déconnexion, mentions de l'application ; pas de modules de gestion pour la réception.

### 5.4 Points à expliquer à l'examen

- Le rôle de `provider` et la séparation providers/écrans.
- Le cycle du jeton dans `ApiClient` et la déconnexion automatique.
- Pourquoi `API_BASE_URL` est une constante de compilation.
- Le routage par rôle et la différence entre les trois coquilles.
- L'alignement des 5 enfants de l'`IndexedStack` ADMIN et l'ouverture du scanner.
- Le fonctionnement du scanner et la validation du matricule.
- Pourquoi la réception ne voit que trois onglets et aucun module de pilotage.
- Le stockage sécurisé du jeton et l'absence de `print`.

### 5.5 Validation

```powershell
cd mobile_app
flutter analyze --no-pub
flutter test --no-pub
```

Tester manuellement : premier lancement, création ADMIN, connexion des trois rôles, scan d'un badge autorisé et refusé.

## 6. Partie 5 — Mobile : gestion, PDF/QR, espace membre, qualité et documentation

### 6.1 Périmètre

Cette partie couvre les écrans de gestion des membres, des formules et des abonnements, les documents PDF, la carte QR, l'espace personnel MEMBRE, les tests, la documentation et l'APK.

### 6.2 Fichiers principaux

```
mobile_app/lib/features/membres/
mobile_app/lib/features/plans/
mobile_app/lib/features/abonnements/
mobile_app/lib/features/membre_espace/
mobile_app/lib/core/utils/format.dart
mobile_app/lib/core/widgets/avatar_membre.dart
mobile_app/lib/features/membres/services/pdf_carte_membre.dart
mobile_app/lib/features/abonnements/services/pdf_recu.dart
mobile_app/test/widget_test.dart
mobile_app/analysis_options.yaml
README.md
explication.md
division_de_travail.md
```

### 6.3 Tâches

- Annuaire des membres : recherche, filtres, pagination, états chargement/erreur/vide.
- Formulaire de création : identité, téléphone, email, photo depuis la galerie, compression 1080 px et qualité 72, data URI.
- Fiche membre : identité, abonnement, historique, passages, actions.
- Masquer les actions de modification, suspension et suppression pour la réception ; laisser la souscription, le renouvellement, la carte QR et les PDF.
- CRUD des formules côté ADMIN, lecture seule pour la réception.
- Formulaire d'abonnement : choix de la formule, mode de paiement, montant en USD, date de début, aperçu de la période.
- Message adapté quand aucune formule n'existe : l'ADMIN peut en créer une, la réception doit demander à un administrateur.
- Carte membre PDF recto/verso au format carte bancaire, QR identique au scanner, sans encart de conseils d'impression.
- Reçu d'abonnement PDF.
- Espace MEMBRE : tableau de bord, carte numérique, historique, profil.
- Vérifier `formatMontant`, `lireMontantSaisie` et `montantPourSaisie` pour les montants USD.
- Faire passer les chaînes PDF par `textePdf()` à cause des polices Latin-1.
- Maintenir `flutter analyze` sans erreur et les tests au vert.
- Construire l'APK release avec l'URL Render.
- Rédiger et maintenir `README.md`, `explication.md` et `division_de_travail.md`.

### 6.4 Points à expliquer à l'examen

- La logique de `PlansProvider.charger()` qui renvoie la promesse en cours.
- La compression et le stockage de la photo en data URI.
- La génération du QR et sa correspondance avec `POST /acces/verifier`.
- Le format carte bancaire et le contenu du recto/verso.
- Pourquoi `textePdf()` est nécessaire avec les polices intégrées.
- Le masquage des actions selon le rôle et la double protection UI/API.
- La construction de l'APK et la portée de `--dart-define`.
- Le contenu de la suite de tests et la procédure de démonstration.

### 6.5 Validation

- Créer un membre avec photo, vérifier la carte PDF.
- Créer une formule, souscrire, renouveler, générer le reçu.
- Vérifier qu'un RECEPTIONNISTE ne voit pas les actions ADMIN.
- Vérifier qu'un MEMBRE voit sa carte et son historique.
- `flutter analyze --no-pub` et `flutter test --no-pub`.
- Installer l'APK et refaire le parcours complet.

## 7. Planning indicatif

| Semaine | Partie 1 | Partie 2 | Partie 3 | Partie 4 | Partie 5 |
|---|---|---|---|---|---|
| 1 | Schéma, config, JWT | Auth, initialisation | Modèles membres/abonnements | Socle Flutter, thème | Maquettes, composants |
| 2 | Render, sécurité | Utilisateurs, formules | CRUD membres, abonnements | Auth, routage, coquilles | Écrans membres, formules |
| 3 | Tests socle, corrections | Tests auth/formules | Accès, alertes, dashboard | Scanner, réception | PDF, espace membre |
| 4 | Déploiement | Intégration | Intégration | Intégration | Tests, APK, documentation |

## 8. Règles de collaboration

- Tout le code, les messages et la documentation sont en français, sans emoji.
- Les identifiants techniques `gymflow` sont conservés.
- Aucun secret ni mot de passe n'est versionné.
- Chaque partie écrit ses tests avant l'intégration finale.
- Les contrats API sont validés ensemble avant de modifier le mobile.
- Une modification de schéma est reportée dans `schema.sql`, jamais appliquée à la main en production.
- Les comptes de test ne sont jamais créés sur la base de production.
- Avant chaque fusion : `flutter analyze`, `flutter test` et la suite API doivent passer.

## 9. Répartition de la soutenance

| Temps | Intervenant | Contenu |
|---|---|---|
| 3 min | Étudiant 1 | Architecture, base de données, sécurité, Render |
| 3 min | Étudiant 2 | Initialisation, connexion, comptes, formules |
| 4 min | Étudiant 3 | Membres, abonnements, scan, alertes, statistiques |
| 3 min | Étudiant 4 | Application mobile, navigation, réception, scanner |
| 4 min | Étudiant 5 | Gestion mobile, PDF/QR, espace membre, tests, APK |
| 3 min | Tous | Démonstration et questions |

## 10. Critères de réussite

- Les 92 vérifications API passent.
- `flutter analyze --no-pub` ne renvoie aucune erreur.
- `flutter test --no-pub` est au vert.
- L'APK se connecte à l'API Render et permet le parcours complet.
- La réception peut inscrire un client et l'abonner, sans accéder aux formules ni aux modules de gestion.
- La carte PDF contient le recto, le verso et le QR, sans encart de conseils d'impression.
- La base peut être remise à zéro et le premier ADMIN recréé.
- Chaque membre de l'équipe sait expliquer l'ensemble du fonctionnement, pas seulement sa partie.
