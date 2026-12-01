// Contrôleur : membres
const asyncHandler = require('../utils/asyncHandler');
const membreService = require('../services/membre.service');

const lister = asyncHandler(async (req, res) => {
  const resultat = await membreService.lister(req.queryValide);
  res.status(200).json({
    succes: true,
    donnees: resultat.donnees,
    pagination: resultat.pagination,
  });
});

const obtenir = asyncHandler(async (req, res) => {
  const resultat = await membreService.obtenir(req.params.id);
  res.status(200).json({ succes: true, donnees: resultat });
});

const creer = asyncHandler(async (req, res) => {
  const resultat = await membreService.creer(req.body);
  res.status(201).json({
    succes: true,
    message: 'Membre inscrit avec succès.',
    donnees: resultat,
  });
});

const modifier = asyncHandler(async (req, res) => {
  const resultat = await membreService.modifier(req.params.id, req.body);
  res.status(200).json({
    succes: true,
    message: 'Fiche du membre mise à jour.',
    donnees: resultat,
  });
});

const changerStatut = asyncHandler(async (req, res) => {
  const resultat = await membreService.changerStatut(req.params.id, req.body.statut);
  res.status(200).json({
    succes: true,
    message:
      req.body.statut === 'SUSPENDU'
        ? 'Membre suspendu avec succès.'
        : 'Membre réactivé avec succès.',
    donnees: resultat,
  });
});

const supprimer = asyncHandler(async (req, res) => {
  const resultat = await membreService.supprimer(req.params.id);
  res.status(200).json({ succes: true, message: resultat.message, donnees: resultat });
});

const espaceMoi = asyncHandler(async (req, res) => {
  const resultat = await membreService.espaceMembre(req.utilisateur.id);
  res.status(200).json({ succes: true, donnees: resultat });
});

const mesAcces = asyncHandler(async (req, res) => {
  const limite = Number.parseInt(req.query.limite, 10) || 30;
  const resultat = await membreService.accesMembre(req.utilisateur.id, limite);
  res.status(200).json({ succes: true, donnees: resultat });
});

module.exports = { lister, obtenir, creer, modifier, changerStatut, supprimer, espaceMoi, mesAcces };
