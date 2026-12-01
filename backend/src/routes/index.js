// Point d'entrée des routes /api/v1
const express = require('express');

const authRoutes = require('./auth.routes');
const membreRoutes = require('./membre.routes');
const planRoutes = require('./plan.routes');
const abonnementRoutes = require('./abonnement.routes');
const accesRoutes = require('./acces.routes');
const alerteRoutes = require('./alerte.routes');
const dashboardRoutes = require('./dashboard.routes');
const utilisateurRoutes = require('./utilisateur.routes');

const router = express.Router();

router.use('/auth', authRoutes);
router.use('/membres', membreRoutes);
router.use('/plans', planRoutes);
router.use('/abonnements', abonnementRoutes);
router.use('/acces', accesRoutes);
router.use('/alertes', alerteRoutes);
router.use('/dashboard', dashboardRoutes);
router.use('/utilisateurs', utilisateurRoutes);

module.exports = router;
