// Utilitaires de dates (format ISO AAAA-MM-JJ, sans décalage de fuseau)
function aujourdhuiIso() {
  return new Date().toISOString().slice(0, 10);
}

function estDateIso(valeur) {
  if (typeof valeur !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(valeur)) return false;
  const date = new Date(`${valeur}T00:00:00Z`);
  return !Number.isNaN(date.getTime()) && date.toISOString().slice(0, 10) === valeur;
}

function ajouterJours(dateIso, jours) {
  const date = new Date(`${dateIso}T00:00:00Z`);
  date.setUTCDate(date.getUTCDate() + Number(jours));
  return date.toISOString().slice(0, 10);
}

function differenceEnJours(dateDebutIso, dateFinIso) {
  const debut = new Date(`${dateDebutIso}T00:00:00Z`).getTime();
  const fin = new Date(`${dateFinIso}T00:00:00Z`).getTime();
  return Math.round((fin - debut) / 86400000);
}

module.exports = { aujourdhuiIso, estDateIso, ajouterJours, differenceEnJours };
