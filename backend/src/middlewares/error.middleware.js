// Gestion centralisée des erreurs et routes inconnues
const config = require('../config/env');
const ApiError = require('../utils/ApiError');

function notFound(req, res, next) {
  next(ApiError.notFound(`La route ${req.method} ${req.originalUrl} n'existe pas.`));
}

function errorHandler(erreur, req, res, next) {
  if (res.headersSent) return next(erreur);

  let statut = erreur.statusCode || 500;
  let message = erreur.message || 'Erreur interne du serveur.';
  let details = erreur.details || null;

  // Erreurs PostgreSQL fréquentes traduites en messages métier
  if (erreur.code === '23505') {
    statut = 409;
    const contraintes = {
      idx_users_email_unique: 'Un compte existe déjà avec cette adresse email.',
      idx_plans_nom_unique: 'Une formule porte déjà ce nom.',
      membres_matricule_key: 'Ce matricule est déjà utilisé.',
      membres_qr_code_token_key: 'Ce badge QR est déjà utilisé.',
      membres_user_id_key: 'Ce compte est déjà associé à un membre.',
    };
    message = contraintes[erreur.constraint] || 'Cette valeur existe déjà dans la base de données.';
  } else if (erreur.code === '23503') {
    statut = 409;
    message =
      'Opération impossible : cette donnée est encore utilisée par un abonnement ou un passage.';
  } else if (erreur.code === '23514') {
    statut = 422;
    message = 'Une contrainte de validation de la base de données a été violée.';
  } else if (erreur.code === '22P02') {
    statut = 400;
    message = 'Identifiant ou valeur mal formaté(e).';
  } else if (erreur.type === 'entity.parse.failed') {
    statut = 400;
    message = 'Le corps de la requête contient un JSON invalide.';
  } else if (erreur.name === 'JsonWebTokenError' || erreur.name === 'TokenExpiredError') {
    statut = 401;
    message = 'Session expirée ou jeton invalide.';
  }

  if (statut >= 500) {
    console.error('[ERREUR]', erreur);
    if (config.estProduction) {
      message = 'Une erreur interne est survenue. Veuillez réessayer plus tard.';
      details = null;
    }
  }

  return res.status(statut).json({
    succes: false,
    message,
    ...(details ? { erreurs: details } : {}),
    ...(!config.estProduction && statut >= 500 ? { trace: erreur.stack } : {}),
  });
}

module.exports = { notFound, errorHandler };
