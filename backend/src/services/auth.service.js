// Couche métier : authentification, initialisation et comptes
const bcrypt = require('bcryptjs');
const { query, transaction } = require('../config/db');
const ApiError = require('../utils/ApiError');
const { signerToken } = require('../utils/jwt');
const { mapperUtilisateur } = require('../utils/mappers');
const { trouverParUtilisateur } = require('./membre.service');

const ROUNDS_BCRYPT = 10;

async function connecter({ email, motDePasse }) {
  const resultat = await query('SELECT * FROM users WHERE LOWER(email) = LOWER($1)', [email]);

  if (resultat.rowCount === 0) {
    throw ApiError.unauthorized('Email ou mot de passe incorrect.');
  }

  const utilisateur = resultat.rows[0];
  const motDePasseValide = await bcrypt.compare(motDePasse, utilisateur.mot_de_passe_hash);

  if (!motDePasseValide) {
    throw ApiError.unauthorized('Email ou mot de passe incorrect.');
  }

  if (!utilisateur.actif) {
    throw ApiError.forbidden(
      "Ce compte a été désactivé. Contactez l'administrateur de la salle.",
    );
  }

  const token = signerToken(utilisateur);
  const membre = await trouverParUtilisateur(utilisateur.id);

  return {
    token,
    utilisateur: mapperUtilisateur(utilisateur),
    membre,
  };
}

/**
 * Indique si l'application doit encore créer son premier administrateur.
 * L'opération est publique, mais ne révèle aucune donnée sensible.
 */
async function etatInitialisation() {
  // On compte tous les comptes ADMIN, même désactivés : l'initialisation ne
  // doit jamais pouvoir être rejouée pour prendre le contrôle de la salle.
  const resultat = await query(
    "SELECT COUNT(*)::int AS total FROM users WHERE role = 'ADMIN'",
  );

  return { requise: Number(resultat.rows[0].total) === 0 };
}

/**
 * Crée le premier compte ADMIN. Une fois qu'un administrateur existe,
 * l'opération est définitivement refusée.
 */
async function initialiser({ nomComplet, email, motDePasse }) {
  const hash = await bcrypt.hash(motDePasse, ROUNDS_BCRYPT);

  return transaction(async (client) => {
    // Empêche deux créations simultanées du premier administrateur.
    await client.query('LOCK TABLE users IN EXCLUSIVE MODE');

    const admin = await client.query(
      "SELECT 1 FROM users WHERE role = 'ADMIN' LIMIT 1",
    );
    if (admin.rowCount > 0) {
      throw ApiError.conflict(
        "L'application est déjà configurée. Connectez-vous avec le compte administrateur existant.",
      );
    }

    const existant = await client.query(
      'SELECT 1 FROM users WHERE LOWER(email) = LOWER($1)',
      [email],
    );
    if (existant.rowCount > 0) {
      throw ApiError.conflict('Un compte existe déjà avec cette adresse email.');
    }

    const insertion = await client.query(
      `INSERT INTO users (nom_complet, email, mot_de_passe_hash, role, actif)
       VALUES ($1, LOWER($2), $3, 'ADMIN', TRUE)
       RETURNING *`,
      [nomComplet, email, hash],
    );

    const utilisateur = insertion.rows[0];
    return {
      token: signerToken(utilisateur),
      utilisateur: mapperUtilisateur(utilisateur),
      membre: null,
    };
  });
}

async function profil(userId) {
  const resultat = await query('SELECT * FROM users WHERE id = $1', [userId]);
  if (resultat.rowCount === 0) {
    throw ApiError.notFound('Utilisateur introuvable.');
  }
  const membre = await trouverParUtilisateur(userId);
  return {
    utilisateur: mapperUtilisateur(resultat.rows[0]),
    membre,
  };
}

module.exports = { connecter, etatInitialisation, initialiser, profil };
