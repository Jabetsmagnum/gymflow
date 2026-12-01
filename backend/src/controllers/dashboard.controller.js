// Contrôleur : tableau de bord et statistiques
const asyncHandler = require('../utils/asyncHandler');
const dashboardService = require('../services/dashboard.service');

const statistiques = asyncHandler(async (req, res) => {
  const resultat = await dashboardService.statistiques();
  res.status(200).json({ succes: true, donnees: resultat });
});

const rapportGlobal = asyncHandler(async (req, res) => {
  const resultat = await dashboardService.rapportGlobal();
  res.status(200).json({ succes: true, donnees: resultat });
});

module.exports = { statistiques, rapportGlobal };
