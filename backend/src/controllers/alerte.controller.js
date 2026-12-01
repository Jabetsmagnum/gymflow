// Contrôleur : alertes d'expiration
const asyncHandler = require('../utils/asyncHandler');
const alerteService = require('../services/alerte.service');

const expirations = asyncHandler(async (req, res) => {
  const { jours, jours_expires: joursExpires } = req.queryValide;
  const resultat = await alerteService.expirations(jours, joursExpires);
  res.status(200).json({ succes: true, donnees: resultat });
});

const resume = asyncHandler(async (req, res) => {
  const resultat = await alerteService.resume();
  res.status(200).json({ succes: true, donnees: resultat });
});

module.exports = { expirations, resume };
