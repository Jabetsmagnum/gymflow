# GOGYM — Dossier d'explication

Ce document présente le fonctionnement complet de GOGYM, son architecture, ses règles métier, sa sécurité et sa mise en ligne sur Render. Il sert de support pour l'exposé et la soutenance de l'examen.

## 1. Présentation du projet

GOGYM est une application de gestion de salle de sport et d'abonnements. Elle se compose de deux livrables :

- une **API REST** en Node.js, Express et PostgreSQL, préfixée `/api/v1` ;
- une **application mobile Android** en Flutter, nommée GOGYM, qui consomme cette API.

Le nom visible est **GOGYM**. Les identifiants techniques conservent `gymflow` : dépôt `Jabetsmagnum/gymflow`, `applicationId com.gymflow.app`, package Dart `gymflow_mobile`, clé de stockage `gymflow_token_jwt`.

### 1.1 Objectif

Centraliser la gestion d'une salle :

- inscription des clients et suivi de leur abonnement ;
- contrôle d'accès par QR code ou matricule ;
- alertes sur les abonnements qui expirent ;
- tableau de bord et rapports pour la direction ;
- espace personnel pour les anciens comptes membres.

### 1.2 Utilisateurs cibles

| Profil | Usage |
|---|---|
| ADMIN | Gestion complète de la salle : membres, formules, abonnements, accès, alertes, statistiques et comptes |
| RECEPTIONNISTE | Accueil : scan de présence, inscription d'un client, souscription ou renouvellement d'un abonnement |
| MEMBRE | Ancien compte adhérent : espace personnel, carte QR et historique de ses propres passages |

L'application ne propose plus d'inscription publique. Au premier lancement, elle crée le premier ADMIN ; ensuite, elle affiche la connexion.

## 2. Architecture générale

```
Application Android Flutter
        |
        | HTTPS + JWT (Authorization: Bearer ...)
        v
API REST Express (Render)
        |
        | Pool PostgreSQL (requêtes paramétrées)
        v
Base PostgreSQL (Render)
```

### 2.1 Technologies

| Couche | Technologie | Rôle |
|---|---|---|
| Mobile | Flutter, Dart, Material 3 | Interface Android, état avec `provider`, navigation |
| Réseau mobile | `dio` | Appels HTTP, injection du JWT, timeout de 60 s |
| Stockage mobile | `flutter_secure_storage` | Conservation du jeton dans le Keystore Android |
| API | Node.js, Express | Routes, middlewares, contrôleurs, services |
| Validation | Zod | Schémas d'entrée et messages en français |
| Base | PostgreSQL | Données, contraintes, index, triggers |
| Accès base | `pg` | Pool de connexions et transactions |
| Sécurité API | `jsonwebtoken`, `bcryptjs`, `helmet`, `cors`, `express-rate-limit` | Authentification, hachage, en-têtes, CORS, limitation de débit |
| PDF mobile | `pdf`, `printing`, `qr_flutter`, `barcode` | Carte membre, reçu d'abonnement, QR code |
| Déploiement | Render | Service web Node.js et base PostgreSQL |

### 2.2 Arborescence utile

```
gymflow/
├── backend/
│   ├── api-test/
│   │   ├── test-api.js          # Suite de 92 vérifications
│   │   └── requests.http        # Collection REST Client
│   ├── database/
│   │   ├── schema.sql           # Tables, contraintes, index, triggers
│   │   ├── seed.sql             # Remise à zéro, aucun compte
│   │   └── appliquer-sql.js     # Application du SQL sur DATABASE_URL
│   ├── src/
│   │   ├── config/              # Environnement et pool PostgreSQL
│   │   ├── controllers/         # Couche HTTP
│   │   ├── middlewares/         # JWT, rôles, validation, erreurs
│   │   ├── routes/              # Définition des routes /api/v1
│   │   ├── services/            # Règles métier et requêtes SQL
│   │   ├── validators/          # Schémas Zod
│   │   ├── utils/               # JWT, pagination, mappers, dates
│   │   ├── app.js               # Configuration Express
│   │   └── server.js            # Démarrage
│   ├── .env.example
│   └── package.json
├── mobile_app/
│   ├── android/                 # Configuration Android
│   ├── lib/
│   │   ├── core/                # Thème, réseau, stockage, widgets
│   │   └── features/            # Auth, accueil, membres, plans, abonnements...
│   ├── test/widget_test.dart
│   └── pubspec.yaml
├── render.yaml                  # Blueprint Render
├── explication.md               # Ce document
├── division_de_travail.md       # Répartition en cinq parties
└── README.md
```

## 3. Fonctionnement de l'application

### 3.1 Premier lancement et initialisation

1. L'application appelle `GET /auth/initialisation`.
2. Si aucun ADMIN n'existe, l'écran d'initialisation demande le nom, l'email et le mot de passe.
3. `POST /auth/initialisation` crée le premier ADMIN et renvoie un jeton JWT.
4. Une fois un ADMIN créé, l'opération est refusée avec `409`, même si cet ADMIN est désactivé. Cela empêche de rejouer l'initialisation pour prendre le contrôle de la salle.
5. Aux lancements suivants, l'application affiche uniquement la connexion.

### 3.2 Connexion et routage par rôle

`POST /auth/login` vérifie l'email et le mot de passe, puis renvoie :

```json
{
  "succes": true,
  "donnees": {
    "token": "eyJ...",
    "utilisateur": { "id": "...", "nomComplet": "...", "email": "...", "role": "ADMIN" },
    "membre": null
  }
}
```

Le mobile conserve le jeton dans `flutter_secure_storage` et l'ajoute à chaque requête. Après connexion, `app.dart` route selon le rôle :

| Rôle | Coquille | Onglets |
|---|---|---|
| ADMIN | `MainShell` | Accueil, Membres, Scanner, Alertes, Plus |
| RECEPTIONNISTE | `ReceptionShell` | Accueil, Membres, Plus |
| MEMBRE | `MembreShell` | Accueil, Ma carte, Historique, Profil |

### 3.3 Droits par rôle

| Action | ADMIN | RECEPTIONNISTE | MEMBRE |
|---|---|---|---|
| Se connecter, `/auth/me` | Oui | Oui | Oui |
| Voir l'annuaire et la fiche d'un membre | Oui | Oui | Non |
| Créer un membre | Oui | Oui | Non |
| Modifier, suspendre, supprimer un membre | Oui | Non | Non |
| Voir les formules | Oui | Oui (lecture) | Oui (lecture) |
| Créer, modifier, supprimer une formule | Oui | Non | Non |
| Souscrire ou renouveler un abonnement | Oui | Oui | Non |
| Annuler ou supprimer un abonnement | Oui | Non | Non |
| Voir la liste globale des abonnements | Oui | Non | Non |
| Scanner un badge (`POST /acces/verifier`) | Oui | Oui | Non |
| Voir le journal global des passages | Oui | Non | Non |
| Voir les alertes, statistiques et comptes | Oui | Non | Non |
| Voir son propre espace membre | Non | Non | Oui |

La réception peut donc **inscrire un client** et **enregistrer son abonnement**, mais elle ne gère ni les formules, ni la modification des fiches, ni les modules de pilotage. La fiche d'un membre affiche ses derniers passages ; le journal global reste réservé à l'ADMIN.

### 3.4 Parcours ADMIN

1. Se connecte et arrive sur l'accueil avec les indicateurs : membres, revenus du mois, abonnements actifs, entrées du jour.
2. Crée les formules (nom, durée, prix en USD, accès illimité).
3. Inscrit les membres : identité, téléphone, email facultatif, photo depuis la galerie, date d'inscription.
4. Le backend génère automatiquement le matricule `GYM-AAAA-XXX` et un jeton QR unique.
5. La carte PDF recto/verso est proposée immédiatement après la création.
6. Souscrit un abonnement, le renouvelle, l'annule ou le supprime.
7. Consulte l'historique des passages, les alertes et les statistiques.
8. Gère les comptes du personnel (`ADMIN` et `RECEPTIONNISTE`).
9. Peut suspendre un membre, ce qui bloque immédiatement son accès, sans supprimer son abonnement.

### 3.5 Parcours RÉCEPTION

1. Se connecte : la coquille affiche trois onglets.
2. **Accueil** : scan du QR code ou saisie du matricule, avec un rappel vers l'onglet Membres pour les inscriptions.
3. **Membres** : annuaire, recherche, filtres, fiche détaillée.
4. Bouton **Nouveau membre** : création de la fiche et génération de la carte PDF.
5. Depuis la fiche : **Souscrire un abonnement** ou **Renouveler**, en choisissant une formule existante.
6. La réception ne voit ni le menu de gestion des formules, ni les boutons de modification, de suspension ou de suppression.
7. **Plus** : profil, informations sur l'application et déconnexion.

### 3.6 Parcours MEMBRE

Les anciens comptes `MEMBRE` conservent un espace personnel :

- statut de l'abonnement et jours restants ;
- carte numérique avec QR code ;
- historique de leurs propres passages ;
- profil et déconnexion.

La création de nouveaux comptes MEMBRE n'est plus proposée dans l'interface. Le rôle reste pris en charge par l'API pour ne pas casser les comptes existants.

### 3.7 Règles des abonnements

- Un membre sans abonnement valide est `EXPIRE`.
- Un abonnement `EN_COURS` dont la date de fin est passée devient `EXPIRE`.
- Un membre non suspendu avec un abonnement valide devient `ACTIF`.
- Un membre `SUSPENDU` n'est jamais réactivé automatiquement.
- Un seul abonnement `EN_COURS` par membre : une deuxième souscription active renvoie `409`.
- Le renouvellement commence à `GREATEST(date_fin + 1 jour, CURRENT_DATE)` : le lendemain de la fin, ou aujourd'hui si l'abonnement est déjà expiré.
- `BIENTOT_EXPIRE` est un filtre calculé sur 0 à 7 jours, pas un statut stocké.
- Les montants sont en dollars américains (`USD`), stockés en `NUMERIC(12,2)` et affichés avec deux décimales.

La fonction `synchroniserStatuts()` est appelée par les listes et mutations concernées. Elle met à jour les statuts en base avant de renvoyer les données, ce qui évite d'afficher un membre encore `ACTIF` alors que son abonnement est échu.

### 3.8 Contrôle d'accès

`POST /acces/verifier` accepte :

```json
{ "qrCodeToken": "uuid-du-badge" }
```

ou

```json
{ "qr_code_token": "uuid-du-badge" }
```

ou

```json
{ "matricule": "GYM-2026-001" }
```

La réponse indique `autorise`, `joursRestants` et `motif`. Les motifs de refus sont :

- `Badge invalide` ;
- `Compte suspendu` ;
- `Abonnement expiré` ;
- `Aucun abonnement actif`.

Chaque tentative, autorisée ou refusée, est journalisée dans `logs_acces` avec l'utilisateur qui a vérifié.

### 3.9 Alertes et tableau de bord

- `/alertes/expirations?jours=7` renvoie les abonnements proches de l'échéance et les abonnements expirés.
- `/alertes/resume` fournit les compteurs.
- `/dashboard/stats` fournit les KPI, l'évolution des revenus sur six mois, la répartition des statuts et les dernières entrées.
- `/dashboard/rapport` fournit les données du rapport PDF global.

### 3.10 Documents PDF

- **Carte membre** : recto/verso au format carte bancaire (85,6 x 54 mm), avec photo, matricule, formule, validité et QR code. Le PDF contient uniquement les deux faces, sans encart de conseils d'impression.
- **Reçu d'abonnement** : montant, formule, période, mode de paiement et agent qui a enregistré l'opération.

Les polices PDF intégrées Helvetica ne couvrent que le Latin-1. Les chaînes dynamiques passent par `textePdf()` pour éviter un rendu cassé avec les accents, les apostrophes typographiques et les espaces fines de `intl`.

## 4. Base de données

### 4.1 Tables

| Table | Rôle | Points clés |
|---|---|---|
| `users` | Comptes du personnel et comptes membres | Email unique insensible à la casse, rôle `ADMIN/RECEPTIONNISTE/MEMBRE`, `actif` |
| `plans_abonnement` | Formules commerciales | Nom unique, durée positive, prix positif |
| `membres` | Adhérents | Matricule unique, jeton QR unique, statut `ACTIF/EXPIRE/SUSPENDU`, photo, lien facultatif vers `users` |
| `abonnements` | Souscriptions | Dates cohérentes, montant payé, mode de paiement, statut `EN_COURS/EXPIRE/ANNULE`, agent enregistreur |
| `logs_acces` | Journal des passages | Statut `AUTORISE/REFUSE`, motif obligatoire si refus, vérificateur |

### 4.2 Relations

- `membres.user_id` référence `users.id` avec `ON DELETE SET NULL` : supprimer un compte ne supprime pas la fiche.
- `abonnements.membre_id` référence `membres.id` avec suppression en cascade : supprimer un membre supprime ses abonnements et ses passages.
- `abonnements.plan_id` référence `plans_abonnement.id` : une formule utilisée ne peut pas être supprimée.
- `abonnements.enregistre_par` et `logs_acces.verifie_par` référencent `users.id`.

### 4.3 Contraintes et index

- Index uniques sur l'email, le nom de formule, le matricule et le jeton QR.
- Index sur les statuts, les dates de fin, les noms et les téléphones pour accélérer les listes et filtres.
- Contraintes `CHECK` sur les rôles, les statuts, les dates, les montants et les modes de paiement.
- Trigger `maj_date_modification()` sur les tables principales pour mettre à jour `maj_le`.

### 4.4 Remise à zéro

Il n'y a pas de système de migrations. Toute évolution du schéma doit être reportée dans `database/schema.sql`, qui supprime puis recrée les tables.

```powershell
cd backend
npm.cmd run db:schema
npm.cmd run db:seed
```

`seed.sql` ne crée aucun compte et aucune donnée de démonstration. Le premier ADMIN se crée ensuite dans l'application.

## 5. Sécurité

### 5.1 Authentification

- Les mots de passe sont hachés avec **bcrypt**, 10 rounds. Le mot de passe en clair n'est jamais stocké.
- Un jeton **JWT** est signé avec `JWT_SECRET`, avec l'émetteur `gymflow-api` et une expiration de 12 heures par défaut (`JWT_EXPIRES_IN`).
- Le jeton contient `sub` (identifiant utilisateur), `role` et `email`.
- À chaque requête protégée, le middleware recharge l'utilisateur depuis la base : un compte supprimé ou désactivé est refusé immédiatement, même si son jeton n'a pas expiré.
- Le mobile stocke le jeton dans `flutter_secure_storage` et déconnecte automatiquement sur `401`.

### 5.2 Autorisation

- Chaque route de gestion déclare explicitement les rôles autorisés avec `authorizeRoles`.
- Un jeton valide mais un rôle insuffisant renvoie `403`.
- Un jeton absent, invalide ou expiré renvoie `401`.
- La réception dispose du minimum nécessaire : lecture des membres et des formules, création d'un membre, souscription et renouvellement.
- Les mutations sensibles restent réservées à l'ADMIN : modification, suspension, suppression, formules, annulation, utilisateurs, alertes, statistiques et journal global.

### 5.3 Initialisation contrôlée

`POST /auth/initialisation` est public uniquement tant qu'aucun ADMIN n'existe. La création est protégée par une transaction et un verrou `LOCK TABLE users IN EXCLUSIVE MODE`, ce qui empêche deux créations simultanées. Ensuite, l'endpoint renvoie `409`.

### 5.4 Validation et injection SQL

- Toutes les entrées passent par des schémas **Zod** : types, longueurs, formats, énumérations. Une erreur renvoie `422` avec des messages en français.
- Les requêtes PostgreSQL sont **paramétrées** (`$1`, `$2`, etc.). Les valeurs ne sont jamais concaténées dans le SQL.
- Les identifiants sont validés en UUID avant d'atteindre les services.
- Les erreurs PostgreSQL fréquentes sont traduites en `409`, `422` ou `400` sans exposer la structure interne.

### 5.5 Durcissement HTTP

- `helmet` ajoute les en-têtes de sécurité.
- `x-powered-by` est désactivé.
- CORS est configurable via `CORS_ORIGIN` ; `*` autorise l'application mobile et les outils de test.
- Le corps JSON est limité à 8 Mo pour accepter les photos en base64.
- La photo membre est limitée à 5 Mo côté API et 3 Mo côté mobile, avec compression à 1080 px et qualité 72.
- La limitation de débit est de **500 requêtes / 15 minutes** en global et **30 requêtes / 15 minutes** sur `/auth`.
- En production, les erreurs 500 renvoient un message générique et ne renvoient pas la trace.

### 5.6 Secrets et configuration

- `.env` n'est jamais versionné.
- En production, `JWT_SECRET` est obligatoire : l'API refuse de démarrer s'il manque.
- `DATABASE_URL` est fournie par Render.
- SSL PostgreSQL est forcé en production (`DB_SSL=true` ou `NODE_ENV=production`).
- Les journaux Render ne contiennent pas le mot de passe de la base.

### 5.7 Journalisation et traçabilité

- Chaque passage est enregistré dans `logs_acces` : membre, identifiant tenté, date, statut, motif, agent.
- Les abonnements conservent l'agent qui les a enregistrés.
- Les tables principales ont `cree_le` et `maj_le`, mis à jour par trigger.
- Les refus d'accès sont aussi journalisés, ce qui permet de détecter les badges invalides ou les abonnements expirés.

### 5.8 Sécurité mobile

- Le jeton est stocké dans le Keystore Android via `flutter_secure_storage`.
- Aucun `print` ni `debugPrint` dans le code livré (`avoid_print` est actif).
- Le trafic HTTP en clair n'est autorisé que pour le développement local ; la production utilise HTTPS Render.
- La carte PDF encode le même jeton QR que le scanner ; elle ne contient pas de mot de passe.
- La release est signée avec la clé debug volontairement pour l'examen. Pour une publication Play Store, il faudra un keystore de release.

### 5.9 Limites de sécurité connues

- Le JWT n'est pas révocable individuellement avant son expiration ; la désactivation d'un compte est compensée par la relecture en base à chaque requête.
- La limitation de débit est en mémoire : elle se réinitialise au redémarrage et n'est pas partagée entre plusieurs instances.
- Le plan gratuit Render met le service en veille ; le premier appel peut être lent.
- La clé de signature Android est celle du debug : acceptable pour l'examen, pas pour le Play Store.
- Les photos sont stockées en base sous forme de data URI base64 : simple, mais moins optimal qu'un stockage objet.

## 6. Mise en ligne sur Render

### 6.1 Ce que décrit `render.yaml`

Le blueprint déclare :

- un service web Node.js `gymflow-api`, dossier `backend`, commande de build `npm install`, commande de démarrage `npm start` ;
- une base PostgreSQL `gymflow-db` ;
- les variables `NODE_ENV=production`, `DB_SSL=true`, `JWT_EXPIRES_IN=12h`, `CORS_ORIGIN=*` ;
- `JWT_SECRET` généré automatiquement ;
- `DATABASE_URL` injectée depuis la base.

Le service réellement utilisé est `gymflow-api-vitg`, accessible à l'adresse `https://gymflow-api-vitg.onrender.com`. La sonde de santé est `/sante`.

### 6.2 Procédure complète

1. Pousser le dépôt sur GitHub, branche `main`.
2. Sur Render : **New > Blueprint**, sélectionner le dépôt.
3. Render crée le service et la base, puis injecte `DATABASE_URL` et `JWT_SECRET`.
4. Après le premier déploiement, copier l'**External Database URL** depuis la base Render.
5. Depuis un poste de travail, appliquer le schéma et le seed :

```powershell
cd C:\Users\gjabe\gymflow\backend
$env:DATABASE_URL = "postgresql://...render.com/gymflow"
$env:DB_SSL = "true"
npm.cmd run db:schema
npm.cmd run db:seed
```

6. Vérifier la santé :

```powershell
Invoke-RestMethod https://gymflow-api-vitg.onrender.com/sante
```

Réponse attendue :

```json
{
  "succes": true,
  "statut": "ok",
  "baseDeDonnees": "connectée"
}
```

7. Construire l'APK avec l'URL Render :

```powershell
cd C:\Users\gjabe\gymflow\mobile_app
flutter build apk --release --dart-define=API_BASE_URL=https://gymflow-api-vitg.onrender.com/api/v1
```

L'APK est généré dans `mobile_app/build/app/outputs/flutter-apk/app-release.apk`.

8. Installer l'APK, créer le premier ADMIN, puis créer les comptes du personnel.

### 6.3 Variables d'environnement

| Variable | Rôle | Exemple |
|---|---|---|
| `NODE_ENV` | Mode d'exécution | `production` |
| `PORT` | Port d'écoute | fourni par Render |
| `DATABASE_URL` | Connexion PostgreSQL | fournie par Render |
| `DB_SSL` | Active SSL | `true` |
| `JWT_SECRET` | Clé de signature JWT | généré par Render |
| `JWT_EXPIRES_IN` | Durée du jeton | `12h` |
| `CORS_ORIGIN` | Origines autorisées | `*` |

### 6.4 Mise à jour

Un push sur `main` déclenche le redéploiement du service relié au dépôt. Sinon, utiliser **Manual Deploy > Deploy latest commit** dans le tableau de bord.

Après chaque mise à jour :

1. vérifier `/sante` ;
2. vérifier que la version de l'API est toujours `1.0.0` ;
3. relancer les tests localement ;
4. reconstruire l'APK si le code mobile a changé.

### 6.5 Base de données sur Render

- `db:schema` recrée toutes les tables : opération destructive.
- `db:seed` remet la base à zéro, sans créer de compte.
- Après une remise à zéro, le prochain lancement de l'application propose de créer le premier ADMIN.
- Ne jamais lancer `npm.cmd run test:api` contre la production : la suite crée des comptes et des données de test, et tente d'initialiser l'ADMIN si la base est vide.

### 6.6 Dépannage

| Symptôme | Cause probable | Solution |
|---|---|---|
| `/sante` renvoie 503 | Base inaccessible ou `DATABASE_URL` incorrecte | Vérifier l'URL interne Render et les logs |
| L'API ne démarre pas en production | `JWT_SECRET` absent | Ajouter la variable dans Render |
| `429` sur la connexion | Limite de 30 requêtes / 15 min atteinte | Attendre ou redémarrer le service |
| Première requête très lente | Réveil du plan gratuit | Attendre, le timeout mobile est de 60 s |
| Erreur SSL PostgreSQL | `DB_SSL` mal configuré | Mettre `DB_SSL=true` |
| APK pointe vers la mauvaise API | URL compilée dans `--dart-define` | Reconstruire l'APK avec la bonne URL |

## 7. Tests et qualité

### 7.1 Suite API

```powershell
cd backend
npm.cmd run test:api
```

Résultat attendu : **92 vérifications réussies (100 %)**.

La suite couvre :

- la santé du service et la connexion à la base ;
- l'initialisation du premier ADMIN et le refus `409` ensuite ;
- la connexion, les rôles et les refus `401/403` ;
- les formules : CRUD ADMIN, lecture réception/membre, création interdite à la réception ;
- les membres : création par la réception, lecture, modification et suppression réservées à l'ADMIN ;
- les abonnements : souscription et renouvellement par la réception, annulation et suppression réservées à l'ADMIN ;
- le contrôle d'accès : matricule, QR code, badge inconnu, membre expiré, suspendu ou sans abonnement ;
- les alertes, le tableau de bord et l'espace membre ;
- les comptes utilisateurs et les contraintes d'intégrité.

Sans PostgreSQL local, un harnais hors dépôt démarre une base éphémère et l'API sur le port 5055 : `%TEMP%\opencode\gymflow-pg\run-tests.js`.

### 7.2 Mobile

```powershell
cd mobile_app
flutter analyze --no-pub
flutter test --no-pub
```

L'analyse statique doit être sans erreur et les tests au vert. La collection `backend/api-test/requests.http` permet de rejouer les scénarios manuellement avec l'extension REST Client.

## 8. Scénario de démonstration pour l'examen

Durée indicative : 15 à 20 minutes.

1. **Présenter l'architecture** : mobile Flutter, API Express, PostgreSQL, Render.
2. **Repartir d'une base propre** (local ou environnement de démonstration) : `db:schema`, `db:seed`.
3. **Premier lancement** : créer l'ADMIN, montrer que l'initialisation n'est plus proposée.
4. **ADMIN** : créer une formule mensuelle à 25 USD, puis un compte RECEPTIONNISTE.
5. **Se déconnecter et se reconnecter en réception** : montrer les trois onglets et l'absence des modules de gestion.
6. **Créer un client** depuis l'onglet Membres : photo, matricule généré, carte PDF recto/verso sans encart de conseils.
7. **Souscrire un abonnement** : choisir la formule, le mode de paiement et le montant.
8. **Scanner le badge** : montrer l'accès autorisé et le passage journalisé.
9. **Tenter une action interdite** : la réception ne peut pas modifier un membre, créer une formule ou annuler un abonnement. Montrer le `403` avec `requests.http` ou expliquer le contrôle côté API.
10. **ADMIN** : suspendre le membre, rescanner pour montrer le refus « Compte suspendu », consulter l'historique et les alertes.
11. **Sécurité** : expliquer le hachage bcrypt, le JWT, la relecture en base, les rôles, Zod, les requêtes paramétrées, Helmet et le rate limiting.
12. **Déploiement** : montrer `render.yaml`, `/sante`, la variable `JWT_SECRET` et la construction de l'APK avec l'URL Render.

## 9. Limites et pistes d'amélioration

- Ajouter un rafraîchissement de jeton ou une révocation explicite des sessions.
- Remplacer la limitation de débit en mémoire par un stockage partagé (Redis) si plusieurs instances.
- Stocker les photos dans un service objet plutôt qu'en base64.
- Ajouter une signature de release Android et un pipeline de publication.
- Ajouter des tests d'interface mobile automatisés.
- Prévoir un système de migrations pour les évolutions de schéma.
- Ajouter une exportation CSV des membres et des abonnements.
- Envisager un mode hors ligne pour le scanner de la réception.

## 10. Commandes utiles

```powershell
# Backend
cd C:\Users\gjabe\gymflow\backend
Copy-Item .env.example .env
npm.cmd install
npm.cmd start
npm.cmd run dev
npm.cmd run db:schema
npm.cmd run db:seed
npm.cmd run test:api

# Mobile
cd C:\Users\gjabe\gymflow\mobile_app
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --release --dart-define=API_BASE_URL=https://gymflow-api-vitg.onrender.com/api/v1
```

## 11. Conclusion

GOGYM couvre le cycle complet d'une salle de sport : inscription, formules, abonnements, contrôle d'accès, alertes et pilotage. La séparation des rôles protège les opérations sensibles tout en donnant à la réception les moyens d'accueillir un client et de l'abonner. L'API est déployée sur Render, la base est PostgreSQL et l'application Android est distribuée sous forme d'APK. La suite de 92 vérifications et l'analyse Flutter constituent la preuve de fonctionnement à présenter à l'examen.
