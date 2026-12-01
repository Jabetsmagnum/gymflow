// Validation des routes d'authentification
const { z, email, motDePasse } = require('./commun.validator');

const schemaConnexion = z.object({
  email,
  motDePasse: z.string().min(1, 'Le mot de passe est obligatoire.'),
});

const schemaInitialisation = z.object({
  nomComplet: z
    .string()
    .trim()
    .min(2, 'Le nom complet doit contenir au moins 2 caractères.')
    .max(120, 'Le nom complet ne peut pas dépasser 120 caractères.'),
  email,
  motDePasse,
});

module.exports = { schemaConnexion, schemaInitialisation };
