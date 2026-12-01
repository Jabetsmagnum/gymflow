// Routes du tableau de bord
const express = require('express');
const dashboardController = require('../controllers/dashboard.controller');
const { verifyToken, authorizeRoles } = require('../middlewares/auth.middleware');

const router = express.Router();
router.use(verifyToken);

router.get(
  '/stats',
  authorizeRoles('ADMIN', 'RECEPTIONNISTE'),
  dashboardController.statistiques,
);
router.get('/rapport', authorizeRoles('ADMIN'), dashboardController.rapportGlobal);

module.exports = router;
