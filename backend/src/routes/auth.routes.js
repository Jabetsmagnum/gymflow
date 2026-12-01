// Routes publiques et authentifiées
const express = require('express');
const authController = require('../controllers/auth.controller');
const validate = require('../middlewares/validate.middleware');
const { verifyToken } = require('../middlewares/auth.middleware');
const { schemaConnexion, schemaInscription } = require('../validators/auth.validator');

const router = express.Router();

router.post('/register', validate(schemaInscription), authController.inscrire);
router.post('/login', validate(schemaConnexion), authController.connecter);
router.get('/me', verifyToken, authController.profil);

module.exports = router;
