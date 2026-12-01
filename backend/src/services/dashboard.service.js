// Couche métier : tableau de bord, statistiques et rapport global
const { query } = require('../config/db');
const { synchroniserStatuts } = require('./statut.service');
const { listerPourRapport } = require('./membre.service');
const { derniersPassages } = require('./acces.service');
const planService = require('./plan.service');

async function statistiques() {
  await synchroniserStatuts();

  const [kpis, repartition, evolution, topPlans, dernieres] = await Promise.all([
    query(`
      SELECT
        COALESCE((SELECT SUM(montant_paye) FROM abonnements WHERE statut <> 'ANNULE'), 0)::float AS revenus_total,
        COALESCE((
          SELECT SUM(montant_paye) FROM abonnements
           WHERE statut <> 'ANNULE'
             AND cree_le >= date_trunc('month', CURRENT_DATE)
             AND cree_le < date_trunc('month', CURRENT_DATE) + INTERVAL '1 month'
        ), 0)::float AS revenus_mois,
        COALESCE((
          SELECT SUM(montant_paye) FROM abonnements
           WHERE statut <> 'ANNULE'
             AND cree_le >= date_trunc('month', CURRENT_DATE - INTERVAL '1 month')
             AND cree_le < date_trunc('month', CURRENT_DATE)
        ), 0)::float AS revenus_mois_precedent,
        (SELECT COUNT(*) FROM membres)::int AS membres_total,
        (SELECT COUNT(*) FROM membres WHERE statut = 'ACTIF')::int AS membres_actifs,
        (SELECT COUNT(*) FROM membres WHERE statut = 'EXPIRE')::int AS membres_expires,
        (SELECT COUNT(*) FROM membres WHERE statut = 'SUSPENDU')::int AS membres_suspendus,
        (SELECT COUNT(*) FROM logs_acces
          WHERE statut_acces = 'AUTORISE'
            AND date_heure_passage >= CURRENT_DATE)::int AS entrees_jour,
        (SELECT COUNT(*)
           FROM (
             SELECT DISTINCT ON (a.membre_id) a.membre_id, a.date_fin
               FROM abonnements a
              WHERE a.statut <> 'ANNULE'
              ORDER BY a.membre_id, a.date_fin DESC, a.cree_le DESC
           ) d
           JOIN membres m ON m.id = d.membre_id
          WHERE m.statut <> 'SUSPENDU'
            AND d.date_fin BETWEEN CURRENT_DATE AND CURRENT_DATE + 7
        )::int AS alertes_expiration
    `),
    query(`
      SELECT s.statut, COALESCE(c.total, 0)::int AS total
        FROM (VALUES ('ACTIF'), ('EXPIRE'), ('SUSPENDU')) AS s(statut)
        LEFT JOIN (
          SELECT statut, COUNT(*)::int AS total
            FROM membres
           GROUP BY statut
        ) c ON c.statut = s.statut
       ORDER BY CASE s.statut WHEN 'ACTIF' THEN 1 WHEN 'EXPIRE' THEN 2 ELSE 3 END
    `),
    query(`
      WITH mois AS (
        SELECT generate_series(
                 date_trunc('month', CURRENT_DATE) - INTERVAL '5 months',
                 date_trunc('month', CURRENT_DATE),
                 INTERVAL '1 month'
               ) AS debut
      )
      SELECT TO_CHAR(m.debut, 'YYYY-MM') AS mois,
             CASE EXTRACT(MONTH FROM m.debut)::int
               WHEN 1 THEN 'Janvier'
               WHEN 2 THEN 'Février'
               WHEN 3 THEN 'Mars'
               WHEN 4 THEN 'Avril'
               WHEN 5 THEN 'Mai'
               WHEN 6 THEN 'Juin'
               WHEN 7 THEN 'Juillet'
               WHEN 8 THEN 'Août'
               WHEN 9 THEN 'Septembre'
               WHEN 10 THEN 'Octobre'
               WHEN 11 THEN 'Novembre'
               ELSE 'Décembre'
             END AS libelle,
             COALESCE(SUM(a.montant_paye), 0)::float AS revenus
        FROM mois m
        LEFT JOIN abonnements a
          ON date_trunc('month', a.cree_le) = m.debut
         AND a.statut <> 'ANNULE'
       GROUP BY m.debut
       ORDER BY m.debut ASC
    `),
    query(`
      SELECT p.nom,
             COUNT(a.id)::int AS total,
             COALESCE(SUM(a.montant_paye), 0)::float AS revenus
        FROM plans_abonnement p
        LEFT JOIN abonnements a
          ON a.plan_id = p.id
         AND a.statut <> 'ANNULE'
       GROUP BY p.id, p.nom
       ORDER BY total DESC, revenus DESC
       LIMIT 4
    `),
    derniersPassages(6),
  ]);

  const ligne = kpis.rows[0];

  return {
    kpis: {
      revenusTotal: Number(ligne.revenus_total),
      revenusMois: Number(ligne.revenus_mois),
      revenusMoisPrecedent: Number(ligne.revenus_mois_precedent),
      membresTotal: Number(ligne.membres_total),
      membresActifs: Number(ligne.membres_actifs),
      membresExpires: Number(ligne.membres_expires),
      membresSuspendus: Number(ligne.membres_suspendus),
      entreesJour: Number(ligne.entrees_jour),
      alertesExpiration: Number(ligne.alertes_expiration),
    },
    repartitionStatuts: repartition.rows.map((ligneStatut) => ({
      statut: ligneStatut.statut,
      total: Number(ligneStatut.total),
    })),
    evolutionRevenus: evolution.rows.map((ligneMois) => ({
      mois: ligneMois.mois,
      libelle: ligneMois.libelle,
      revenus: Number(ligneMois.revenus),
    })),
    topPlans: topPlans.rows.map((lignePlan) => ({
      nom: lignePlan.nom,
      total: Number(lignePlan.total),
      revenus: Number(lignePlan.revenus),
    })),
    dernieresEntrees: dernieres,
  };
}

async function rapportGlobal() {
  const [statistiquesGlobales, membres, plans] = await Promise.all([
    statistiques(),
    listerPourRapport(),
    planService.lister(),
  ]);

  return {
    genereLe: new Date().toISOString(),
    statistiques: statistiquesGlobales,
    membres,
    plans,
  };
}

module.exports = { statistiques, rapportGlobal };
