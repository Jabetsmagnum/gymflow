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
const scan = authorizeRoles('ADMIN', 'RECEPTIONNISTE');

router.use(verifyToken);

// Seule action autorisée à la réception : vérifier un badge et journaliser le passage.
router.post('/verifier', scan, validate(schemaVerificationAcces), accesController.verifier);
router.get(
  '/historique',
  authorizeRoles('ADMIN'),
  validate(schemaHistoriqueAcces, 'query'),
  accesController.historique,
);

module.exports = router;
