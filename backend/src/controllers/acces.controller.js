// Contrôleur : contrôle d'accès
const asyncHandler = require('../utils/asyncHandler');
const accesService = require('../services/acces.service');

const verifier = asyncHandler(async (req, res) => {
  const resultat = await accesService.verifier(
    {
      qrCodeToken: req.body.qrCodeToken || req.body.qr_code_token,
      matricule: req.body.matricule,
    },
    req.utilisateur.id,
  );

  res.status(200).json({
    succes: true,
    message: resultat.autorise ? 'Accès autorisé.' : 'Accès refusé.',
    donnees: resultat,
  });
});

const historique = asyncHandler(async (req, res) => {
  const resultat = await accesService.historique(req.queryValide);
  res.status(200).json({
    succes: true,
    donnees: resultat.donnees,
    pagination: resultat.pagination,
  });
});

module.exports = { verifier, historique };
