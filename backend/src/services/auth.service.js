// Couche métier : authentification et comptes
const bcrypt = require('bcryptjs');
const { query } = require('../config/db');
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

async function inscrire({ nomComplet, email, motDePasse }) {
  const existant = await query('SELECT 1 FROM users WHERE LOWER(email) = LOWER($1)', [email]);
  if (existant.rowCount > 0) {
    throw ApiError.conflict('Un compte existe déjà avec cette adresse email.');
  }

  const hash = await bcrypt.hash(motDePasse, ROUNDS_BCRYPT);
  const insertion = await query(
    `INSERT INTO users (nom_complet, email, mot_de_passe_hash, role, actif)
     VALUES ($1, LOWER($2), $3, 'MEMBRE', TRUE)
     RETURNING *`,
    [nomComplet, email, hash],
  );

  const utilisateur = insertion.rows[0];

  // Rattachement à une fiche membre créée par l'accueil avec le même email
  await query(
    `UPDATE membres m
        SET user_id = $1
      WHERE m.id = (
        SELECT id FROM membres
         WHERE user_id IS NULL
           AND email IS NOT NULL
           AND LOWER(email) = LOWER($2)
         ORDER BY cree_le DESC
         LIMIT 1
      )`,
    [utilisateur.id, email],
  );

  const membre = await trouverParUtilisateur(utilisateur.id);
  const token = signerToken(utilisateur);

  return {
    token,
    utilisateur: mapperUtilisateur(utilisateur),
    membre,
  };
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

module.exports = { connecter, inscrire, profil };
