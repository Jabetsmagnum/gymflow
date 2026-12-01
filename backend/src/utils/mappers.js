// Transformation des lignes SQL en objets JSON destinés à l'API (camelCase)
function mapperUtilisateur(ligne) {
  if (!ligne) return null;
  return {
    id: ligne.id,
    nomComplet: ligne.nom_complet,
    email: ligne.email,
    role: ligne.role,
    actif: ligne.actif,
    creeLe: ligne.cree_le,
  };
}

function mapperMembre(ligne) {
  if (!ligne) return null;
  const joursRestants =
    ligne.jours_restants === null || ligne.jours_restants === undefined
      ? null
      : Number(ligne.jours_restants);

  return {
    id: ligne.id,
    userId: ligne.user_id,
    matricule: ligne.matricule,
    nom: ligne.nom,
    prenom: ligne.prenom,
    nomComplet: `${ligne.prenom} ${ligne.nom}`,
    telephone: ligne.telephone,
    email: ligne.email,
    photoUrl: ligne.photo_url,
    qrCodeToken: ligne.qr_code_token,
    statut: ligne.statut,
    dateInscription: ligne.date_inscription,
    creeLe: ligne.cree_le,
    planActuel: ligne.plan_id
      ? {
          id: ligne.plan_id,
          nom: ligne.plan_nom,
        }
      : null,
    abonnementActuel: ligne.abonnement_id
      ? {
          id: ligne.abonnement_id,
          planId: ligne.plan_id,
          planNom: ligne.plan_nom,
          dateDebut: ligne.abonnement_date_debut,
          dateFin: ligne.abonnement_date_fin,
          statut: ligne.abonnement_statut,
          joursRestants,
          dureeJours: Number(ligne.duree_jours),
        }
      : null,
  };
}

function mapperAbonnement(ligne) {
  if (!ligne) return null;
  return {
    id: ligne.id,
    membreId: ligne.membre_id,
    membreNomComplet: ligne.membre_nom_complet,
    membreMatricule: ligne.membre_matricule,
    membrePhotoUrl: ligne.membre_photo_url || null,
    planId: ligne.plan_id,
    planNom: ligne.plan_nom,
    dureeJours: Number(ligne.duree_jours),
    dateDebut: ligne.date_debut,
    dateFin: ligne.date_fin,
    montantPaye: Number(ligne.montant_paye),
    modePaiement: ligne.mode_paiement,
    statut: ligne.statut,
    enregistrePar: ligne.enregistre_par,
    enregistreParNom: ligne.enregistre_par_nom || null,
    creeLe: ligne.cree_le,
  };
}

function mapperLogAcces(ligne) {
  if (!ligne) return null;
  return {
    id: ligne.id,
    membreId: ligne.membre_id,
    membreNomComplet: ligne.membre_nom_complet || null,
    membreMatricule: ligne.membre_matricule || null,
    photoUrl: ligne.photo_url || null,
    identifiantTente: ligne.identifiant_tente || null,
    dateHeurePassage: ligne.date_heure_passage,
    statutAcces: ligne.statut_acces,
    motifRefus: ligne.motif_refus || null,
    verifieParNom: ligne.verifie_par_nom || null,
  };
}

function mapperPlan(ligne) {
  if (!ligne) return null;
  return {
    id: ligne.id,
    nom: ligne.nom,
    description: ligne.description,
    dureeJours: Number(ligne.duree_jours),
    prix: Number(ligne.prix),
    accesIllimite: ligne.acces_illimite,
    nombreAbonnes: ligne.nombre_abonnes === undefined ? 0 : Number(ligne.nombre_abonnes),
    creeLe: ligne.cree_le,
  };
}

function mapperAlerte(ligne) {
  if (!ligne) return null;
  return {
    membreId: ligne.membre_id,
    abonnementId: ligne.abonnement_id,
    matricule: ligne.matricule,
    nomComplet: ligne.nom_complet,
    telephone: ligne.telephone,
    photoUrl: ligne.photo_url,
    planNom: ligne.plan_nom,
    dateFin: ligne.date_fin,
    joursRestants: Number(ligne.jours_restants),
    statutMembre: ligne.statut,
  };
}

module.exports = {
  mapperUtilisateur,
  mapperMembre,
  mapperAbonnement,
  mapperLogAcces,
  mapperPlan,
  mapperAlerte,
};
