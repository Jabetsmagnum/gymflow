// Couche métier : gestion des comptes du personnel et des membres (ADMIN)
const bcrypt = require('bcryptjs');
const { query } = require('../config/db');
const ApiError = require('../utils/ApiError');
const { mapperUtilisateur } = require('../utils/mappers');
const { extrairePagination, metaPagination } = require('../utils/pagination');

const ROUNDS_BCRYPT = 10;

async function compterAdminsActifs() {
  const resultat = await query(
    "SELECT COUNT(*)::int AS total FROM users WHERE role = 'ADMIN' AND actif = TRUE",
  );
  return Number(resultat.rows[0].total);
}

async function lister(filtres = {}) {
  const { page, limite, offset } = extrairePagination(filtres);
  const conditions = [];
  const parametres = [];
  let index = 1;

  if (filtres.search) {
    parametres.push(`%${filtres.search}%`);
    conditions.push(`(nom_complet ILIKE $${index} OR email ILIKE $${index})`);
    index += 1;
  }
  if (filtres.role) {
    parametres.push(filtres.role);
    conditions.push(`role = $${index}`);
    index += 1;
  }
  if (filtres.actif !== undefined) {
    parametres.push(filtres.actif);
    conditions.push(`actif = $${index}`);
    index += 1;
  }

  const clauseWhere = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
  parametres.push(limite, offset);

  const resultat = await query(
    `SELECT id, nom_complet, email, role, actif, cree_le,
            COUNT(*) OVER() AS total
       FROM users
       ${clauseWhere}
      ORDER BY cree_le DESC
      LIMIT $${index} OFFSET $${index + 1}`,
    parametres,
  );

  const total = resultat.rowCount > 0 ? Number(resultat.rows[0].total) : 0;
  return {
    donnees: resultat.rows.map(mapperUtilisateur),
    pagination: metaPagination(total, page, limite),
  };
}

async function creer({ nomComplet, email, motDePasse, role }) {
  const existant = await query('SELECT 1 FROM users WHERE LOWER(email) = LOWER($1)', [email]);
  if (existant.rowCount > 0) {
    throw ApiError.conflict('Un compte existe déjà avec cette adresse email.');
  }

  const hash = await bcrypt.hash(motDePasse, ROUNDS_BCRYPT);
  const insertion = await query(
    `INSERT INTO users (nom_complet, email, mot_de_passe_hash, role, actif)
     VALUES ($1, LOWER($2), $3, $4, TRUE)
     RETURNING id, nom_complet, email, role, actif, cree_le`,
    [nomComplet, email, hash, role],
  );

  // Un compte MEMBRE créé par l'admin est rattaché à la fiche correspondante
  if (role === 'MEMBRE') {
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
      [insertion.rows[0].id, email],
    );
  }

  return mapperUtilisateur(insertion.rows[0]);
}

async function modifier(id, donnees, utilisateurConnecteId) {
  const cible = await query('SELECT id, role, actif FROM users WHERE id = $1', [id]);
  if (cible.rowCount === 0) {
    throw ApiError.notFound('Utilisateur introuvable.');
  }
  const utilisateurCible = cible.rows[0];

  if (id === utilisateurConnecteId) {
    if (donnees.actif === false) {
      throw ApiError.badRequest('Vous ne pouvez pas désactiver votre propre compte.');
    }
    if (donnees.role && donnees.role !== 'ADMIN') {
      throw ApiError.badRequest('Vous ne pouvez pas retirer votre propre rôle administrateur.');
    }
  }

  const retirerAdmin =
    utilisateurCible.role === 'ADMIN' &&
    ((donnees.role && donnees.role !== 'ADMIN') || donnees.actif === false);

  if (retirerAdmin && (await compterAdminsActifs()) <= 1) {
    throw ApiError.badRequest(
      'Impossible de retirer le dernier administrateur actif de la plateforme.',
    );
  }

  const champs = [];
  const parametres = [];
  const ajouter = (colonne, valeur) => {
    parametres.push(valeur);
    champs.push(`${colonne} = $${parametres.length}`);
  };

  if (donnees.nomComplet !== undefined) ajouter('nom_complet', donnees.nomComplet);
  if (donnees.email !== undefined) ajouter('email', donnees.email.toLowerCase());
  if (donnees.role !== undefined) ajouter('role', donnees.role);
  if (donnees.actif !== undefined) ajouter('actif', donnees.actif);

  if (champs.length === 0) {
    throw ApiError.badRequest('Aucune donnée à modifier.');
  }

  parametres.push(id);
  const resultat = await query(
    `UPDATE users SET ${champs.join(', ')} WHERE id = $${parametres.length}
     RETURNING id, nom_complet, email, role, actif, cree_le`,
    parametres,
  );

  return mapperUtilisateur(resultat.rows[0]);
}

async function supprimer(id, utilisateurConnecteId) {
  if (id === utilisateurConnecteId) {
    throw ApiError.badRequest('Vous ne pouvez pas supprimer votre propre compte.');
  }

  const cible = await query('SELECT id, role, actif FROM users WHERE id = $1', [id]);
  if (cible.rowCount === 0) {
    throw ApiError.notFound('Utilisateur introuvable.');
  }

  if (cible.rows[0].role === 'ADMIN' && cible.rows[0].actif) {
    if ((await compterAdminsActifs()) <= 1) {
      throw ApiError.badRequest('Impossible de supprimer le dernier administrateur actif.');
    }
  }

  // Suppression logique : les abonnements et passages restent traçables
  await query('UPDATE users SET actif = FALSE WHERE id = $1', [id]);
  return { id, message: 'Compte désactivé avec succès.' };
}

module.exports = { lister, creer, modifier, supprimer };
