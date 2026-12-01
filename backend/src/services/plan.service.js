// Couche métier : formules d'abonnement
const { query } = require('../config/db');
const ApiError = require('../utils/ApiError');
const { mapperPlan } = require('../utils/mappers');

const SELECT_PLAN = `
  SELECT p.id, p.nom, p.description, p.duree_jours, p.prix, p.acces_illimite, p.cree_le,
         (SELECT COUNT(*) FROM abonnements a
           WHERE a.plan_id = p.id AND a.statut <> 'ANNULE')::int AS nombre_abonnes
    FROM plans_abonnement p
`;

async function lister() {
  const resultat = await query(`${SELECT_PLAN} ORDER BY p.prix ASC, p.duree_jours ASC`);
  return resultat.rows.map(mapperPlan);
}

async function obtenir(id) {
  const resultat = await query(`${SELECT_PLAN} WHERE p.id = $1`, [id]);
  if (resultat.rowCount === 0) {
    throw ApiError.notFound("Formule d'abonnement introuvable.");
  }
  return mapperPlan(resultat.rows[0]);
}

async function creer(donnees) {
  const insertion = await query(
    `INSERT INTO plans_abonnement (nom, description, duree_jours, prix, acces_illimite)
     VALUES ($1, $2, $3, $4, $5)
     RETURNING id`,
    [
      donnees.nom,
      donnees.description || null,
      donnees.dureeJours,
      donnees.prix,
      donnees.accesIllimite ?? true,
    ],
  );
  return obtenir(insertion.rows[0].id);
}

async function modifier(id, donnees) {
  const champs = [];
  const parametres = [];
  const ajouter = (colonne, valeur) => {
    parametres.push(valeur);
    champs.push(`${colonne} = $${parametres.length}`);
  };

  if (donnees.nom !== undefined) ajouter('nom', donnees.nom);
  if (donnees.description !== undefined) ajouter('description', donnees.description);
  if (donnees.dureeJours !== undefined) ajouter('duree_jours', donnees.dureeJours);
  if (donnees.prix !== undefined) ajouter('prix', donnees.prix);
  if (donnees.accesIllimite !== undefined) ajouter('acces_illimite', donnees.accesIllimite);

  if (champs.length === 0) {
    throw ApiError.badRequest('Aucune donnée à modifier.');
  }

  parametres.push(id);
  const resultat = await query(
    `UPDATE plans_abonnement SET ${champs.join(', ')}
      WHERE id = $${parametres.length} RETURNING id`,
    parametres,
  );

  if (resultat.rowCount === 0) {
    throw ApiError.notFound("Formule d'abonnement introuvable.");
  }

  return obtenir(id);
}

async function supprimer(id) {
  const utilisation = await query(
    'SELECT COUNT(*)::int AS total FROM abonnements WHERE plan_id = $1',
    [id],
  );

  if (Number(utilisation.rows[0].total) > 0) {
    throw ApiError.conflict(
      'Cette formule est utilisée par des abonnements existants. Désactivez-la en la renommant plutôt que de la supprimer.',
    );
  }

  const resultat = await query('DELETE FROM plans_abonnement WHERE id = $1 RETURNING id', [id]);
  if (resultat.rowCount === 0) {
    throw ApiError.notFound("Formule d'abonnement introuvable.");
  }

  return { id, message: "Formule supprimée avec succès." };
}

module.exports = { lister, obtenir, creer, modifier, supprimer };
