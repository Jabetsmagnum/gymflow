// Recalcul automatique des statuts (abonnements échus et membres)
const { query } = require('../config/db');

/**
 * Synchronise les statuts en base :
 *  - un abonnement EN_COURS dont la date de fin est passée devient EXPIRE ;
 *  - un membre non suspendu possédant un abonnement valide devient ACTIF ;
 *  - un membre ACTIF sans abonnement valide devient EXPIRE.
 *
 * @param {import('pg').PoolClient|null} client Client de transaction optionnel
 */
async function synchroniserStatuts(client = null) {
  const executer = client ? (texte, params) => client.query(texte, params) : query;

  await executer(
    `UPDATE abonnements
        SET statut = 'EXPIRE'
      WHERE statut = 'EN_COURS'
        AND date_fin < CURRENT_DATE`,
  );

  await executer(
    `UPDATE membres m
        SET statut = 'ACTIF'
      WHERE m.statut <> 'SUSPENDU'
        AND EXISTS (
          SELECT 1
            FROM abonnements a
           WHERE a.membre_id = m.id
             AND a.statut = 'EN_COURS'
             AND a.date_debut <= CURRENT_DATE
             AND a.date_fin >= CURRENT_DATE
        )`,
  );

  await executer(
    `UPDATE membres m
        SET statut = 'EXPIRE'
      WHERE m.statut = 'ACTIF'
        AND NOT EXISTS (
          SELECT 1
            FROM abonnements a
           WHERE a.membre_id = m.id
             AND a.statut = 'EN_COURS'
             AND a.date_debut <= CURRENT_DATE
             AND a.date_fin >= CURRENT_DATE
        )`,
  );
}

module.exports = { synchroniserStatuts };
