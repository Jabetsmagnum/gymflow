// Routes du contrôle d'accès
const express = require('express');
const accesController = require('../controllers/acces.controller');
const validate = require('../middlewares/validate.middleware');
const { verifyToken, authorizeRoles } = require('../middlewares/auth.middleware');
const {
  schemaVerificationAcces,
  schemaHistoriqueAcces,
} = require('../validators/acces.validator');

const router = express.Router();
const staff = authorizeRoles('ADMIN', 'RECEPTIONNISTE');

router.use(verifyToken);

router.post('/verifier', staff, validate(schemaVerificationAcces), accesController.verifier);
router.get(
  '/historique',
  staff,
  validate(schemaHistoriqueAcces, 'query'),
  accesController.historique,
);

module.exports = router;
