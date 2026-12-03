// Routes des abonnements : souscription et renouvellement pour le personnel,
// annulation, suppression et consultation globale réservées à l'ADMIN.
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
const personnel = authorizeRoles('ADMIN', 'RECEPTIONNISTE');

router.use(verifyToken);

router.get('/', admin, validate(schemaRechercheAbonnements, 'query'), abonnementController.lister);
router.post('/', personnel, validate(schemaCreationAbonnement), abonnementController.creer);
router.get('/:id', admin, validate(idParam, 'params'), abonnementController.obtenir);
router.post(
  '/:id/renouveler',
  personnel,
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
