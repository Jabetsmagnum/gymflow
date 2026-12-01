// Couche métier : contrôle d'accès par QR code ou matricule
const { query } = require('../config/db');
const { extrairePagination, metaPagination } = require('../utils/pagination');
const { mapperMembre, mapperLogAcces } = require('../utils/mappers');
const { synchroniserStatuts } = require('./statut.service');
const { SELECT_MEMBRE, SELECT_LOG } = require('./membre.service');

async function enregistrerPassage(membreId, identifiantTente, autorise, motif, verifiePar) {
  const resultat = await query(
    `INSERT INTO logs_acces
       (membre_id, identifiant_tente, statut_acces, motif_refus, verifie_par)
     VALUES ($1, $2, $3, $4, $5)
     RETURNING id, date_heure_passage`,
    [
      membreId,
      identifiantTente ? String(identifiantTente).slice(0, 160) : null,
      autorise ? 'AUTORISE' : 'REFUSE',
      autorise ? null : motif,
      verifiePar,
    ],
  );
  return resultat.rows[0];
}

async function verifier({ qrCodeToken, matricule }, verifiePar) {
  await synchroniserStatuts();

  const token = qrCodeToken || null;
  const identifiant = token || matricule;
  const recherche = token
    ? await query(`${SELECT_MEMBRE} WHERE m.qr_code_token = $1`, [token])
    : await query(`${SELECT_MEMBRE} WHERE UPPER(m.matricule) = UPPER($1)`, [matricule]);

  // Badge inconnu : on trace tout de même la tentative
  if (recherche.rowCount === 0) {
    const journal = await enregistrerPassage(
      null,
      identifiant,
      false,
      'Badge invalide',
      verifiePar,
    );
    return {
      autorise: false,
      membre: null,
      joursRestants: 0,
      motif: 'Badge invalide',
      dateHeure: journal.date_heure_passage,
      logId: journal.id,
    };
  }

  const membre = mapperMembre(recherche.rows[0]);
  const abonnementActif = await query(
    `SELECT id, date_fin, (date_fin - CURRENT_DATE) AS jours_restants
       FROM abonnements
      WHERE membre_id = $1
        AND statut = 'EN_COURS'
        AND date_debut <= CURRENT_DATE
        AND date_fin >= CURRENT_DATE
      ORDER BY date_fin DESC
      LIMIT 1`,
    [membre.id],
  );

  let autorise = false;
  let motif = null;

  if (membre.statut === 'SUSPENDU') {
    motif = 'Compte suspendu';
  } else if (abonnementActif.rowCount === 0) {
    motif = membre.abonnementActuel ? 'Abonnement expiré' : 'Aucun abonnement actif';
  } else {
    autorise = true;
  }

  const joursRestants = autorise
    ? Number(abonnementActif.rows[0].jours_restants)
    : membre.abonnementActuel
      ? membre.abonnementActuel.joursRestants
      : 0;

  const journal = await enregistrerPassage(
    membre.id,
    identifiant,
    autorise,
    motif,
    verifiePar,
  );

  return {
    autorise,
    membre,
    joursRestants,
    motif,
    dateHeure: journal.date_heure_passage,
    logId: journal.id,
  };
}

async function historique(filtres = {}) {
  const { page, limite, offset } = extrairePagination(filtres);
  const conditions = [];
  const parametres = [];
  let index = 1;

  if (filtres.date_debut) {
    parametres.push(filtres.date_debut);
    conditions.push(`date_heure_passage >= $${index}::date`);
    index += 1;
  }
  if (filtres.date_fin) {
    parametres.push(filtres.date_fin);
    conditions.push(`date_heure_passage < ($${index}::date + 1)`);
    index += 1;
  }
  if (filtres.membre_id) {
    parametres.push(filtres.membre_id);
    conditions.push(`membre_id = $${index}`);
    index += 1;
  }
  if (filtres.statut) {
    parametres.push(filtres.statut);
    conditions.push(`statut_acces = $${index}`);
    index += 1;
  }

  const clauseWhere = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
  parametres.push(limite, offset);

  const resultat = await query(
    `WITH base AS (${SELECT_LOG})
     SELECT base.*, COUNT(*) OVER() AS total
       FROM base
       ${clauseWhere}
      ORDER BY date_heure_passage DESC
      LIMIT $${index} OFFSET $${index + 1}`,
    parametres,
  );

  const total = resultat.rowCount > 0 ? Number(resultat.rows[0].total) : 0;
  return {
    donnees: resultat.rows.map(mapperLogAcces),
    pagination: metaPagination(total, page, limite),
  };
}

async function derniersPassages(limite = 5) {
  const resultat = await query(
    `${SELECT_LOG} ORDER BY l.date_heure_passage DESC LIMIT $1`,
    [Math.min(50, Math.max(1, limite))],
  );
  return resultat.rows.map(mapperLogAcces);
}

module.exports = { verifier, historique, derniersPassages };
