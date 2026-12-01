// Validation des formules d'abonnement
const { z } = require('./commun.validator');

const schemaCreationPlan = z.object({
  nom: z.string().trim().min(2, 'Le nom de la formule est obligatoire.').max(80),
  description: z.string().trim().max(1000, 'Description trop longue.').optional().nullable(),
  dureeJours: z.coerce
    .number()
    .int('La durée doit être un nombre entier.')
    .min(1, 'La durée doit être au moins 1 jour.')
    .max(3650, 'La durée ne peut pas dépasser 3650 jours.'),
  prix: z.coerce
    .number()
    .min(0, 'Le prix ne peut pas être négatif.')
    .max(100000000, 'Prix trop élevé.'),
  accesIllimite: z.boolean().optional(),
});

const schemaModificationPlan = schemaCreationPlan.partial().refine(
  (donnees) => Object.values(donnees).some((valeur) => valeur !== undefined),
  { message: 'Aucune donnée à modifier.' },
);

module.exports = { schemaCreationPlan, schemaModificationPlan };
