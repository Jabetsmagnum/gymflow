// Enveloppe les contrôleurs asynchrones pour transmettre les erreurs à Express
const asyncHandler = (gestionnaire) => (req, res, next) => {
  Promise.resolve(gestionnaire(req, res, next)).catch(next);
};

module.exports = asyncHandler;
