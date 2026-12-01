// Signature et vérification des jetons JWT
const jwt = require('jsonwebtoken');
const config = require('../config/env');

/**
 * Génère un jeton d'accès pour un utilisateur.
 * @param {{id:string, role:string, email:string}} utilisateur
 */
function signerToken(utilisateur) {
  return jwt.sign(
    {
      sub: utilisateur.id,
      role: utilisateur.role,
      email: utilisateur.email,
    },
    config.jwtSecret,
    { expiresIn: config.jwtExpiresIn, issuer: 'gymflow-api' },
  );
}

/**
 * Vérifie un jeton et renvoie son contenu.
 * @param {string} token
 */
function verifierToken(token) {
  return jwt.verify(token, config.jwtSecret, { issuer: 'gymflow-api' });
}

module.exports = { signerToken, verifierToken };
