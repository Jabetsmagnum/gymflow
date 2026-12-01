// Validation du contrôle d'accès et de l'historique
const { z, uuid, pagination, dateIso } = require('./commun.validator');

const schemaVerificationAcces = z
  .object({
    qrCodeToken: uuid.optional(),
    qr_code_token: uuid.optional(),
    matricule: z.string().trim().min(3, 'Matricule invalide.').max(20).optional(),
  })
  .refine((donnees) => Boolean(donnees.qrCodeToken || donnees.qr_code_token || donnees.matricule), {
    message: 'Fournissez un QR code ou un matricule.',
    path: ['qr_code_token'],
  });

const schemaHistoriqueAcces = z.object({
  date_debut: dateIso.optional(),
  date_fin: dateIso.optional(),
  membre_id: uuid.optional(),
  statut: z.enum(['AUTORISE', 'REFUSE']).optional(),
  page: pagination.page,
  limite: pagination.limite,
});

const schemaAlerteExpirations = z.object({
  jours: z.coerce.number().int().min(1).max(365).default(7),
  jours_expires: z.coerce.number().int().min(1).max(365).default(30),
});

module.exports = { schemaVerificationAcces, schemaHistoriqueAcces, schemaAlerteExpirations };
