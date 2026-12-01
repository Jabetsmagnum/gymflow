// Validation des abonnements et paiements
const { z, uuid, pagination, dateIso } = require('./commun.validator');

const modePaiement = z.enum(['ESPECES', 'MOBILE_MONEY', 'CARTE'], {
  errorMap: () => ({ message: 'Mode de paiement invalide.' }),
});

const schemaCreationAbonnement = z.object({
  membreId: uuid,
  planId: uuid,
  modePaiement,
  dateDebut: dateIso.optional(),
  montantPaye: z.coerce.number().min(0, 'Le montant ne peut pas être négatif.').optional(),
});

const schemaRenouvellement = z.object({
  planId: uuid.optional(),
  modePaiement: modePaiement.optional(),
  montantPaye: z.coerce.number().min(0, 'Le montant ne peut pas être négatif.').optional(),
});

const schemaRechercheAbonnements = z.object({
  membre_id: uuid.optional(),
  plan_id: uuid.optional(),
  statut: z.enum(['EN_COURS', 'EXPIRE', 'ANNULE']).optional(),
  page: pagination.page,
  limite: pagination.limite,
});

module.exports = {
  schemaCreationAbonnement,
  schemaRenouvellement,
  schemaRechercheAbonnements,
};
