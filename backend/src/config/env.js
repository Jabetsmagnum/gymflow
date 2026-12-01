// Chargement et validation de la configuration de l'application
require('dotenv').config();

const nodeEnv = process.env.NODE_ENV || 'development';
const jwtSecret = process.env.JWT_SECRET || 'secret-de-developpement-a-ne-pas-utiliser-en-production';

if (nodeEnv === 'production' && !process.env.JWT_SECRET) {
  // En production, un secret par défaut serait une faille de sécurité majeure.
  console.error('[CONFIG] JWT_SECRET est obligatoire en production.');
  process.exit(1);
}

if (!process.env.DATABASE_URL) {
  console.warn('[CONFIG] DATABASE_URL est absent. Copiez .env.example vers .env.');
}

module.exports = {
  nodeEnv,
  estProduction: nodeEnv === 'production',
  port: Number(process.env.PORT) || 5000,
  jwtSecret,
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || '12h',
  corsOrigin: process.env.CORS_ORIGIN || '*',
  dbSsl: process.env.DB_SSL === 'true' || nodeEnv === 'production',
};
