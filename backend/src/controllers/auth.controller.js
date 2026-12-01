// Contrôleur : authentification et initialisation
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

const etatInitialisation = asyncHandler(async (_req, res) => {
  const resultat = await authService.etatInitialisation();
  res.status(200).json({ succes: true, donnees: resultat });
});

const initialiser = asyncHandler(async (req, res) => {
  const resultat = await authService.initialiser(req.body);
  res.status(201).json({
    succes: true,
    message: 'Compte administrateur créé avec succès.',
    donnees: resultat,
  });
});

const profil = asyncHandler(async (req, res) => {
  const resultat = await authService.profil(req.utilisateur.id);
  res.status(200).json({ succes: true, donnees: resultat });
});

module.exports = { connecter, etatInitialisation, initialiser, profil };
