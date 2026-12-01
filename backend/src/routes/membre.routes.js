// Routes de gestion des membres
const express = require('express');
const membreController = require('../controllers/membre.controller');
const validate = require('../middlewares/validate.middleware');
const { verifyToken, authorizeRoles } = require('../middlewares/auth.middleware');
const {
  schemaCreationMembre,
  schemaModificationMembre,
  schemaChangementStatut,
  schemaRechercheMembres,
  schemaParametreMembre,
} = require('../validators/membre.validator');

const router = express.Router();
const staff = authorizeRoles('ADMIN', 'RECEPTIONNISTE');

router.use(verifyToken);

// Espace personnel du membre (doit être déclaré avant /:id)
router.get('/moi/espace', authorizeRoles('MEMBRE'), membreController.espaceMoi);
router.get('/moi/acces', authorizeRoles('MEMBRE'), membreController.mesAcces);

router.get('/', staff, validate(schemaRechercheMembres, 'query'), membreController.lister);
router.post('/', staff, validate(schemaCreationMembre), membreController.creer);

router.get('/:id', staff, validate(schemaParametreMembre, 'params'), membreController.obtenir);
router.put(
  '/:id',
  staff,
  validate(schemaParametreMembre, 'params'),
  validate(schemaModificationMembre),
  membreController.modifier,
);
router.patch(
  '/:id/statut',
  staff,
  validate(schemaParametreMembre, 'params'),
  validate(schemaChangementStatut),
  membreController.changerStatut,
);
router.delete(
  '/:id',
  authorizeRoles('ADMIN'),
  validate(schemaParametreMembre, 'params'),
  membreController.supprimer,
);

module.exports = router;
