// Configuration Express : sécurité, CORS, validation et montage des routes
const express = require('express');
const helmet = require('helmet');
const cors = require('cors');
const morgan = require('morgan');
const rateLimit = require('express-rate-limit');

const config = require('./config/env');
const { verifierConnexion } = require('./config/db');
const routes = require('./routes');
const { notFound, errorHandler } = require('./middlewares/error.middleware');

const app = express();

// Render place l'application derrière un proxy : nécessaire pour le rate limiting
app.set('trust proxy', 1);
app.disable('x-powered-by');

// En-têtes HTTP de sécurité
app.use(
  helmet({
    crossOriginResourcePolicy: { policy: 'cross-origin' },
  }),
);

// CORS : autorise l'application mobile et les outils de test
const origines = config.corsOrigin
  .split(',')
  .map((origine) => origine.trim())
  .filter(Boolean);

app.use(
  cors({
    origin: origines.includes('*') ? '*' : origines,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
    maxAge: 86400,
  }),
);

// Limite relevée pour accepter les photos de membres envoyées en base64.
app.use(express.json({ limit: '8mb' }));
app.use(express.urlencoded({ extended: false, limit: '8mb' }));

if (!config.estProduction) {
  app.use(morgan('dev'));
}

// Sonde de disponibilité (Render) : non limitée en débit
app.get('/sante', async (req, res) => {
  try {
    const horodatage = await verifierConnexion();
    return res.status(200).json({
      succes: true,
      statut: 'ok',
      application: 'GOGYM API',
      version: '1.0.0',
      baseDeDonnees: 'connectée',
      horodatage,
    });
  } catch (erreur) {
    console.error('[SANTE] Base de données inaccessible :', erreur.message);
    return res.status(503).json({
      succes: false,
      statut: 'indisponible',
      message: 'La base de données est inaccessible.',
    });
  }
});

app.get('/', (req, res) => {
  res.status(200).json({
    succes: true,
    message: 'API GOGYM - Gestion de salle de sport et abonnements',
    version: '1.0.0',
    routes: '/api/v1',
    sante: '/sante',
  });
});

// Limitation de débit globale
const limiteurGeneral = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 500,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: {
    succes: false,
    message: 'Trop de requêtes. Veuillez patienter quelques minutes avant de réessayer.',
  },
});

// Limitation renforcée sur les tentatives de connexion
const limiteurAuth = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 30,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: {
    succes: false,
    message: 'Trop de tentatives de connexion. Réessayez dans 15 minutes.',
  },
});

app.use('/api/v1', limiteurGeneral);
app.use('/api/v1/auth', limiteurAuth);
app.use('/api/v1', routes);

app.use(notFound);
app.use(errorHandler);

module.exports = app;
