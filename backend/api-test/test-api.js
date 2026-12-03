#!/usr/bin/env node
/**
 * =====================================================================
 * GOGYM - Tests automatisés de l'API REST
 * ---------------------------------------------------------------------
 * Prérequis : le serveur doit être démarré et la base initialisée avec
 * seed.sql (compte administrateur uniquement).
 * La suite crée elle-même ses comptes, formules, membres et abonnements.
 *   npm run test:api
 *   API_URL=https://mon-api.onrender.com/api/v1 npm run test:api
 * =====================================================================
 */

const BASE_URL = (process.env.API_URL || 'http://localhost:5000/api/v1').replace(/\/$/, '');
const RACINE_URL = BASE_URL.replace(/\/api\/v1$/, '');

const couleurs = {
  vert: (texte) => `\x1b[32m${texte}\x1b[0m`,
  rouge: (texte) => `\x1b[31m${texte}\x1b[0m`,
  jaune: (texte) => `\x1b[33m${texte}\x1b[0m`,
  cyan: (texte) => `\x1b[36m${texte}\x1b[0m`,
  gris: (texte) => `\x1b[90m${texte}\x1b[0m`,
  gras: (texte) => `\x1b[1m${texte}\x1b[0m`,
};

let totalVerifications = 0;
let totalReussies = 0;
const echecs = [];

function verifier(condition, libelle, details = '') {
  totalVerifications += 1;
  if (condition) {
    totalReussies += 1;
    console.log(`  ${couleurs.vert('✓')} ${libelle}`);
  } else {
    echecs.push({ libelle, details });
    console.log(`  ${couleurs.rouge('✗')} ${libelle}`);
    if (details) console.log(`      ${couleurs.gris(String(details).slice(0, 500))}`);
  }
}

function section(titre) {
  console.log(`\n${couleurs.cyan('▸')} ${couleurs.gras(titre)}`);
}

function aujourdhui() {
  return new Date().toISOString().slice(0, 10);
}

function ajouterJours(dateIso, jours) {
  const date = new Date(`${dateIso}T00:00:00Z`);
  date.setUTCDate(date.getUTCDate() + jours);
  return date.toISOString().slice(0, 10);
}

async function api(methode, chemin, options = {}) {
  const { corps, token, statutAttendu } = options;
  const entetes = { Accept: 'application/json' };
  if (corps !== undefined) entetes['Content-Type'] = 'application/json';
  if (token) entetes.Authorization = `Bearer ${token}`;

  let reponse;
  try {
    const url = chemin.startsWith('http') ? chemin : `${BASE_URL}${chemin}`;
    reponse = await fetch(url, {
      method: methode,
      headers: entetes,
      body: corps !== undefined ? JSON.stringify(corps) : undefined,
      signal: AbortSignal.timeout(60000),
    });
  } catch (erreur) {
    throw new Error(
      `Impossible de joindre ${BASE_URL}${chemin}.\n` +
        `Le serveur est-il démarré ? (npm start)\nDétail : ${erreur.message}`,
    );
  }

  let donnees = null;
  const texte = await reponse.text();
  if (texte) {
    try {
      donnees = JSON.parse(texte);
    } catch {
      donnees = { brut: texte };
    }
  }

  if (statutAttendu !== undefined && reponse.status !== statutAttendu) {
    verifier(
      false,
      `${methode} ${chemin} doit répondre ${statutAttendu}`,
      `Reçu ${reponse.status} : ${JSON.stringify(donnees)}`,
    );
  }

  return { statut: reponse.status, donnees };
}

const contexte = {
  admin: null,
  reception: null,
  membre: null,
  compteReception: null,
  compteMembre: null,
  planEspace: null,
  membreEspace: null,
  membreExpire: null,
  membreSuspendu: null,
  membreSansAbonnement: null,
  nouveauMembre: null,
  planTest: null,
  abonnementTest: null,
  utilisateurTest: null,
};

async function connexion(email, motDePasse, libelle) {
  const reponse = await api('POST', '/auth/login', {
    corps: { email, motDePasse },
    statutAttendu: 200,
  });
  verifier(
    reponse.statut === 200 && Boolean(reponse.donnees?.donnees?.token),
    `${libelle} : connexion réussie`,
    JSON.stringify(reponse.donnees),
  );
  return reponse.donnees?.donnees || null;
}

async function executerTests() {
  console.log(couleurs.gras('\n══════════════════════════════════════════════════════'));
  console.log(couleurs.gras('  GOGYM - TESTS COMPLETS DE L’API REST'));
  console.log(couleurs.gras('══════════════════════════════════════════════════════'));
  console.log(couleurs.gris(`  Cible : ${BASE_URL}`));
  console.log(couleurs.gris(`  Date  : ${new Date().toLocaleString('fr-FR')}`));

  // -------------------------------------------------------------------
  section('0. Santé du service');
  // -------------------------------------------------------------------
  const sante = await api('GET', `${RACINE_URL}/sante`, {
    statutAttendu: 200,
  });
  verifier(sante.statut === 200 && sante.donnees?.succes === true, 'La sonde /sante répond');
  verifier(
    sante.donnees?.baseDeDonnees === 'connectée',
    'La base de données est connectée',
  );

  // -------------------------------------------------------------------
  section('1. Authentification et contrôle des rôles');
  // -------------------------------------------------------------------
  const suffixe = Date.now();
  const emailReception = `reception.${suffixe}@gymflow.test`;
  const emailMembre = `membre.${suffixe}@gymflow.test`;

  const emailAdmin = 'admin@gymflow.cm';
  const motDePasseAdmin = 'Passer@123';

  // Premier lancement : la base ne contient aucun compte. La suite crée
  // elle-même l'administrateur via l'endpoint public d'initialisation.
  const etatInitial = await api('GET', '/auth/initialisation', {
    statutAttendu: 200,
  });
  verifier(
    typeof etatInitial.donnees?.donnees?.requise === 'boolean',
    "GET /auth/initialisation indique si la configuration est requise",
    JSON.stringify(etatInitial.donnees),
  );

  if (etatInitial.donnees?.donnees?.requise === true) {
    const creationAdmin = await api('POST', '/auth/initialisation', {
      corps: {
        nomComplet: 'Administrateur Test',
        email: emailAdmin,
        motDePasse: motDePasseAdmin,
      },
      statutAttendu: 201,
    });
    verifier(
      creationAdmin.donnees?.donnees?.utilisateur?.role === 'ADMIN' &&
        Boolean(creationAdmin.donnees?.donnees?.token),
      "L'initialisation crée le premier compte ADMIN",
      JSON.stringify(creationAdmin.donnees),
    );
    contexte.admin = creationAdmin.donnees?.donnees || null;
  } else {
    contexte.admin = await connexion(emailAdmin, motDePasseAdmin, 'ADMIN');
  }

  if (!contexte.admin?.token) {
    throw new Error(
      "Connexion administrateur impossible. Réinitialisez la base de test avec schema.sql puis seed.sql.",
    );
  }

  const etatApres = await api('GET', '/auth/initialisation', {
    statutAttendu: 200,
  });
  verifier(
    etatApres.donnees?.donnees?.requise === false,
    "L'initialisation n'est plus requise après création de l'ADMIN",
  );

  const initialisationRefusee = await api('POST', '/auth/initialisation', {
    corps: {
      nomComplet: 'Second Administrateur',
      email: `second-admin.${suffixe}@gymflow.test`,
      motDePasse: 'Second@12345',
    },
    statutAttendu: 409,
  });
  verifier(
    initialisationRefusee.statut === 409,
    'La création du premier administrateur est refusée une fois configurée',
  );

  // Comptes de test créés par l'ADMIN : la suite ne dépend d'aucune donnée métier du seed.
  const creationReception = await api('POST', '/utilisateurs', {
    token: contexte.admin.token,
    corps: {
      nomComplet: 'Réception Test',
      email: emailReception,
      motDePasse: 'Reception@123',
      role: 'RECEPTIONNISTE',
    },
    statutAttendu: 201,
  });
  contexte.compteReception = creationReception.donnees?.donnees || null;
  contexte.reception = await connexion(emailReception, 'Reception@123', 'RECEPTIONNISTE');

  if (!contexte.reception?.token) {
    throw new Error('Connexion impossible avec le compte RECEPTIONNISTE de test.');
  }

  const creationCompteMembre = await api('POST', '/utilisateurs', {
    token: contexte.admin.token,
    corps: {
      nomComplet: 'Membre Test',
      email: emailMembre,
      motDePasse: 'Membre@123',
      role: 'MEMBRE',
    },
    statutAttendu: 201,
  });
  contexte.compteMembre = creationCompteMembre.donnees?.donnees || null;
  contexte.membre = await connexion(emailMembre, 'Membre@123', 'MEMBRE');

  if (!contexte.membre?.token) {
    throw new Error('Connexion impossible avec le compte MEMBRE de test.');
  }

  const espaceSansFiche = await api('GET', '/membres/moi/espace', {
    token: contexte.membre.token,
    statutAttendu: 404,
  });
  verifier(
    espaceSansFiche.statut === 404,
    "Un compte MEMBRE sans fiche membre obtient 404 sur son espace",
  );

  // Fixtures métier utilisées par les scénarios de contrôle d'accès.
  const creationPlanEspace = await api('POST', '/plans', {
    token: contexte.admin.token,
    corps: {
      nom: `Formule Espace ${suffixe}`,
      description: 'Formule créée par la suite de tests.',
      dureeJours: 30,
      prix: 20,
      accesIllimite: true,
    },
    statutAttendu: 201,
  });
  contexte.planEspace = creationPlanEspace.donnees?.donnees || null;

  const creerFiche = async (nom, prenom, email, telephone) => {
    const reponse = await api('POST', '/membres', {
      token: contexte.admin.token,
      corps: { nom, prenom, telephone, email },
      statutAttendu: 201,
    });
    return reponse.donnees?.donnees?.membre || null;
  };

  const baseTelephone = `69${String(suffixe).slice(-7)}`;
  contexte.membreEspace = await creerFiche(
    'Espace',
    'Membre',
    emailMembre,
    `${baseTelephone}0`,
  );
  contexte.membreExpire = await creerFiche(
    'Expiré',
    'Membre',
    `expire.${suffixe}@gymflow.test`,
    `${baseTelephone}1`,
  );
  contexte.membreSuspendu = await creerFiche(
    'Suspendu',
    'Membre',
    `suspendu.${suffixe}@gymflow.test`,
    `${baseTelephone}2`,
  );
  contexte.membreSansAbonnement = await creerFiche(
    'Sans',
    'Abonnement',
    `sans-abonnement.${suffixe}@gymflow.test`,
    `${baseTelephone}3`,
  );

  await api('POST', '/abonnements', {
    token: contexte.admin.token,
    corps: {
      membreId: contexte.membreEspace?.id,
      planId: contexte.planEspace?.id,
      modePaiement: 'ESPECES',
    },
    statutAttendu: 201,
  });

  await api('POST', '/abonnements', {
    token: contexte.admin.token,
    corps: {
      membreId: contexte.membreExpire?.id,
      planId: contexte.planEspace?.id,
      modePaiement: 'ESPECES',
      dateDebut: ajouterJours(aujourdhui(), -60),
    },
    statutAttendu: 201,
  });

  await api('PATCH', `/membres/${contexte.membreSuspendu?.id}/statut`, {
    token: contexte.admin.token,
    corps: { statut: 'SUSPENDU' },
    statutAttendu: 200,
  });

  const mauvaisMotDePasse = await api('POST', '/auth/login', {
    corps: { email: 'admin@gymflow.cm', motDePasse: 'mauvais-secret' },
    statutAttendu: 401,
  });
  verifier(
    mauvaisMotDePasse.statut === 401,
    'Un mot de passe incorrect renvoie 401',
    JSON.stringify(mauvaisMotDePasse.donnees),
  );

  const sansToken = await api('GET', '/membres', { statutAttendu: 401 });
  verifier(sansToken.statut === 401, 'Une route protégée sans jeton renvoie 401');

  const validationInvalide = await api('POST', '/auth/login', {
    corps: { email: 'pas-un-email' },
    statutAttendu: 422,
  });
  verifier(validationInvalide.statut === 422, 'La validation Zod renvoie 422');

  const membreListeInterdite = await api('GET', '/membres', {
    token: contexte.membre.token,
    statutAttendu: 403,
  });
  verifier(membreListeInterdite.statut === 403, 'Un MEMBRE ne peut pas lister les membres');

  const membreDashboardInterdit = await api('GET', '/dashboard/stats', {
    token: contexte.membre.token,
    statutAttendu: 403,
  });
  verifier(
    membreDashboardInterdit.statut === 403,
    'Un MEMBRE ne peut pas accéder aux statistiques',
  );

  const profilAdmin = await api('GET', '/auth/me', {
    token: contexte.admin.token,
    statutAttendu: 200,
  });
  verifier(
    profilAdmin.donnees?.donnees?.utilisateur?.role === 'ADMIN',
    'GET /auth/me renvoie le rôle ADMIN',
  );

  // L'inscription publique a été retirée : seuls les ADMIN créent des comptes.
  const inscriptionSupprimee = await api('POST', '/auth/register', {
    corps: {
      nomComplet: 'Inscription Interdite',
      email: `inscrit.${suffixe}@gymflow.test`,
      motDePasse: 'Test@12345',
    },
    statutAttendu: 404,
  });
  verifier(
    inscriptionSupprimee.statut === 404,
    "L'inscription publique des membres a été supprimée",
  );

  // -------------------------------------------------------------------
  section('2. Formules d’abonnement (CRUD et droits)');
  // -------------------------------------------------------------------
  const plans = await api('GET', '/plans', {
    token: contexte.admin.token,
    statutAttendu: 200,
  });
  const listePlans = plans.donnees?.donnees || [];
  verifier(Array.isArray(listePlans) && listePlans.length >= 1, 'Les formules existantes sont listées');
  const planMensuel = contexte.planEspace;

  const lecturePlansReception = await api('GET', '/plans', {
    token: contexte.reception.token,
    statutAttendu: 200,
  });
  verifier(
    lecturePlansReception.statut === 200 &&
      Array.isArray(lecturePlansReception.donnees?.donnees),
    'Un RECEPTIONNISTE peut consulter les formules (lecture seule)',
  );

  const creationPlanInterdite = await api('POST', '/plans', {
    token: contexte.reception.token,
    corps: {
      nom: 'Formule interdite',
      dureeJours: 30,
      prix: 1000,
      accesIllimite: true,
    },
    statutAttendu: 403,
  });
  verifier(
    creationPlanInterdite.statut === 403,
    'Un RECEPTIONNISTE ne peut pas créer une formule',
  );

  const planInvalide = await api('POST', '/plans', {
    token: contexte.admin.token,
    corps: { nom: 'X', dureeJours: 0, prix: -10 },
    statutAttendu: 422,
  });
  verifier(planInvalide.statut === 422, 'Une formule invalide renvoie 422');

  const nomPlan = `Formule Test ${Date.now()}`;
  const creationPlan = await api('POST', '/plans', {
    token: contexte.admin.token,
    corps: {
      nom: nomPlan,
      description: 'Formule créée par le script de test automatisé.',
      dureeJours: 30,
      prix: 25.5,
      accesIllimite: true,
    },
    statutAttendu: 201,
  });
  contexte.planTest = creationPlan.donnees?.donnees || null;
  verifier(
    creationPlan.statut === 201 && contexte.planTest?.prix === 25.5,
    'ADMIN crée une formule (201)',
    JSON.stringify(creationPlan.donnees),
  );

  const modificationPlan = await api('PUT', `/plans/${contexte.planTest?.id}`, {
    token: contexte.admin.token,
    corps: { prix: 30.75 },
    statutAttendu: 200,
  });
  verifier(
    modificationPlan.donnees?.donnees?.prix === 30.75,
    'ADMIN modifie le prix de la formule',
  );

  const lecturePlan = await api('GET', `/plans/${contexte.planTest?.id}`, {
    token: contexte.membre.token,
    statutAttendu: 200,
  });
  verifier(
    lecturePlan.donnees?.donnees?.nom === nomPlan,
    'Un MEMBRE peut consulter les formules',
  );

  // -------------------------------------------------------------------
  section('3. Membres : CRUD, recherche et filtres');
  // -------------------------------------------------------------------
  const telephone = `69${String(Date.now()).slice(-8)}`;
  // Image PNG 1x1 envoyée comme la galerie mobile : data URI base64.
  const photoTest =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
  const creationMembre = await api('POST', '/membres', {
    token: contexte.reception.token,
    corps: {
      nom: 'Testeur',
      prenom: 'Amina',
      telephone,
      email: `amina.${Date.now()}@gymflow.test`,
      photoUrl: photoTest,
    },
    statutAttendu: 201,
  });
  contexte.nouveauMembre = creationMembre.donnees?.donnees?.membre || null;
  verifier(
    creationMembre.statut === 201 && Boolean(contexte.nouveauMembre?.id),
    'Un RECEPTIONNISTE inscrit un nouveau membre (201)',
    JSON.stringify(creationMembre.donnees),
  );
  verifier(
    contexte.nouveauMembre?.photoUrl === photoTest,
    'La photo de la galerie (data URI) est enregistrée et renvoyée',
  );

  const listeMembresReception = await api('GET', '/membres', {
    token: contexte.reception.token,
    statutAttendu: 200,
  });
  verifier(
    listeMembresReception.statut === 200 &&
      (listeMembresReception.donnees?.donnees || []).some(
        (membre) => membre.id === contexte.nouveauMembre?.id,
      ),
    'Un RECEPTIONNISTE consulte l’annuaire des membres',
  );

  const detailMembreReception = await api(
    'GET',
    `/membres/${contexte.nouveauMembre?.id}`,
    {
      token: contexte.reception.token,
      statutAttendu: 200,
    },
  );
  verifier(
    detailMembreReception.donnees?.donnees?.membre?.id ===
      contexte.nouveauMembre?.id,
    'Un RECEPTIONNISTE consulte la fiche d’un membre',
  );

  const modificationMembreInterdite = await api(
    'PUT',
    `/membres/${contexte.nouveauMembre?.id}`,
    {
      token: contexte.reception.token,
      corps: { telephone: '699000111' },
      statutAttendu: 403,
    },
  );
  verifier(
    modificationMembreInterdite.statut === 403,
    'Un RECEPTIONNISTE ne peut pas modifier une fiche membre',
  );

  const photoInvalide = await api('PUT', `/membres/${contexte.nouveauMembre?.id}`, {
    token: contexte.admin.token,
    corps: { photoUrl: 'ftp://exemple.test/photo.jpg' },
    statutAttendu: 422,
  });
  verifier(
    photoInvalide.statut === 422,
    'Une photo hors galerie ou URL HTTP valide est refusée (422)',
  );
  verifier(
    /^GYM-\d{4}-\d{3}$/.test(contexte.nouveauMembre?.matricule || ''),
    `Le matricule est généré au format GYM-AAAA-XXX (${contexte.nouveauMembre?.matricule})`,
  );
  verifier(
    contexte.nouveauMembre?.statut === 'EXPIRE',
    'Un membre sans abonnement est initialement EXPIRE',
  );
  verifier(
    Boolean(contexte.nouveauMembre?.qrCodeToken),
    'Un jeton QR unique est généré automatiquement',
  );

  const recherche = await api(
    'GET',
    `/membres?search=${encodeURIComponent('testeur')}&statut=EXPIRE`,
    { token: contexte.admin.token, statutAttendu: 200 },
  );
  verifier(
    (recherche.donnees?.donnees || []).some((membre) => membre.id === contexte.nouveauMembre?.id),
    'La recherche insensible à la casse et le filtre EXPIRE fonctionnent',
  );

  const modificationMembre = await api('PUT', `/membres/${contexte.nouveauMembre?.id}`, {
    token: contexte.admin.token,
    corps: { telephone: '699887766', nom: 'Testeur Modifié' },
    statutAttendu: 200,
  });
  verifier(
    modificationMembre.donnees?.donnees?.membre?.nom === 'Testeur Modifié',
    'ADMIN modifie une fiche membre',
  );

  const dossierMembre = await api('GET', `/membres/${contexte.nouveauMembre?.id}`, {
    token: contexte.admin.token,
    statutAttendu: 200,
  });
  verifier(
    Array.isArray(dossierMembre.donnees?.donnees?.abonnements) &&
      Array.isArray(dossierMembre.donnees?.donnees?.accesRecents),
    'La fiche détaillée contient les abonnements et les passages',
  );

  const suppressionInterdite = await api('DELETE', `/membres/${contexte.nouveauMembre?.id}`, {
    token: contexte.reception.token,
    statutAttendu: 403,
  });
  verifier(
    suppressionInterdite.statut === 403,
    'Un RECEPTIONNISTE ne peut pas supprimer un membre',
  );

  const filtreBientot = await api('GET', '/membres?statut=BIENTOT_EXPIRE&limite=100', {
    token: contexte.admin.token,
    statutAttendu: 200,
  });
  verifier(
    (filtreBientot.donnees?.donnees || []).every(
      (membre) => membre.statut === 'ACTIF' && membre.abonnementActuel?.joursRestants <= 7,
    ),
    'Le filtre BIENTOT_EXPIRE ne renvoie que les abonnements à moins de 7 jours',
  );

  const filtrePlan = await api('GET', `/membres?plan_id=${planMensuel?.id}&limite=100`, {
    token: contexte.admin.token,
    statutAttendu: 200,
  });
  verifier(
    (filtrePlan.donnees?.donnees || []).every(
      (membre) => membre.abonnementActuel?.planId === planMensuel?.id,
    ),
    'Le filtre par formule (plan_id) fonctionne',
  );

  const filtreInvalide = await api('GET', '/membres?statut=INCONNU', {
    token: contexte.admin.token,
    statutAttendu: 422,
  });
  verifier(filtreInvalide.statut === 422, 'Un filtre de statut invalide renvoie 422');

  const paginationInvalide = await api('GET', '/membres?page=0', {
    token: contexte.admin.token,
    statutAttendu: 422,
  });
  verifier(
    paginationInvalide.statut === 422 &&
      /trop petite/i.test(paginationInvalide.donnees?.erreurs?.[0]?.message || ''),
    'Les messages de validation Zod sont traduits en français',
    JSON.stringify(paginationInvalide.donnees),
  );

  // -------------------------------------------------------------------
  section('4. Abonnements, renouvellement et calcul des dates');
  // -------------------------------------------------------------------
  const creationAbonnement = await api('POST', '/abonnements', {
    token: contexte.reception.token,
    corps: {
      membreId: contexte.nouveauMembre?.id,
      planId: contexte.planTest?.id,
      modePaiement: 'MOBILE_MONEY',
      montantPaye: 30.75,
    },
    statutAttendu: 201,
  });
  contexte.abonnementTest = creationAbonnement.donnees?.donnees || null;
  verifier(
    creationAbonnement.statut === 201 && Boolean(contexte.abonnementTest?.id),
    'Un RECEPTIONNISTE souscrit un abonnement (201)',
    JSON.stringify(creationAbonnement.donnees),
  );

  const listeAbonnementsRefusee = await api('GET', '/abonnements', {
    token: contexte.reception.token,
    statutAttendu: 403,
  });
  verifier(
    listeAbonnementsRefusee.statut === 403,
    'Un RECEPTIONNISTE ne peut pas consulter les abonnements',
  );

  const suppressionAbonnementInterdite = await api(
    'DELETE',
    `/abonnements/${contexte.abonnementTest?.id}`,
    { token: contexte.reception.token, statutAttendu: 403 },
  );
  verifier(
    suppressionAbonnementInterdite.statut === 403,
    'Un RECEPTIONNISTE ne peut pas supprimer un abonnement',
  );

  const dateAttendue = ajouterJours(contexte.abonnementTest?.dateDebut, 30);
  verifier(
    contexte.abonnementTest?.dateFin === dateAttendue,
    `date_fin = date_debut + 30 jours (${dateAttendue})`,
    `Reçu ${contexte.abonnementTest?.dateFin}`,
  );
  verifier(
    contexte.abonnementTest?.statut === 'EN_COURS',
    "L'abonnement est enregistré avec le statut EN_COURS",
  );
  verifier(
    contexte.abonnementTest?.montantPaye === 30.75,
    'Le montant réellement payé est conservé',
  );

  const membreApresAbonnement = await api('GET', `/membres/${contexte.nouveauMembre?.id}`, {
    token: contexte.admin.token,
    statutAttendu: 200,
  });
  verifier(
    membreApresAbonnement.donnees?.donnees?.membre?.statut === 'ACTIF',
    'Le statut du membre passe automatiquement à ACTIF',
  );

  const doubleSouscription = await api('POST', '/abonnements', {
    token: contexte.admin.token,
    corps: {
      membreId: contexte.nouveauMembre?.id,
      planId: contexte.planTest?.id,
      modePaiement: 'ESPECES',
    },
    statutAttendu: 409,
  });
  verifier(
    doubleSouscription.statut === 409,
    'Une deuxième souscription active est refusée (409)',
  );

  const renouvellement = await api(
    'POST',
    `/abonnements/${contexte.abonnementTest?.id}/renouveler`,
    {
      token: contexte.reception.token,
      corps: { planId: contexte.planTest?.id, modePaiement: 'ESPECES', montantPaye: 30.75 },
      statutAttendu: 201,
    },
  );
  const abonnementRenouvele = renouvellement.donnees?.donnees;
  verifier(
    renouvellement.statut === 201 &&
      abonnementRenouvele?.dateDebut === ajouterJours(contexte.abonnementTest?.dateFin, 1),
    'Un RECEPTIONNISTE renouvelle un abonnement le lendemain de la date de fin',
    JSON.stringify(renouvellement.donnees),
  );

  const annulationInterdite = await api(
    'PATCH',
    `/abonnements/${contexte.abonnementTest?.id}/annuler`,
    { token: contexte.reception.token, statutAttendu: 403 },
  );
  verifier(
    annulationInterdite.statut === 403,
    'Un RECEPTIONNISTE ne peut pas annuler un abonnement',
  );

  // -------------------------------------------------------------------
  section('5. Contrôle d’accès intelligent');
  // -------------------------------------------------------------------
  const accesMatricule = await api('POST', '/acces/verifier', {
    token: contexte.reception.token,
    corps: { matricule: contexte.nouveauMembre?.matricule },
    statutAttendu: 200,
  });
  verifier(
    accesMatricule.donnees?.donnees?.autorise === true,
    'Accès AUTORISÉ avec un matricule valide',
    JSON.stringify(accesMatricule.donnees),
  );
  verifier(
    Number.isInteger(accesMatricule.donnees?.donnees?.joursRestants),
    'Le nombre de jours restants est renvoyé',
  );

  const accesQr = await api('POST', '/acces/verifier', {
    token: contexte.reception.token,
    corps: { qr_code_token: contexte.nouveauMembre?.qrCodeToken },
    statutAttendu: 200,
  });
  verifier(
    accesQr.donnees?.donnees?.autorise === true,
    'Accès AUTORISÉ avec le QR code (clé qr_code_token)',
  );

  const accesQrCamelCase = await api('POST', '/acces/verifier', {
    token: contexte.reception.token,
    corps: { qrCodeToken: contexte.nouveauMembre?.qrCodeToken },
    statutAttendu: 200,
  });
  verifier(
    accesQrCamelCase.donnees?.donnees?.autorise === true,
    'Accès AUTORISÉ avec le QR code (clé qrCodeToken)',
  );

  const badgeInconnu = await api('POST', '/acces/verifier', {
    token: contexte.reception.token,
    corps: { qr_code_token: '00000000-0000-4000-8000-000000000000' },
    statutAttendu: 200,
  });
  verifier(
    badgeInconnu.donnees?.donnees?.autorise === false &&
      badgeInconnu.donnees?.donnees?.motif === 'Badge invalide',
    'Un badge inconnu est REFUSÉ avec le motif « Badge invalide »',
  );

  const accesExpire = await api('POST', '/acces/verifier', {
    token: contexte.reception.token,
    corps: { matricule: contexte.membreExpire?.matricule },
    statutAttendu: 200,
  });
  verifier(
    accesExpire.donnees?.donnees?.autorise === false &&
      accesExpire.donnees?.donnees?.motif === 'Abonnement expiré',
    'Un abonnement expiré est REFUSÉ avec le motif exact',
    JSON.stringify(accesExpire.donnees),
  );

  const accesSuspendu = await api('POST', '/acces/verifier', {
    token: contexte.reception.token,
    corps: { matricule: contexte.membreSuspendu?.matricule },
    statutAttendu: 200,
  });
  verifier(
    accesSuspendu.donnees?.donnees?.autorise === false &&
      accesSuspendu.donnees?.donnees?.motif === 'Compte suspendu',
    'Un membre suspendu est REFUSÉ avec le motif « Compte suspendu »',
  );

  const accesSansAbonnement = await api('POST', '/acces/verifier', {
    token: contexte.reception.token,
    corps: { matricule: contexte.membreSansAbonnement?.matricule },
    statutAttendu: 200,
  });
  verifier(
    accesSansAbonnement.donnees?.donnees?.autorise === false &&
      accesSansAbonnement.donnees?.donnees?.motif === 'Aucun abonnement actif',
    'Un membre sans abonnement est REFUSÉ avec le motif « Aucun abonnement actif »',
  );

  const accesSansIdentifiant = await api('POST', '/acces/verifier', {
    token: contexte.reception.token,
    corps: {},
    statutAttendu: 422,
  });
  verifier(accesSansIdentifiant.statut === 422, 'Une vérification sans identifiant renvoie 422');

  const historique = await api('GET', '/acces/historique?statut=REFUSE&limite=10', {
    token: contexte.admin.token,
    statutAttendu: 200,
  });
  verifier(
    (historique.donnees?.donnees || []).every((passage) => passage.statutAcces === 'REFUSE'),
    'L’historique des passages est filtrable par statut',
  );

  const historiqueRefuse = await api('GET', '/acces/historique', {
    token: contexte.reception.token,
    statutAttendu: 403,
  });
  verifier(
    historiqueRefuse.statut === 403,
    'Un RECEPTIONNISTE ne peut pas consulter l’historique des passages',
  );

  const historiqueMembre = await api(
    'GET',
    `/acces/historique?membre_id=${contexte.nouveauMembre?.id}`,
    { token: contexte.admin.token, statutAttendu: 200 },
  );
  verifier(
    (historiqueMembre.donnees?.donnees || []).length >= 2,
    'Les passages du membre test sont bien journalisés',
  );

  // -------------------------------------------------------------------
  section('6. Alertes d’expiration');
  // -------------------------------------------------------------------
  const alertes = await api('GET', '/alertes/expirations?jours=7', {
    token: contexte.admin.token,
    statutAttendu: 200,
  });
  const donneesAlertes = alertes.donnees?.donnees;
  verifier(
    Array.isArray(donneesAlertes?.expirentBientot) && Array.isArray(donneesAlertes?.expires),
    'Les deux listes d’alertes sont renvoyées',
  );
  verifier(
    donneesAlertes?.total ===
      (donneesAlertes?.expirentBientot?.length || 0) + (donneesAlertes?.expires?.length || 0),
    'Le total des alertes est cohérent',
  );
  verifier(
    (donneesAlertes?.expirentBientot || []).every(
      (alerte) => alerte.joursRestants >= 0 && alerte.joursRestants <= 7,
    ),
    'Les abonnements « expirent bientôt » ont 0 à 7 jours restants',
  );
  verifier(
    (donneesAlertes?.expires || []).every((alerte) => alerte.joursRestants < 0),
    'Les abonnements expirés ont un décompte négatif',
  );

  const resumeAlertes = await api('GET', '/alertes/resume', {
    token: contexte.admin.token,
    statutAttendu: 200,
  });
  verifier(
    typeof resumeAlertes.donnees?.donnees?.total === 'number',
    'Le résumé des alertes fournit un compteur',
  );

  const alertesRefusees = await api('GET', '/alertes/resume', {
    token: contexte.reception.token,
    statutAttendu: 403,
  });
  verifier(
    alertesRefusees.statut === 403,
    'Un RECEPTIONNISTE ne peut pas consulter les alertes',
  );

  const alertesMembre = await api('GET', '/alertes/expirations', {
    token: contexte.membre.token,
    statutAttendu: 403,
  });
  verifier(alertesMembre.statut === 403, 'Un MEMBRE ne peut pas consulter les alertes');

  // -------------------------------------------------------------------
  section('7. Tableau de bord et statistiques');
  // -------------------------------------------------------------------
  const stats = await api('GET', '/dashboard/stats', {
    token: contexte.admin.token,
    statutAttendu: 200,
  });
  const donneesStats = stats.donnees?.donnees;
  verifier(
    typeof donneesStats?.kpis?.revenusMois === 'number' &&
      donneesStats?.kpis?.membresTotal >= 1,
    'Les KPI financiers et le nombre de membres sont calculés',
    JSON.stringify(donneesStats?.kpis),
  );
  verifier(
    donneesStats?.evolutionRevenus?.length === 6,
    'L’évolution des revenus couvre les 6 derniers mois',
  );
  verifier(
    donneesStats?.repartitionStatuts?.length === 3,
    'La répartition ACTIF / EXPIRE / SUSPENDU est complète',
  );
  verifier(
    Array.isArray(donneesStats?.dernieresEntrees),
    'Les dernières entrées sont incluses dans le tableau de bord',
  );

  const rapportRefuse = await api('GET', '/dashboard/rapport', {
    token: contexte.reception.token,
    statutAttendu: 403,
  });
  verifier(rapportRefuse.statut === 403, 'Le rapport global est réservé à l’ADMIN');

  const statsRefusees = await api('GET', '/dashboard/stats', {
    token: contexte.reception.token,
    statutAttendu: 403,
  });
  verifier(
    statsRefusees.statut === 403,
    'Un RECEPTIONNISTE ne peut pas consulter les statistiques',
  );

  const rapportAdmin = await api('GET', '/dashboard/rapport', {
    token: contexte.admin.token,
    statutAttendu: 200,
  });
  verifier(
    Array.isArray(rapportAdmin.donnees?.donnees?.membres) &&
      Array.isArray(rapportAdmin.donnees?.donnees?.plans),
    'L’ADMIN télécharge les données du rapport global',
  );

  // -------------------------------------------------------------------
  section('8. Espace personnel du membre');
  // -------------------------------------------------------------------
  const espace = await api('GET', '/membres/moi/espace', {
    token: contexte.membre.token,
    statutAttendu: 200,
  });
  verifier(
    espace.donnees?.donnees?.membre?.matricule === contexte.membreEspace?.matricule,
    'Le membre accède uniquement à sa propre fiche',
    JSON.stringify(espace.donnees?.donnees?.membre?.matricule),
  );
  verifier(
    Boolean(espace.donnees?.donnees?.membre?.qrCodeToken),
    'Le QR code personnel est disponible pour le badge mobile',
  );
  verifier(
    Array.isArray(espace.donnees?.donnees?.accesRecents) &&
      typeof espace.donnees?.donnees?.statistiques?.totalPassages === 'number',
    'L’historique et les statistiques personnelles sont fournis',
  );

  const mesPassages = await api('GET', '/membres/moi/acces?limite=5', {
    token: contexte.membre.token,
    statutAttendu: 200,
  });
  verifier(
    (mesPassages.donnees?.donnees?.passages || []).length <= 5,
    'Le membre consulte son historique de passages',
  );

  const verificationMembre = await api('POST', '/acces/verifier', {
    token: contexte.membre.token,
    corps: { matricule: contexte.membreEspace?.matricule },
    statutAttendu: 403,
  });
  verifier(
    verificationMembre.statut === 403,
    'Un MEMBRE ne peut pas utiliser le scanner de contrôle d’accès',
  );

  // -------------------------------------------------------------------
  section('9. Gestion des comptes utilisateurs (ADMIN)');
  // -------------------------------------------------------------------
  const emailUtilisateur = `test.reception.${Date.now()}@gymflow.test`;
  const creationUtilisateur = await api('POST', '/utilisateurs', {
    token: contexte.admin.token,
    corps: {
      nomComplet: 'Réception Test',
      email: emailUtilisateur,
      motDePasse: 'Reception@123',
      role: 'RECEPTIONNISTE',
    },
    statutAttendu: 201,
  });
  contexte.utilisateurTest = creationUtilisateur.donnees?.donnees || null;
  verifier(
    creationUtilisateur.statut === 201 && contexte.utilisateurTest?.role === 'RECEPTIONNISTE',
    'ADMIN crée un compte RECEPTIONNISTE',
    JSON.stringify(creationUtilisateur.donnees),
  );

  const connexionUtilisateur = await api('POST', '/auth/login', {
    corps: { email: emailUtilisateur, motDePasse: 'Reception@123' },
    statutAttendu: 200,
  });
  verifier(
    connexionUtilisateur.statut === 200,
    'Le nouveau compte peut se connecter immédiatement',
  );

  const desactivation = await api('PUT', `/utilisateurs/${contexte.utilisateurTest?.id}`, {
    token: contexte.admin.token,
    corps: { actif: false },
    statutAttendu: 200,
  });
  verifier(
    desactivation.donnees?.donnees?.actif === false,
    'ADMIN désactive un compte utilisateur',
  );

  const connexionDesactivee = await api('POST', '/auth/login', {
    corps: { email: emailUtilisateur, motDePasse: 'Reception@123' },
    statutAttendu: 403,
  });
  verifier(
    connexionDesactivee.statut === 403,
    'Un compte désactivé ne peut plus se connecter (403)',
  );

  const autoDesactivation = await api('PUT', `/utilisateurs/${contexte.admin.utilisateur.id}`, {
    token: contexte.admin.token,
    corps: { actif: false },
    statutAttendu: 400,
  });
  verifier(
    autoDesactivation.statut === 400,
    'Un administrateur ne peut pas désactiver son propre compte',
  );

  const utilisateursInterdits = await api('GET', '/utilisateurs', {
    token: contexte.reception.token,
    statutAttendu: 403,
  });
  verifier(
    utilisateursInterdits.statut === 403,
    'La gestion des utilisateurs est réservée à l’ADMIN',
  );

  // -------------------------------------------------------------------
  section('10. Suppressions et contraintes d’intégrité');
  // -------------------------------------------------------------------
  const suppressionPlanUtilise = await api('DELETE', `/plans/${planMensuel?.id}`, {
    token: contexte.admin.token,
    statutAttendu: 409,
  });
  verifier(
    suppressionPlanUtilise.statut === 409,
    'Une formule utilisée par des abonnements ne peut pas être supprimée (409)',
  );

  const suppressionAbonnement = await api(
    'DELETE',
    `/abonnements/${contexte.abonnementTest?.id}`,
    { token: contexte.admin.token, statutAttendu: 200 },
  );
  verifier(
    suppressionAbonnement.statut === 200,
    'ADMIN supprime un abonnement de test',
  );

  const suppressionMembre = await api('DELETE', `/membres/${contexte.nouveauMembre?.id}`, {
    token: contexte.admin.token,
    statutAttendu: 200,
  });
  verifier(
    suppressionMembre.statut === 200,
    'ADMIN supprime le membre de test (cascade des abonnements)',
  );
  contexte.nouveauMembre = null;

  const suppressionPlan = await api('DELETE', `/plans/${contexte.planTest?.id}`, {
    token: contexte.admin.token,
    statutAttendu: 200,
  });
  verifier(suppressionPlan.statut === 200, 'ADMIN supprime la formule de test');
  contexte.planTest = null;

  // -------------------------------------------------------------------
  section('11. Nettoyage des données de test');
  // -------------------------------------------------------------------
  for (const membre of [
    contexte.membreEspace,
    contexte.membreExpire,
    contexte.membreSuspendu,
    contexte.membreSansAbonnement,
  ]) {
    if (membre?.id) {
      await api('DELETE', `/membres/${membre.id}`, {
        token: contexte.admin.token,
        statutAttendu: 200,
      });
    }
  }
  if (contexte.planEspace?.id) {
    await api('DELETE', `/plans/${contexte.planEspace.id}`, {
      token: contexte.admin.token,
      statutAttendu: 200,
    });
  }
  for (const compte of [
    contexte.utilisateurTest,
    contexte.compteMembre,
    contexte.compteReception,
  ]) {
    if (compte?.id) {
      await api('DELETE', `/utilisateurs/${compte.id}`, {
        token: contexte.admin.token,
        statutAttendu: 200,
      });
    }
  }

  // Évite que le nettoyage de secours rejoue des suppressions déjà effectuées.
  contexte.membreEspace = null;
  contexte.membreExpire = null;
  contexte.membreSuspendu = null;
  contexte.membreSansAbonnement = null;
  contexte.planEspace = null;
  contexte.utilisateurTest = null;
  contexte.compteMembre = null;
  contexte.compteReception = null;

  verifier(true, 'Les données de test ont été nettoyées');
}

async function nettoyageSecours() {
  if (!contexte.admin?.token) return;
  try {
    for (const membre of [
      contexte.nouveauMembre,
      contexte.membreEspace,
      contexte.membreExpire,
      contexte.membreSuspendu,
      contexte.membreSansAbonnement,
    ]) {
      if (membre?.id) {
        await api('DELETE', `/membres/${membre.id}`, { token: contexte.admin.token });
      }
    }
    for (const plan of [contexte.planTest, contexte.planEspace]) {
      if (plan?.id) {
        await api('DELETE', `/plans/${plan.id}`, { token: contexte.admin.token });
      }
    }
    for (const compte of [
      contexte.utilisateurTest,
      contexte.compteMembre,
      contexte.compteReception,
    ]) {
      if (compte?.id) {
        await api('DELETE', `/utilisateurs/${compte.id}`, { token: contexte.admin.token });
      }
    }
  } catch {
    // Nettoyage best-effort : on ne masque pas le résultat des tests
  }
}

(async () => {
  try {
    await executerTests();
  } catch (erreur) {
    console.error(`\n${couleurs.rouge('ERREUR FATALE')} ${erreur.message}`);
    echecs.push({ libelle: 'Exécution interrompue', details: erreur.message });
  } finally {
    await nettoyageSecours();
  }

  const pourcentage =
    totalVerifications > 0 ? Math.round((totalReussies / totalVerifications) * 100) : 0;

  console.log(`\n${couleurs.gras('══════════════════════════════════════════════════════')}`);
  console.log(
    `  ${couleurs.gras('RÉSULTAT')} : ${couleurs.vert(`${totalReussies}/${totalVerifications}`)} vérifications réussies (${pourcentage} %)`,
  );
  if (echecs.length > 0) {
    console.log(`  ${couleurs.rouge(`${echecs.length} échec(s)`)} :`);
    for (const echec of echecs) {
      console.log(`   - ${echec.libelle}`);
    }
    process.exitCode = 1;
  } else {
    console.log(`  ${couleurs.vert('Tous les tests sont passés avec succès.')}`);
  }
  console.log(couleurs.gras('══════════════════════════════════════════════════════\n'));
})();
