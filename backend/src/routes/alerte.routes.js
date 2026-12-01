// Routes des alertes d'expiration
const express = require('express');
const alerteController = require('../controllers/alerte.controller');
const validate = require('../middlewares/validate.middleware');
const { verifyToken, authorizeRoles } = require('../middlewares/auth.middleware');
const { schemaAlerteExpirations } = require('../validators/acces.validator');

const router = express.Router();
const staff = authorizeRoles('ADMIN', 'RECEPTIONNISTE');

router.use(verifyToken);
router.get(
  '/expirations',
  staff,
  validate(schemaAlerteExpirations, 'query'),
  alerteController.expirations,
);
router.get('/resume', staff, alerteController.resume);

module.exports = router;
