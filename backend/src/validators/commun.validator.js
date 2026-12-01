// Schémas de validation communs (Zod)
const { z } = require('zod');

// Traduction française des messages générés automatiquement par Zod.
// Les messages explicites fournis dans les schémas restent prioritaires.
z.setErrorMap((probleme) => {
  switch (probleme.code) {
    case 'invalid_type':
      return {
        message:
          probleme.received === 'undefined'
            ? 'Ce champ est obligatoire.'
            : 'Le type de cette valeur est invalide.',
      };
    case 'too_small':
      return { message: `La valeur est trop petite (minimum : ${probleme.minimum}).` };
    case 'too_big':
      return { message: `La valeur est trop grande (maximum : ${probleme.maximum}).` };
    case 'invalid_enum_value':
      return {
        message: `Valeur invalide. Valeurs autorisées : ${probleme.options.join(', ')}.`,
      };
    case 'invalid_string':
      return { message: 'Format de valeur invalide.' };
    case 'invalid_date':
      return { message: 'Date invalide.' };
    case 'not_finite':
      return { message: 'Le nombre doit être une valeur finie.' };
    default:
      return { message: 'Valeur invalide.' };
  }
});

const uuid = z.string().uuid('Identifiant invalide.');
const email = z.string().trim().max(160, 'Adresse email trop longue.').email('Adresse email invalide.');
const motDePasse = z
  .string()
  .min(8, 'Le mot de passe doit contenir au moins 8 caractères.')
  .max(72, 'Le mot de passe ne peut pas dépasser 72 caractères.');

const pagination = {
  page: z.coerce.number().int().min(1).default(1),
  limite: z.coerce.number().int().min(1).max(100).default(20),
};

const idParam = z.object({ id: uuid });

const dateIso = z
  .string()
  .regex(/^\d{4}-\d{2}-\d{2}$/, 'La date doit être au format AAAA-MM-JJ.')
  .refine((valeur) => {
    const date = new Date(`${valeur}T00:00:00Z`);
    return !Number.isNaN(date.getTime()) && date.toISOString().slice(0, 10) === valeur;
  }, 'Date invalide.');

const texteOptionnel = (schema) =>
  z.preprocess((valeur) => {
    if (valeur === undefined) return undefined;
    if (valeur === null || valeur === '') return null;
    return valeur;
  }, schema.nullable().optional());

module.exports = { z, uuid, email, motDePasse, pagination, idParam, dateIso, texteOptionnel };
