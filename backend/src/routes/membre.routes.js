// Routes de gestion des membres (réservées à l'ADMIN)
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
const admin = authorizeRoles('ADMIN');

router.use(verifyToken);

// Espace personnel du membre (doit être déclaré avant /:id)
router.get('/moi/espace', authorizeRoles('MEMBRE'), membreController.espaceMoi);
router.get('/moi/acces', authorizeRoles('MEMBRE'), membreController.mesAcces);

router.get('/', admin, validate(schemaRechercheMembres, 'query'), membreController.lister);
router.post('/', admin, validate(schemaCreationMembre), membreController.creer);

router.get('/:id', admin, validate(schemaParametreMembre, 'params'), membreController.obtenir);
router.put(
  '/:id',
  admin,
  validate(schemaParametreMembre, 'params'),
  validate(schemaModificationMembre),
  membreController.modifier,
);
router.patch(
  '/:id/statut',
  admin,
  validate(schemaParametreMembre, 'params'),
  validate(schemaChangementStatut),
  membreController.changerStatut,
);
router.delete(
  '/:id',
  admin,
  validate(schemaParametreMembre, 'params'),
  membreController.supprimer,
);

module.exports = router;
