// Contrôleur : authentification
const asyncHandler = require('../utils/asyncHandler');
const authService = require('../services/auth.service');

const connecter = asyncHandler(async (req, res) => {
  const resultat = await authService.connecter(req.body);
  res.status(200).json({
    succes: true,
    message: 'Connexion réussie.',
    donnees: resultat,
  });
});

const inscrire = asyncHandler(async (req, res) => {
  const resultat = await authService.inscrire(req.body);
  res.status(201).json({
    succes: true,
    message: 'Compte créé avec succès.',
    donnees: resultat,
  });
});

const profil = asyncHandler(async (req, res) => {
  const resultat = await authService.profil(req.utilisateur.id);
  res.status(200).json({ succes: true, donnees: resultat });
});

module.exports = { connecter, inscrire, profil };
