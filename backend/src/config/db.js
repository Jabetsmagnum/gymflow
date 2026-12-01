// Connexion PostgreSQL centralisée (pool de connexions + transactions)
const { Pool } = require('pg');
const config = require('./env');

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: config.dbSsl ? { rejectUnauthorized: false } : false,
  max: 10,
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 15000,
});

pool.on('error', (erreur) => {
  console.error('[POSTGRES] Erreur inattendue sur une connexion inactive :', erreur.message);
});

/**
 * Exécute une requête paramétrée (protection contre les injections SQL).
 * @param {string} texte
 * @param {Array} parametres
 */
const query = (texte, parametres = []) => pool.query(texte, parametres);

/**
 * Exécute plusieurs opérations dans une transaction.
 * @param {(client: import('pg').PoolClient) => Promise<any>} callback
 */
async function transaction(callback) {
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const resultat = await callback(client);
    await client.query('COMMIT');
    return resultat;
  } catch (erreur) {
    await client.query('ROLLBACK');
    throw erreur;
  } finally {
    client.release();
  }
}

/**
 * Vérifie que la base de données répond (utilisé par /sante).
 */
async function verifierConnexion() {
  const resultat = await query('SELECT NOW() AS maintenant');
  return resultat.rows[0].maintenant;
}

module.exports = { pool, query, transaction, verifierConnexion };
