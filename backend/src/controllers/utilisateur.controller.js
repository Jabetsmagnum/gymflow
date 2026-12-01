// Contrôleur : gestion des utilisateurs (ADMIN)
const asyncHandler = require('../utils/asyncHandler');
const utilisateurService = require('../services/utilisateur.service');

const lister = asyncHandler(async (req, res) => {
  const resultat = await utilisateurService.lister(req.queryValide);
  res.status(200).json({
    succes: true,
    donnees: resultat.donnees,
    pagination: resultat.pagination,
  });
});

const creer = asyncHandler(async (req, res) => {
  const resultat = await utilisateurService.creer(req.body);
  res.status(201).json({
    succes: true,
    message: 'Compte utilisateur créé avec succès.',
    donnees: resultat,
  });
});

const modifier = asyncHandler(async (req, res) => {
  const resultat = await utilisateurService.modifier(
    req.params.id,
    req.body,
    req.utilisateur.id,
  );
  res.status(200).json({
    succes: true,
    message: 'Compte utilisateur mis à jour.',
    donnees: resultat,
  });
});

const supprimer = asyncHandler(async (req, res) => {
  const resultat = await utilisateurService.supprimer(req.params.id, req.utilisateur.id);
  res.status(200).json({ succes: true, message: resultat.message, donnees: resultat });
});

module.exports = { lister, creer, modifier, supprimer };
