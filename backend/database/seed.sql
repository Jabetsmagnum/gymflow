-- =====================================================================
-- GOGYM - Initialisation de la base
-- Réinitialise toutes les données. Aucun compte n'est créé : le premier
-- lancement de l'application propose de créer le compte administrateur.
-- Exécution : psql -U postgres -d gymflow -f database/seed.sql
-- =====================================================================

-- Réinitialisation destructive des données métier
TRUNCATE TABLE logs_acces, abonnements, membres, plans_abonnement, users RESTART IDENTITY CASCADE;
