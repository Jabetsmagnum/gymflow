// =====================================================================
// GYMFLOW - Application d'un script SQL sur la base configurée
// Usage :
//   node database/appliquer-sql.js schema
//   node database/appliquer-sql.js seed
// Variables d'environnement :
//   DATABASE_URL (obligatoire) : chaîne de connexion PostgreSQL
//   DB_SSL       (facultatif) : true/false, sinon détection automatique
// =====================================================================
const fs = require('fs');
const path = require('path');
const { Client } = require('pg');

// Charge backend/.env si présent, sans écraser les variables déjà définies.
require('dotenv').config({ path: path.join(__dirname, '..', '.env') });

const scripts = {
  schema: path.join(__dirname, 'schema.sql'),
  seed: path.join(__dirname, 'seed.sql'),
};

async function main() {
  const nom = (process.argv[2] || '').toLowerCase();

  if (!scripts[nom]) {
    console.error('Usage : node database/appliquer-sql.js schema|seed');
    process.exit(1);
  }

  if (!process.env.DATABASE_URL) {
    console.error(
      'DATABASE_URL est absent. Définissez la chaîne de connexion PostgreSQL avant de relancer.',
    );
    process.exit(1);
  }

  const url = process.env.DATABASE_URL;
  const hoteLocal = /(^|@)(localhost|127\.0\.0\.1)[:/]/.test(url);
  const sslActif =
    process.env.DB_SSL !== undefined
      ? process.env.DB_SSL === 'true'
      : !hoteLocal;

  const client = new Client({
    connectionString: url,
    ssl: sslActif ? { rejectUnauthorized: false } : false,
    connectionTimeoutMillis: 20000,
  });

  const sql = fs.readFileSync(scripts[nom], 'utf8');

  console.log(`Application de ${nom}.sql...`);
  console.log(
    'Attention : ce script supprime les données existantes de la base ciblée.',
  );

  try {
    await client.connect();
    await client.query(sql);
    console.log(`${nom}.sql appliqué avec succès.`);
  } catch (erreur) {
    console.error(`Échec de ${nom}.sql : ${erreur.message}`);
    process.exitCode = 1;
  } finally {
    await client.end().catch(() => {});
  }
}

main();
