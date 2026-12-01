// Contrôleur : formules d'abonnement
const asyncHandler = require('../utils/asyncHandler');
const planService = require('../services/plan.service');

const lister = asyncHandler(async (req, res) => {
  const resultat = await planService.lister();
  res.status(200).json({ succes: true, donnees: resultat });
});

const obtenir = asyncHandler(async (req, res) => {
  const resultat = await planService.obtenir(req.params.id);
  res.status(200).json({ succes: true, donnees: resultat });
});

const creer = asyncHandler(async (req, res) => {
  const resultat = await planService.creer(req.body);
  res.status(201).json({
    succes: true,
    message: "Formule d'abonnement créée avec succès.",
    donnees: resultat,
  });
});

const modifier = asyncHandler(async (req, res) => {
  const resultat = await planService.modifier(req.params.id, req.body);
  res.status(200).json({
    succes: true,
    message: "Formule d'abonnement mise à jour.",
    donnees: resultat,
  });
});

const supprimer = asyncHandler(async (req, res) => {
  const resultat = await planService.supprimer(req.params.id);
  res.status(200).json({ succes: true, message: resultat.message, donnees: resultat });
});

module.exports = { lister, obtenir, creer, modifier, supprimer };
