// Contrôleur : abonnements et paiements
const asyncHandler = require('../utils/asyncHandler');
const abonnementService = require('../services/abonnement.service');

const lister = asyncHandler(async (req, res) => {
  const resultat = await abonnementService.lister(req.queryValide);
  res.status(200).json({
    succes: true,
    donnees: resultat.donnees,
    pagination: resultat.pagination,
  });
});

const obtenir = asyncHandler(async (req, res) => {
  const resultat = await abonnementService.obtenir(req.params.id);
  res.status(200).json({ succes: true, donnees: resultat });
});

const creer = asyncHandler(async (req, res) => {
  const resultat = await abonnementService.creer(req.body, req.utilisateur.id);
  res.status(201).json({
    succes: true,
    message: 'Abonnement enregistré avec succès.',
    donnees: resultat,
  });
});

const renouveler = asyncHandler(async (req, res) => {
  const resultat = await abonnementService.renouveler(
    req.params.id,
    req.body,
    req.utilisateur.id,
  );
  res.status(201).json({
    succes: true,
    message: 'Abonnement renouvelé avec succès.',
    donnees: resultat,
  });
});

const annuler = asyncHandler(async (req, res) => {
  const resultat = await abonnementService.annuler(req.params.id);
  res.status(200).json({
    succes: true,
    message: 'Abonnement annulé.',
    donnees: resultat,
  });
});

const supprimer = asyncHandler(async (req, res) => {
  const resultat = await abonnementService.supprimer(req.params.id);
  res.status(200).json({ succes: true, message: resultat.message, donnees: resultat });
});

module.exports = { lister, obtenir, creer, renouveler, annuler, supprimer };
