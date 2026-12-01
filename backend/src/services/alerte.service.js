// Couche métier : alertes d'expiration des abonnements
const { query } = require('../config/db');
const { mapperAlerte } = require('../utils/mappers');
const { synchroniserStatuts } = require('./statut.service');

const CTE_DERNIER_ABONNEMENT = `
  WITH dernier AS (
    SELECT DISTINCT ON (a.membre_id)
           a.id, a.membre_id, a.plan_id, a.date_fin
      FROM abonnements a
     WHERE a.statut <> 'ANNULE'
     ORDER BY a.membre_id, a.date_fin DESC, a.cree_le DESC
  )
  SELECT d.membre_id, d.id AS abonnement_id, m.matricule,
         (m.prenom || ' ' || m.nom) AS nom_complet,
         m.telephone, m.photo_url, p.nom AS plan_nom,
         TO_CHAR(d.date_fin, 'YYYY-MM-DD') AS date_fin,
         (d.date_fin - CURRENT_DATE) AS jours_restants,
         m.statut
    FROM dernier d
    JOIN membres m ON m.id = d.membre_id
    JOIN plans_abonnement p ON p.id = d.plan_id
   WHERE m.statut <> 'SUSPENDU'
`;

async function expirations(jours = 7, joursExpires = 30) {
  await synchroniserStatuts();

  const bientot = await query(
    `${CTE_DERNIER_ABONNEMENT}
       AND d.date_fin BETWEEN CURRENT_DATE AND CURRENT_DATE + $1::int
     ORDER BY d.date_fin ASC`,
    [jours],
  );

  const expires = await query(
    `${CTE_DERNIER_ABONNEMENT}
       AND d.date_fin < CURRENT_DATE
       AND d.date_fin >= CURRENT_DATE - $1::int
     ORDER BY d.date_fin DESC`,
    [joursExpires],
  );

  return {
    expirentBientot: bientot.rows.map(mapperAlerte),
    expires: expires.rows.map(mapperAlerte),
    total: bientot.rowCount + expires.rowCount,
    jours,
    joursExpires,
  };
}

async function resume() {
  await synchroniserStatuts();

  const resultat = await query(
    `${CTE_DERNIER_ABONNEMENT}
     AND (
       (d.date_fin BETWEEN CURRENT_DATE AND CURRENT_DATE + 7)
       OR (d.date_fin < CURRENT_DATE AND d.date_fin >= CURRENT_DATE - 30)
     )`,
  );

  const bientot = resultat.rows.filter(
    (ligne) => Number(ligne.jours_restants) >= 0 && Number(ligne.jours_restants) <= 7,
  ).length;
  const expires = resultat.rows.filter((ligne) => Number(ligne.jours_restants) < 0).length;

  return {
    expirentBientot: bientot,
    expires,
    total: bientot + expires,
  };
}

module.exports = { expirations, resume };
