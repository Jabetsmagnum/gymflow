// Routes de gestion des utilisateurs (réservées à l'ADMIN)
const express = require('express');
const utilisateurController = require('../controllers/utilisateur.controller');
const validate = require('../middlewares/validate.middleware');
const { verifyToken, authorizeRoles } = require('../middlewares/auth.middleware');
const {
  schemaCreationUtilisateur,
  schemaModificationUtilisateur,
  schemaRechercheUtilisateurs,
  schemaParametreUtilisateur,
} = require('../validators/utilisateur.validator');

const router = express.Router();
router.use(verifyToken, authorizeRoles('ADMIN'));

router.get(
  '/',
  validate(schemaRechercheUtilisateurs, 'query'),
  utilisateurController.lister,
);
router.post('/', validate(schemaCreationUtilisateur), utilisateurController.creer);
router.put(
  '/:id',
  validate(schemaParametreUtilisateur, 'params'),
  validate(schemaModificationUtilisateur),
  utilisateurController.modifier,
);
router.delete(
  '/:id',
  validate(schemaParametreUtilisateur, 'params'),
  utilisateurController.supprimer,
);

module.exports = router;
