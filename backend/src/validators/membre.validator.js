// Validation des routes de gestion des membres
const { z, uuid, email, pagination, dateIso, texteOptionnel } = require('./commun.validator');

const schemaCreationMembre = z.object({
  nom: z.string().trim().min(2, 'Le nom est obligatoire.').max(80, 'Nom trop long.'),
  prenom: z.string().trim().min(2, 'Le prénom est obligatoire.').max(80, 'Prénom trop long.'),
  telephone: z
    .string()
    .trim()
    .regex(/^[0-9+\s().-]{6,30}$/, 'Numéro de téléphone invalide.'),
  email: texteOptionnel(email),
  photoUrl: texteOptionnel(z.string().trim().url('URL de photo invalide.').max(500)),
  dateInscription: dateIso.optional(),
});

const schemaModificationMembre = z
  .object({
    nom: z.string().trim().min(2, 'Le nom est obligatoire.').max(80).optional(),
    prenom: z.string().trim().min(2, 'Le prénom est obligatoire.').max(80).optional(),
    telephone: z
      .string()
      .trim()
      .regex(/^[0-9+\s().-]{6,30}$/, 'Numéro de téléphone invalide.')
      .optional(),
    email: texteOptionnel(email),
    photoUrl: texteOptionnel(z.string().trim().url('URL de photo invalide.').max(500)),
  })
  .refine((donnees) => Object.values(donnees).some((valeur) => valeur !== undefined), {
    message: 'Aucune donnée à modifier.',
  });

const schemaChangementStatut = z.object({
  statut: z.enum(['ACTIF', 'SUSPENDU'], {
    errorMap: () => ({ message: 'Le statut doit être ACTIF ou SUSPENDU.' }),
  }),
});

const schemaRechercheMembres = z.object({
  search: z.string().trim().max(120).optional(),
  statut: z
    .enum(['ACTIF', 'EXPIRE', 'SUSPENDU', 'BIENTOT_EXPIRE'], {
      errorMap: () => ({ message: 'Filtre de statut invalide.' }),
    })
    .optional(),
  plan_id: uuid.optional(),
  ...pagination,
});

const schemaParametreMembre = z.object({ id: uuid });

module.exports = {
  schemaCreationMembre,
  schemaModificationMembre,
  schemaChangementStatut,
  schemaRechercheMembres,
  schemaParametreMembre,
};
