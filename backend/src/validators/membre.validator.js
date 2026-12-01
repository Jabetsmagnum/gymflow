// Validation des routes de gestion des membres
const { z, uuid, email, pagination, dateIso, texteOptionnel } = require('./commun.validator');

const TYPES_PHOTO = new Set(['jpeg', 'jpg', 'png', 'webp']);

function estPhotoValide(valeur) {
  if (valeur.startsWith('data:image/')) {
    const separateur = valeur.indexOf(';base64,');
    if (separateur <= 'data:image/'.length) return false;
    const type = valeur.slice('data:image/'.length, separateur).toLowerCase();
    if (!TYPES_PHOTO.has(type)) return false;
    return valeur.length > separateur + 7;
  }

  try {
    const url = new URL(valeur);
    return url.protocol === 'http:' || url.protocol === 'https:';
  } catch {
    return false;
  }
}

const photoMembre = texteOptionnel(
  z
    .string()
    .trim()
    .max(5_000_000, 'La photo est trop volumineuse (5 Mo maximum).')
    .refine(estPhotoValide, 'Photo invalide. Choisissez une image depuis la galerie.'),
);

const schemaCreationMembre = z.object({
  nom: z.string().trim().min(2, 'Le nom est obligatoire.').max(80, 'Nom trop long.'),
  prenom: z.string().trim().min(2, 'Le prénom est obligatoire.').max(80, 'Prénom trop long.'),
  telephone: z
    .string()
    .trim()
    .regex(/^[0-9+\s().-]{6,30}$/, 'Numéro de téléphone invalide.'),
  email: texteOptionnel(email),
  photoUrl: photoMembre,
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
    photoUrl: photoMembre,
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
