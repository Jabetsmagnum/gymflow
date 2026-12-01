// Validation de la gestion des comptes utilisateurs (ADMIN)
const { z, uuid, email, motDePasse, pagination } = require('./commun.validator');

const schemaCreationUtilisateur = z.object({
  nomComplet: z.string().trim().min(2, 'Le nom complet est obligatoire.').max(120),
  email,
  motDePasse,
  role: z.enum(['ADMIN', 'RECEPTIONNISTE', 'MEMBRE'], {
    errorMap: () => ({ message: 'Rôle invalide.' }),
  }),
});

const schemaModificationUtilisateur = z
  .object({
    nomComplet: z.string().trim().min(2, 'Le nom complet est obligatoire.').max(120).optional(),
    email: email.optional(),
    role: z.enum(['ADMIN', 'RECEPTIONNISTE', 'MEMBRE']).optional(),
    actif: z.boolean().optional(),
  })
  .refine((donnees) => Object.values(donnees).some((valeur) => valeur !== undefined), {
    message: 'Aucune donnée à modifier.',
  });

const schemaRechercheUtilisateurs = z.object({
  search: z.string().trim().max(120).optional(),
  role: z.enum(['ADMIN', 'RECEPTIONNISTE', 'MEMBRE']).optional(),
  actif: z
    .enum(['true', 'false'])
    .transform((valeur) => valeur === 'true')
    .optional(),
  page: pagination.page,
  limite: pagination.limite,
});

const schemaParametreUtilisateur = z.object({ id: uuid });

module.exports = {
  schemaCreationUtilisateur,
  schemaModificationUtilisateur,
  schemaRechercheUtilisateurs,
  schemaParametreUtilisateur,
};
