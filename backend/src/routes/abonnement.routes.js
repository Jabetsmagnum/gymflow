// Routes des abonnements (réservées à l'ADMIN)
const express = require('express');
const abonnementController = require('../controllers/abonnement.controller');
const validate = require('../middlewares/validate.middleware');
const { verifyToken, authorizeRoles } = require('../middlewares/auth.middleware');
const {
  schemaCreationAbonnement,
  schemaRenouvellement,
  schemaRechercheAbonnements,
} = require('../validators/abonnement.validator');
const { idParam } = require('../validators/commun.validator');

const router = express.Router();
const admin = authorizeRoles('ADMIN');

router.use(verifyToken);

router.get('/', admin, validate(schemaRechercheAbonnements, 'query'), abonnementController.lister);
router.post('/', admin, validate(schemaCreationAbonnement), abonnementController.creer);
router.get('/:id', admin, validate(idParam, 'params'), abonnementController.obtenir);
router.post(
  '/:id/renouveler',
  admin,
  validate(idParam, 'params'),
  validate(schemaRenouvellement),
  abonnementController.renouveler,
);
router.patch(
  '/:id/annuler',
  admin,
  validate(idParam, 'params'),
  abonnementController.annuler,
);
router.delete(
  '/:id',
  admin,
  validate(idParam, 'params'),
  abonnementController.supprimer,
);

module.exports = router;
