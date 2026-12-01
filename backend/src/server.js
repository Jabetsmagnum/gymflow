// Démarrage du serveur HTTP GymFlow
const app = require('./app');
const config = require('./config/env');
const { pool, verifierConnexion } = require('./config/db');

let serveur = null;

async function demarrer() {
  try {
    await verifierConnexion();
    console.log('[POSTGRES] Connexion à la base de données établie.');

    serveur = app.listen(config.port, '0.0.0.0', () => {
      console.log(`[GYMFLOW] API démarrée sur le port ${config.port} (${config.nodeEnv}).`);
      console.log(`[GYMFLOW] Santé : http://localhost:${config.port}/sante`);
      console.log(`[GYMFLOW] API   : http://localhost:${config.port}/api/v1`);
    });
  } catch (erreur) {
    console.error('[POSTGRES] Impossible de démarrer :', erreur.message);
    process.exit(1);
  }
}

async function arreter(signal) {
  console.log(`[GYMFLOW] Signal ${signal} reçu, arrêt propre du serveur...`);
  if (serveur) {
    serveur.close(async () => {
      await pool.end();
      process.exit(0);
    });
  } else {
    await pool.end();
    process.exit(0);
  }
}

process.on('SIGTERM', () => arreter('SIGTERM'));
process.on('SIGINT', () => arreter('SIGINT'));
process.on('unhandledRejection', (raison) => {
  console.error('[ERREUR NON GÉRÉE]', raison);
});

demarrer();
