// Routes des alertes d'expiration (réservées à l'ADMIN)
const express = require('express');
const alerteController = require('../controllers/alerte.controller');
const validate = require('../middlewares/validate.middleware');
const { verifyToken, authorizeRoles } = require('../middlewares/auth.middleware');
const { schemaAlerteExpirations } = require('../validators/acces.validator');

const router = express.Router();

router.use(verifyToken, authorizeRoles('ADMIN'));
router.get(
  '/expirations',
  validate(schemaAlerteExpirations, 'query'),
  alerteController.expirations,
);
router.get('/resume', alerteController.resume);

module.exports = router;
