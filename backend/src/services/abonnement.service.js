// Couche métier : souscription, renouvellement et historique des abonnements
const { query, transaction } = require('../config/db');
const ApiError = require('../utils/ApiError');
const { extrairePagination, metaPagination } = require('../utils/pagination');
const { mapperAbonnement } = require('../utils/mappers');
const { synchroniserStatuts } = require('./statut.service');
const { SELECT_ABONNEMENT } = require('./membre.service');

async function obtenir(id) {
  const resultat = await query(`${SELECT_ABONNEMENT} WHERE a.id = $1`, [id]);
  if (resultat.rowCount === 0) {
    throw ApiError.notFound('Abonnement introuvable.');
  }
  return mapperAbonnement(resultat.rows[0]);
}

async function lister(filtres = {}) {
  await synchroniserStatuts();

  const { page, limite, offset } = extrairePagination(filtres);
  const conditions = [];
  const parametres = [];
  let index = 1;

  if (filtres.membre_id) {
    parametres.push(filtres.membre_id);
    conditions.push(`membre_id = $${index}`);
    index += 1;
  }
  if (filtres.plan_id) {
    parametres.push(filtres.plan_id);
    conditions.push(`plan_id = $${index}`);
    index += 1;
  }
  if (filtres.statut) {
    parametres.push(filtres.statut);
    conditions.push(`statut = $${index}`);
    index += 1;
  }

  const clauseWhere = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
  parametres.push(limite, offset);

  const resultat = await query(
    `WITH base AS (${SELECT_ABONNEMENT})
     SELECT base.*, COUNT(*) OVER() AS total
       FROM base
       ${clauseWhere}
      ORDER BY cree_le DESC
      LIMIT $${index} OFFSET $${index + 1}`,
    parametres,
  );

  const total = resultat.rowCount > 0 ? Number(resultat.rows[0].total) : 0;
  return {
    donnees: resultat.rows.map(mapperAbonnement),
    pagination: metaPagination(total, page, limite),
  };
}

async function creer(donnees, utilisateurId) {
  const nouvelId = await transaction(async (client) => {
    const membre = await client.query('SELECT id, statut FROM membres WHERE id = $1 FOR UPDATE', [
      donnees.membreId,
    ]);
    if (membre.rowCount === 0) {
      throw ApiError.notFound('Membre introuvable.');
    }

    const plan = await client.query(
      'SELECT id, nom, duree_jours, prix FROM plans_abonnement WHERE id = $1',
      [donnees.planId],
    );
    if (plan.rowCount === 0) {
      throw ApiError.notFound("Formule d'abonnement introuvable.");
    }

    // Un seul abonnement en cours à la fois : le renouvellement passe par /renouveler
    const dejaActif = await client.query(
      `SELECT 1 FROM abonnements
        WHERE membre_id = $1
          AND statut = 'EN_COURS'
          AND date_fin >= CURRENT_DATE
        LIMIT 1`,
      [donnees.membreId],
    );
    if (dejaActif.rowCount > 0) {
      throw ApiError.conflict(
        "Un abonnement est déjà en cours pour ce membre. Utilisez l'action « Renouveler » pour prolonger la formule.",
      );
    }

    const dateDebut = donnees.dateDebut || null;
    const montant = donnees.montantPaye ?? plan.rows[0].prix;

    const insertion = await client.query(
      `INSERT INTO abonnements
         (membre_id, plan_id, date_debut, date_fin, montant_paye, mode_paiement, statut, enregistre_par)
       VALUES (
         $1,
         $2,
         COALESCE($3::date, CURRENT_DATE),
         (COALESCE($3::date, CURRENT_DATE) + $4::int)::date,
         $5,
         $6,
         'EN_COURS',
         $7
       )
       RETURNING id`,
      [
        donnees.membreId,
        donnees.planId,
        dateDebut,
        plan.rows[0].duree_jours,
        montant,
        donnees.modePaiement,
        utilisateurId,
      ],
    );

    await synchroniserStatuts(client);
    return insertion.rows[0].id;
  });

  return obtenir(nouvelId);
}

async function renouveler(id, donnees, utilisateurId) {
  const nouvelId = await transaction(async (client) => {
    const ancien = await client.query(
      `SELECT id, membre_id, plan_id, mode_paiement, statut,
              TO_CHAR(date_fin, 'YYYY-MM-DD') AS date_fin
         FROM abonnements
        WHERE id = $1
        FOR UPDATE`,
      [id],
    );
    if (ancien.rowCount === 0) {
      throw ApiError.notFound('Abonnement introuvable.');
    }

    const abonnement = ancien.rows[0];
    if (abonnement.statut === 'ANNULE') {
      throw ApiError.badRequest('Impossible de renouveler un abonnement annulé.');
    }

    const planId = donnees.planId || abonnement.plan_id;
    const plan = await client.query(
      'SELECT id, nom, duree_jours, prix FROM plans_abonnement WHERE id = $1',
      [planId],
    );
    if (plan.rowCount === 0) {
      throw ApiError.notFound("Formule d'abonnement introuvable.");
    }

    const montant = donnees.montantPaye ?? plan.rows[0].prix;
    const modePaiement = donnees.modePaiement || abonnement.mode_paiement;

    // Le renouvellement commence le lendemain de la fin, ou aujourd'hui si déjà expiré
    const insertion = await client.query(
      `INSERT INTO abonnements
         (membre_id, plan_id, date_debut, date_fin, montant_paye, mode_paiement, statut, enregistre_par)
       VALUES (
         $1,
         $2,
         GREATEST($3::date + 1, CURRENT_DATE),
         (GREATEST($3::date + 1, CURRENT_DATE) + $4::int)::date,
         $5,
         $6,
         'EN_COURS',
         $7
       )
       RETURNING id`,
      [
        abonnement.membre_id,
        planId,
        abonnement.date_fin,
        plan.rows[0].duree_jours,
        montant,
        modePaiement,
        utilisateurId,
      ],
    );

    await synchroniserStatuts(client);
    return insertion.rows[0].id;
  });

  return obtenir(nouvelId);
}

async function annuler(id) {
  const resultat = await query(
    `UPDATE abonnements
        SET statut = 'ANNULE'
      WHERE id = $1
        AND statut <> 'ANNULE'
      RETURNING id`,
    [id],
  );

  if (resultat.rowCount === 0) {
    throw ApiError.notFound('Abonnement introuvable ou déjà annulé.');
  }

  await synchroniserStatuts();
  return obtenir(id);
}

async function supprimer(id) {
  const resultat = await query('DELETE FROM abonnements WHERE id = $1 RETURNING id', [id]);
  if (resultat.rowCount === 0) {
    throw ApiError.notFound('Abonnement introuvable.');
  }
  await synchroniserStatuts();
  return { id, message: 'Abonnement supprimé avec succès.' };
}

module.exports = { obtenir, lister, creer, renouveler, annuler, supprimer };
