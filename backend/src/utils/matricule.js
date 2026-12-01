// Génération du matricule séquentiel : GYM-AAAA-001
async function genererMatricule(client) {
  const annee = new Date().getFullYear();
  const prefixe = `GYM-${annee}-`;

  // Verrou transactionnel pour éviter deux matricules identiques en cas d'inscriptions simultanées.
  await client.query("SELECT pg_advisory_xact_lock(hashtext('gymflow_matricule'))");

  const resultat = await client.query(
    `SELECT matricule
       FROM membres
      WHERE matricule LIKE $1
      ORDER BY matricule DESC
      LIMIT 1`,
    [`${prefixe}%`],
  );

  let sequence = 1;
  if (resultat.rowCount > 0) {
    const numero = Number.parseInt(resultat.rows[0].matricule.slice(prefixe.length), 10);
    if (Number.isFinite(numero)) sequence = numero + 1;
  }

  return `${prefixe}${String(sequence).padStart(3, '0')}`;
}

module.exports = { genererMatricule };
