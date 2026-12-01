// Routes des formules d'abonnement
const express = require('express');
const planController = require('../controllers/plan.controller');
const validate = require('../middlewares/validate.middleware');
const { verifyToken, authorizeRoles } = require('../middlewares/auth.middleware');
const { schemaCreationPlan, schemaModificationPlan } = require('../validators/plan.validator');
const { idParam } = require('../validators/commun.validator');

const router = express.Router();
router.use(verifyToken);

router.get('/', planController.lister);
router.get('/:id', validate(idParam, 'params'), planController.obtenir);

router.post('/', authorizeRoles('ADMIN'), validate(schemaCreationPlan), planController.creer);
router.put(
  '/:id',
  authorizeRoles('ADMIN'),
  validate(idParam, 'params'),
  validate(schemaModificationPlan),
  planController.modifier,
);
router.delete(
  '/:id',
  authorizeRoles('ADMIN'),
  validate(idParam, 'params'),
  planController.supprimer,
);

module.exports = router;
