// Routes du tableau de bord (réservées à l'ADMIN)
const express = require('express');
const dashboardController = require('../controllers/dashboard.controller');
const { verifyToken, authorizeRoles } = require('../middlewares/auth.middleware');

const router = express.Router();
router.use(verifyToken, authorizeRoles('ADMIN'));

router.get('/stats', dashboardController.statistiques);
router.get('/rapport', dashboardController.rapportGlobal);

module.exports = router;
