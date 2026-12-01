// Couche métier : gestion des membres
const { query, transaction } = require('../config/db');
const ApiError = require('../utils/ApiError');
const { genererMatricule } = require('../utils/matricule');
const { extrairePagination, metaPagination } = require('../utils/pagination');
const { mapperMembre, mapperAbonnement, mapperLogAcces } = require('../utils/mappers');
const { synchroniserStatuts } = require('./statut.service');

// Requête de base : membre + dernier abonnement (toutes périodes confondues)
const SELECT_MEMBRE = `
  SELECT m.id, m.user_id, m.matricule, m.nom, m.prenom, m.telephone, m.email,
         m.photo_url, m.qr_code_token, m.statut,
         TO_CHAR(m.date_inscription, 'YYYY-MM-DD') AS date_inscription,
         m.cree_le,
         d.id AS abonnement_id,
         d.plan_id,
         p.nom AS plan_nom,
         p.duree_jours,
         TO_CHAR(d.date_debut, 'YYYY-MM-DD') AS abonnement_date_debut,
         TO_CHAR(d.date_fin, 'YYYY-MM-DD') AS abonnement_date_fin,
         d.statut AS abonnement_statut,
         (d.date_fin - CURRENT_DATE) AS jours_restants
    FROM membres m
    LEFT JOIN LATERAL (
      SELECT a.*
        FROM abonnements a
       WHERE a.membre_id = m.id
         AND a.statut <> 'ANNULE'
       ORDER BY a.date_fin DESC, a.cree_le DESC
       LIMIT 1
    ) d ON TRUE
    LEFT JOIN plans_abonnement p ON p.id = d.plan_id
`;

const SELECT_ABONNEMENT = `
  SELECT a.id, a.membre_id,
         (m.prenom || ' ' || m.nom) AS membre_nom_complet,
         m.matricule AS membre_matricule,
         m.photo_url AS membre_photo_url,
         a.plan_id, p.nom AS plan_nom, p.duree_jours,
         TO_CHAR(a.date_debut, 'YYYY-MM-DD') AS date_debut,
         TO_CHAR(a.date_fin, 'YYYY-MM-DD') AS date_fin,
         a.montant_paye, a.mode_paiement, a.statut,
         a.enregistre_par, u.nom_complet AS enregistre_par_nom, a.cree_le
    FROM abonnements a
    JOIN membres m ON m.id = a.membre_id
    JOIN plans_abonnement p ON p.id = a.plan_id
    LEFT JOIN users u ON u.id = a.enregistre_par
`;

const SELECT_LOG = `
  SELECT l.id, l.membre_id, l.identifiant_tente, l.date_heure_passage,
         l.statut_acces, l.motif_refus,
         (m.prenom || ' ' || m.nom) AS membre_nom_complet,
         m.matricule AS membre_matricule,
         m.photo_url,
         u.nom_complet AS verifie_par_nom
    FROM logs_acces l
    LEFT JOIN membres m ON m.id = l.membre_id
    LEFT JOIN users u ON u.id = l.verifie_par
`;

async function lister(filtres = {}) {
  await synchroniserStatuts();

  const { page, limite, offset } = extrairePagination(filtres);
  const conditions = [];
  const parametres = [];
  let index = 1;

  if (filtres.search) {
    parametres.push(`%${filtres.search}%`);
    conditions.push(`(
      nom ILIKE $${index}
      OR prenom ILIKE $${index}
      OR telephone ILIKE $${index}
      OR matricule ILIKE $${index}
      OR (prenom || ' ' || nom) ILIKE $${index}
      OR (nom || ' ' || prenom) ILIKE $${index}
    )`);
    index += 1;
  }

  if (filtres.statut === 'BIENTOT_EXPIRE') {
    conditions.push(
      `statut = 'ACTIF'
       AND jours_restants IS NOT NULL
       AND jours_restants BETWEEN 0 AND 7`,
    );
  } else if (filtres.statut) {
    parametres.push(filtres.statut);
    conditions.push(`statut = $${index}`);
    index += 1;
  }

  if (filtres.plan_id) {
    parametres.push(filtres.plan_id);
    conditions.push(`plan_id = $${index}`);
    index += 1;
  }

  const clauseWhere = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';

  parametres.push(limite, offset);
  const resultat = await query(
    `WITH base AS (${SELECT_MEMBRE})
     SELECT base.*, COUNT(*) OVER() AS total
       FROM base
       ${clauseWhere}
      ORDER BY cree_le DESC, nom ASC
      LIMIT $${index} OFFSET $${index + 1}`,
    parametres,
  );

  const total = resultat.rowCount > 0 ? Number(resultat.rows[0].total) : 0;

  return {
    donnees: resultat.rows.map(mapperMembre),
    pagination: metaPagination(total, page, limite),
  };
}

async function obtenir(id) {
  await synchroniserStatuts();

  const resultat = await query(`${SELECT_MEMBRE} WHERE m.id = $1`, [id]);
  if (resultat.rowCount === 0) {
    throw ApiError.notFound('Membre introuvable.');
  }

  const abonnements = await query(
    `${SELECT_ABONNEMENT} WHERE a.membre_id = $1 ORDER BY a.cree_le DESC`,
    [id],
  );
  const acces = await query(
    `${SELECT_LOG} WHERE l.membre_id = $1 ORDER BY l.date_heure_passage DESC LIMIT 15`,
    [id],
  );

  return {
    membre: mapperMembre(resultat.rows[0]),
    abonnements: abonnements.rows.map(mapperAbonnement),
    accesRecents: acces.rows.map(mapperLogAcces),
  };
}

async function creer(donnees) {
  const id = await transaction(async (client) => {
    const matricule = await genererMatricule(client);

    const insertion = await client.query(
      `INSERT INTO membres
         (matricule, nom, prenom, telephone, email, photo_url, date_inscription, statut)
       VALUES ($1, $2, $3, $4, $5, $6, COALESCE($7::date, CURRENT_DATE), 'EXPIRE')
       RETURNING id`,
      [
        matricule,
        donnees.nom,
        donnees.prenom,
        donnees.telephone,
        donnees.email || null,
        donnees.photoUrl || null,
        donnees.dateInscription || null,
      ],
    );

    const membreId = insertion.rows[0].id;

    // Association automatique à un compte mobile existant portant le même email
    if (donnees.email) {
      await client.query(
        `UPDATE membres m
            SET user_id = u.id
           FROM users u
          WHERE m.id = $1
            AND m.user_id IS NULL
            AND u.role = 'MEMBRE'
            AND u.actif = TRUE
            AND LOWER(u.email) = LOWER($2)
            AND NOT EXISTS (SELECT 1 FROM membres m2 WHERE m2.user_id = u.id)`,
        [membreId, donnees.email],
      );
    }

    return membreId;
  });

  return obtenir(id);
}

async function modifier(id, donnees) {
  const champs = [];
  const parametres = [];

  const ajouter = (colonne, valeur) => {
    parametres.push(valeur);
    champs.push(`${colonne} = $${parametres.length}`);
  };

  if (donnees.nom !== undefined) ajouter('nom', donnees.nom);
  if (donnees.prenom !== undefined) ajouter('prenom', donnees.prenom);
  if (donnees.telephone !== undefined) ajouter('telephone', donnees.telephone);
  if (donnees.email !== undefined) ajouter('email', donnees.email);
  if (donnees.photoUrl !== undefined) ajouter('photo_url', donnees.photoUrl);

  if (champs.length === 0) {
    throw ApiError.badRequest('Aucune donnée à modifier.');
  }

  parametres.push(id);
  const resultat = await query(
    `UPDATE membres SET ${champs.join(', ')} WHERE id = $${parametres.length} RETURNING id`,
    parametres,
  );

  if (resultat.rowCount === 0) {
    throw ApiError.notFound('Membre introuvable.');
  }

  // Rattachement éventuel à un compte membre si l'email vient d'être renseigné
  if (donnees.email) {
    await query(
      `UPDATE membres m
          SET user_id = u.id
         FROM users u
        WHERE m.id = $1
          AND m.user_id IS NULL
          AND u.role = 'MEMBRE'
          AND u.actif = TRUE
          AND LOWER(u.email) = LOWER($2)
          AND NOT EXISTS (SELECT 1 FROM membres m2 WHERE m2.user_id = u.id)`,
      [id, donnees.email],
    );
  }

  return obtenir(id);
}

async function changerStatut(id, statut) {
  await synchroniserStatuts();

  const membre = await query('SELECT id FROM membres WHERE id = $1', [id]);
  if (membre.rowCount === 0) {
    throw ApiError.notFound('Membre introuvable.');
  }

  if (statut === 'ACTIF') {
    const abonnementValide = await query(
      `SELECT 1
         FROM abonnements
        WHERE membre_id = $1
          AND statut = 'EN_COURS'
          AND date_debut <= CURRENT_DATE
          AND date_fin >= CURRENT_DATE
        LIMIT 1`,
      [id],
    );
    if (abonnementValide.rowCount === 0) {
      throw ApiError.badRequest(
        "Impossible de réactiver ce membre : aucun abonnement en cours. Enregistrez d'abord un renouvellement.",
      );
    }
  }

  await query('UPDATE membres SET statut = $1 WHERE id = $2', [statut, id]);
  return obtenir(id);
}

async function supprimer(id) {
  await transaction(async (client) => {
    const membre = await client.query('SELECT id, user_id FROM membres WHERE id = $1 FOR UPDATE', [
      id,
    ]);
    if (membre.rowCount === 0) {
      throw ApiError.notFound('Membre introuvable.');
    }

    await client.query('DELETE FROM membres WHERE id = $1', [id]);

    // Le compte mobile éventuel est désactivé pour éviter un accès orphelin
    if (membre.rows[0].user_id) {
      await client.query("UPDATE users SET actif = FALSE WHERE id = $1 AND role = 'MEMBRE'", [
        membre.rows[0].user_id,
      ]);
    }
  });

  return { id, message: 'Membre supprimé avec succès.' };
}

async function trouverParUtilisateur(userId) {
  await synchroniserStatuts();
  const resultat = await query(`${SELECT_MEMBRE} WHERE m.user_id = $1`, [userId]);
  return resultat.rowCount > 0 ? mapperMembre(resultat.rows[0]) : null;
}

async function espaceMembre(userId) {
  const membre = await trouverParUtilisateur(userId);
  if (!membre) {
    throw ApiError.notFound(
      "Aucun profil membre n'est associé à ce compte. Contactez l'accueil de la salle.",
    );
  }

  const abonnements = await query(
    `${SELECT_ABONNEMENT} WHERE a.membre_id = $1 ORDER BY a.cree_le DESC`,
    [membre.id],
  );
  const acces = await query(
    `${SELECT_LOG} WHERE l.membre_id = $1 ORDER BY l.date_heure_passage DESC LIMIT 30`,
    [membre.id],
  );
  const statistiques = await query(
    `SELECT
       COUNT(*) FILTER (WHERE statut_acces = 'AUTORISE')::int AS total_passages,
       COUNT(*) FILTER (
         WHERE statut_acces = 'AUTORISE'
           AND date_heure_passage >= date_trunc('month', NOW())
       )::int AS passages_mois
     FROM logs_acces
     WHERE membre_id = $1`,
    [membre.id],
  );

  return {
    membre,
    abonnements: abonnements.rows.map(mapperAbonnement),
    accesRecents: acces.rows.map(mapperLogAcces),
    statistiques: {
      totalPassages: Number(statistiques.rows[0].total_passages),
      passagesMois: Number(statistiques.rows[0].passages_mois),
    },
  };
}

async function accesMembre(userId, limite = 30) {
  const membre = await trouverParUtilisateur(userId);
  if (!membre) {
    throw ApiError.notFound("Aucun profil membre n'est associé à ce compte.");
  }

  const resultat = await query(
    `${SELECT_LOG} WHERE l.membre_id = $1 ORDER BY l.date_heure_passage DESC LIMIT $2`,
    [membre.id, Math.min(100, Math.max(1, limite))],
  );

  return {
    membreId: membre.id,
    passages: resultat.rows.map(mapperLogAcces),
  };
}

async function listerPourRapport() {
  await synchroniserStatuts();
  const resultat = await query(`${SELECT_MEMBRE} ORDER BY nom ASC, prenom ASC LIMIT 1000`);
  return resultat.rows.map(mapperMembre);
}

module.exports = {
  lister,
  obtenir,
  creer,
  modifier,
  changerStatut,
  supprimer,
  trouverParUtilisateur,
  espaceMembre,
  accesMembre,
  listerPourRapport,
  SELECT_MEMBRE,
  SELECT_ABONNEMENT,
  SELECT_LOG,
};
