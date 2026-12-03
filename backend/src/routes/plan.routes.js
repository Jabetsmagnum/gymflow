// Routes des formules d'abonnement (lecture du personnel et des membres, mutations ADMIN)
const express = require('express');
const planController = require('../controllers/plan.controller');
const validate = require('../middlewares/validate.middleware');
const { verifyToken, authorizeRoles } = require('../middlewares/auth.middleware');
const { schemaCreationPlan, schemaModificationPlan } = require('../validators/plan.validator');
const { idParam } = require('../validators/commun.validator');

const router = express.Router();
const lecture = authorizeRoles('ADMIN', 'RECEPTIONNISTE', 'MEMBRE');
router.use(verifyToken);

router.get('/', lecture, planController.lister);
router.get('/:id', lecture, validate(idParam, 'params'), planController.obtenir);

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
