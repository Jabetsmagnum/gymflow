-- =====================================================================
-- GYMFLOW - Initialisation de la base
-- Crée uniquement le compte administrateur initial.
-- Mot de passe : Passer@123, à modifier après la première connexion.
-- Exécution : psql -U postgres -d gymflow -f database/seed.sql
-- Aucune formule, aucun membre, aucun abonnement et aucun passage
-- ne sont créés : les données réelles sont saisies dans l'application.
-- =====================================================================

-- Réinitialisation destructive des données métier
TRUNCATE TABLE logs_acces, abonnements, membres, plans_abonnement, users RESTART IDENTITY CASCADE;

-- ---------------------------------------------------------------------
-- Compte administrateur initial (hash bcrypt de « Passer@123 », 10 rounds)
-- ---------------------------------------------------------------------
INSERT INTO users (id, nom_complet, email, mot_de_passe_hash, role, actif) VALUES
('11111111-1111-4111-8111-111111111111', 'Administrateur GymFlow', 'admin@gymflow.cm',
 '$2a$10$NUksfF7X7a3iZ6BwueuEd.TCm.oMDQV0.Sy4r17ICpvv5HmW1Zpui', 'ADMIN', TRUE);
