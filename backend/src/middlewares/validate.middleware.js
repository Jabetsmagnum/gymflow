// Validation générique des corps, requêtes et paramètres avec Zod
function validate(schema, source = 'body') {
  return (req, res, next) => {
    const resultat = schema.safeParse(req[source]);

    if (!resultat.success) {
      const erreurs = resultat.error.issues.map((probleme) => ({
        champ: probleme.path.join('.') || source,
        message: probleme.message,
      }));
      return res.status(422).json({
        succes: false,
        message: 'Les données envoyées sont invalides.',
        erreurs,
      });
    }

    if (source === 'query') {
      // req.query peut être en lecture seule selon la version d'Express
      req.queryValide = resultat.data;
    } else if (source === 'params') {
      req.paramsValides = resultat.data;
    } else {
      req.body = resultat.data;
    }

    return next();
  };
}

module.exports = validate;
