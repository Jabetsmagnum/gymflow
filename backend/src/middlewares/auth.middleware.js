// Middlewares d'authentification JWT et de contrôle des rôles
const { query } = require('../config/db');
const { verifierToken } = require('../utils/jwt');
const ApiError = require('../utils/ApiError');

function extraireToken(req) {
  const entete = req.headers.authorization || '';
  if (!entete.startsWith('Bearer ')) return null;
  return entete.slice(7).trim();
}

/**
 * Vérifie le jeton JWT, recharge l'utilisateur depuis la base
 * et l'attache à la requête sous `req.utilisateur`.
 */
async function verifyToken(req, res, next) {
  try {
    const token = extraireToken(req);
    if (!token) {
      throw ApiError.unauthorized("Jeton d'authentification manquant.");
    }

    let contenu;
    try {
      contenu = verifierToken(token);
    } catch (erreur) {
      throw ApiError.unauthorized('Session expirée ou jeton invalide. Veuillez vous reconnecter.');
    }

    const resultat = await query(
      `SELECT id, nom_complet, email, role, actif
         FROM users
        WHERE id = $1`,
      [contenu.sub],
    );

    if (resultat.rowCount === 0) {
      throw ApiError.unauthorized('Le compte associé à ce jeton est introuvable.');
    }

    const utilisateur = resultat.rows[0];
    if (!utilisateur.actif) {
      throw ApiError.forbidden("Ce compte a été désactivé. Contactez l'administrateur.");
    }

    req.utilisateur = {
      id: utilisateur.id,
      nomComplet: utilisateur.nom_complet,
      email: utilisateur.email,
      role: utilisateur.role,
      actif: utilisateur.actif,
    };
    return next();
  } catch (erreur) {
    return next(erreur);
  }
}

/**
 * Restreint l'accès à une liste de rôles.
 * Exemple : authorizeRoles('ADMIN', 'RECEPTIONNISTE')
 */
function authorizeRoles(...roles) {
  return (req, res, next) => {
    if (!req.utilisateur) {
      return next(ApiError.unauthorized());
    }
    if (!roles.includes(req.utilisateur.role)) {
      return next(
        ApiError.forbidden(
          `Accès refusé. Cette action est réservée aux profils : ${roles.join(', ')}.`,
        ),
      );
    }
    return next();
  };
}

module.exports = { verifyToken, authorizeRoles };
