-- =====================================================================
-- GYMFLOW - Données de démonstration
-- Mot de passe commun à tous les comptes : Passer@123
-- Exécution : psql -U postgres -d gymflow -f database/seed.sql
-- =====================================================================

TRUNCATE TABLE logs_acces, abonnements, membres, plans_abonnement, users RESTART IDENTITY CASCADE;

-- ---------------------------------------------------------------------
-- Comptes utilisateurs (hash bcrypt de « Passer@123 », 10 rounds)
-- ---------------------------------------------------------------------
INSERT INTO users (id, nom_complet, email, mot_de_passe_hash, role, actif) VALUES
('11111111-1111-4111-8111-111111111111', 'Administrateur GymFlow', 'admin@gymflow.cm',
 '$2a$10$NUksfF7X7a3iZ6BwueuEd.TCm.oMDQV0.Sy4r17ICpvv5HmW1Zpui', 'ADMIN', TRUE),
('22222222-2222-4222-8222-222222222222', 'Ariane Mbida', 'reception@gymflow.cm',
 '$2a$10$NUksfF7X7a3iZ6BwueuEd.TCm.oMDQV0.Sy4r17ICpvv5HmW1Zpui', 'RECEPTIONNISTE', TRUE),
('33333333-3333-4333-8333-333333333333', 'Alain Fokou', 'membre@gymflow.cm',
 '$2a$10$NUksfF7X7a3iZ6BwueuEd.TCm.oMDQV0.Sy4r17ICpvv5HmW1Zpui', 'MEMBRE', TRUE),
('44444444-4444-4444-8444-444444444444', 'Yannick Atangana', 'reception2@gymflow.cm',
 '$2a$10$NUksfF7X7a3iZ6BwueuEd.TCm.oMDQV0.Sy4r17ICpvv5HmW1Zpui', 'RECEPTIONNISTE', TRUE);

-- ---------------------------------------------------------------------
-- Formules d'abonnement (prix en FCFA)
-- ---------------------------------------------------------------------
INSERT INTO plans_abonnement (id, nom, description, duree_jours, prix, acces_illimite) VALUES
('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', 'Mensuel Standard',
 'Accès libre à la salle de musculation et au cardio pendant 30 jours.', 30, 15000.00, TRUE),
('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2', 'Trimestriel',
 'Trois mois d''accès illimité avec un suivi morphologique mensuel.', 90, 40000.00, TRUE),
('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa3', 'Annuel VIP',
 'Un an d''accès illimité, coaching personnalisé et accès aux cours collectifs.', 365, 120000.00, TRUE),
('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa4', 'Étudiant',
 'Formule 30 jours réservée aux étudiants, accès en heures creuses.', 30, 10000.00, FALSE);

-- ---------------------------------------------------------------------
-- Membres (18 adhérents avec des situations variées)
-- ---------------------------------------------------------------------
INSERT INTO membres (id, user_id, matricule, nom, prenom, telephone, email, photo_url, qr_code_token, statut, date_inscription) VALUES
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb001', '33333333-3333-4333-8333-333333333333', 'GYM-2026-001', 'Fokou', 'Alain', '690112233', 'membre@gymflow.cm', 'https://i.pravatar.cc/300?img=12', 'cccccccc-cccc-4ccc-8ccc-cccccccccc01', 'ACTIF', CURRENT_DATE - 320),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb002', NULL, 'GYM-2026-002', 'Ngo Mback', 'Bernadette', '691223344', 'bernadette.ngo@mail.cm', 'https://i.pravatar.cc/300?img=45', 'cccccccc-cccc-4ccc-8ccc-cccccccccc02', 'ACTIF', CURRENT_DATE - 120),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb003', NULL, 'GYM-2026-003', 'Eto''o', 'Charles', '692334455', 'charles.etoo@mail.cm', NULL, 'cccccccc-cccc-4ccc-8ccc-cccccccccc03', 'ACTIF', CURRENT_DATE - 95),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb004', NULL, 'GYM-2026-004', 'Mbarga', 'Diane', '693445566', 'diane.mbarga@mail.cm', 'https://i.pravatar.cc/300?img=32', 'cccccccc-cccc-4ccc-8ccc-cccccccccc04', 'ACTIF', CURRENT_DATE - 200),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb005', NULL, 'GYM-2026-005', 'Tchoumi', 'Éric', '694556677', 'eric.tchoumi@mail.cm', NULL, 'cccccccc-cccc-4ccc-8ccc-cccccccccc05', 'ACTIF', CURRENT_DATE - 60),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb006', NULL, 'GYM-2026-006', 'Ndjock', 'Florence', '695667788', 'florence.ndjock@mail.cm', 'https://i.pravatar.cc/300?img=47', 'cccccccc-cccc-4ccc-8ccc-cccccccccc06', 'EXPIRE', CURRENT_DATE - 150),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb007', NULL, 'GYM-2026-007', 'Kamga', 'Gaston', '696778899', 'gaston.kamga@mail.cm', NULL, 'cccccccc-cccc-4ccc-8ccc-cccccccccc07', 'EXPIRE', CURRENT_DATE - 240),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb008', NULL, 'GYM-2026-008', 'Abena', 'Hélène', '697889900', 'helene.abena@mail.cm', 'https://i.pravatar.cc/300?img=44', 'cccccccc-cccc-4ccc-8ccc-cccccccccc08', 'ACTIF', CURRENT_DATE - 30),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb009', NULL, 'GYM-2026-009', 'Sali', 'Ibrahim', '698990011', 'ibrahim.sali@mail.cm', NULL, 'cccccccc-cccc-4ccc-8ccc-cccccccccc09', 'ACTIF', CURRENT_DATE - 75),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb010', NULL, 'GYM-2026-010', 'Tchana', 'Josiane', '699001122', 'josiane.tchana@mail.cm', NULL, 'cccccccc-cccc-4ccc-8ccc-cccccccccc10', 'EXPIRE', CURRENT_DATE - 400),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb011', NULL, 'GYM-2026-011', 'Nkodo', 'Kevin', '690123456', 'kevin.nkodo@mail.cm', NULL, 'cccccccc-cccc-4ccc-8ccc-cccccccccc11', 'SUSPENDU', CURRENT_DATE - 180),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb012', NULL, 'GYM-2026-012', 'Mballa', 'Linda', '691234567', 'linda.mballa@mail.cm', 'https://i.pravatar.cc/300?img=25', 'cccccccc-cccc-4ccc-8ccc-cccccccccc12', 'ACTIF', CURRENT_DATE - 90),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb013', NULL, 'GYM-2026-013', 'Owona', 'Marc', '692345678', 'marc.owona@mail.cm', NULL, 'cccccccc-cccc-4ccc-8ccc-cccccccccc13', 'EXPIRE', CURRENT_DATE - 15),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb014', NULL, 'GYM-2026-014', 'Fouda', 'Nadège', '693456789', 'nadege.fouda@mail.cm', 'https://i.pravatar.cc/300?img=16', 'cccccccc-cccc-4ccc-8ccc-cccccccccc14', 'ACTIF', CURRENT_DATE - 29),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb015', NULL, 'GYM-2026-015', 'Biya', 'Oscar', '694567890', 'oscar.biya@mail.cm', NULL, 'cccccccc-cccc-4ccc-8ccc-cccccccccc15', 'ACTIF', CURRENT_DATE - 365),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb016', NULL, 'GYM-2026-016', 'Etoundi', 'Pauline', '695678901', 'pauline.etoundi@mail.cm', NULL, 'cccccccc-cccc-4ccc-8ccc-cccccccccc16', 'EXPIRE', CURRENT_DATE - 60),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb017', NULL, 'GYM-2026-017', 'Nana', 'Quentin', '696789012', 'quentin.nana@mail.cm', NULL, 'cccccccc-cccc-4ccc-8ccc-cccccccccc17', 'ACTIF', CURRENT_DATE - 45),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb018', NULL, 'GYM-2026-018', 'Mvondo', 'Rachelle', '697890123', 'rachelle.mvondo@mail.cm', 'https://i.pravatar.cc/300?img=23', 'cccccccc-cccc-4ccc-8ccc-cccccccccc18', 'ACTIF', CURRENT_DATE - 20);

-- ---------------------------------------------------------------------
-- Abonnements en cours ou récemment expirés
-- ---------------------------------------------------------------------
INSERT INTO abonnements (id, membre_id, plan_id, date_debut, date_fin, montant_paye, mode_paiement, statut, enregistre_par, cree_le) VALUES
('dddddddd-dddd-4ddd-8ddd-dddddddddd01', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb001', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa3', CURRENT_DATE - 340, CURRENT_DATE + 25, 120000.00, 'MOBILE_MONEY', 'EN_COURS', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '340 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd02', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb002', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 25, CURRENT_DATE + 5, 15000.00, 'ESPECES', 'EN_COURS', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '25 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd03', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb003', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2', CURRENT_DATE - 87, CURRENT_DATE + 3, 40000.00, 'CARTE', 'EN_COURS', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '87 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd04', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb004', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa3', CURRENT_DATE - 165, CURRENT_DATE + 200, 120000.00, 'MOBILE_MONEY', 'EN_COURS', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '165 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd05', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb005', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 18, CURRENT_DATE + 12, 15000.00, 'ESPECES', 'EN_COURS', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '18 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd06', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb006', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 32, CURRENT_DATE - 2, 15000.00, 'ESPECES', 'EXPIRE', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '32 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd07', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb007', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 40, CURRENT_DATE - 10, 15000.00, 'MOBILE_MONEY', 'EXPIRE', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '40 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd08', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb008', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa4', CURRENT_DATE - 24, CURRENT_DATE + 6, 10000.00, 'ESPECES', 'EN_COURS', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '24 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd09', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb009', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 12, CURRENT_DATE + 18, 15000.00, 'MOBILE_MONEY', 'EN_COURS', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '12 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd10', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb010', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 75, CURRENT_DATE - 45, 15000.00, 'ESPECES', 'EXPIRE', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '75 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd11', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb011', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 10, CURRENT_DATE + 20, 15000.00, 'ESPECES', 'EN_COURS', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '10 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd12', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb012', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2', CURRENT_DATE - 30, CURRENT_DATE + 60, 40000.00, 'CARTE', 'EN_COURS', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '30 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd14', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb014', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 29, CURRENT_DATE + 1, 15000.00, 'ESPECES', 'EN_COURS', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '29 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd15', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb015', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa3', CURRENT_DATE - 65, CURRENT_DATE + 300, 120000.00, 'MOBILE_MONEY', 'EN_COURS', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '65 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd16', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb016', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 50, CURRENT_DATE - 20, 15000.00, 'MOBILE_MONEY', 'EXPIRE', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '50 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd17', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb017', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 23, CURRENT_DATE + 7, 15000.00, 'ESPECES', 'EN_COURS', '22222222-2222-4222-8222-222222222222', NOW() - INTERVAL '23 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd18', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb018', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa4', CURRENT_DATE, CURRENT_DATE + 30, 10000.00, 'MOBILE_MONEY', 'EN_COURS', '22222222-2222-4222-8222-222222222222', NOW());

-- ---------------------------------------------------------------------
-- Historique d'abonnements (pour les statistiques et la traçabilité)
-- ---------------------------------------------------------------------
INSERT INTO abonnements (id, membre_id, plan_id, date_debut, date_fin, montant_paye, mode_paiement, statut, enregistre_par, cree_le) VALUES
('dddddddd-dddd-4ddd-8ddd-dddddddddd19', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb001', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2', CURRENT_DATE - 431, CURRENT_DATE - 341, 40000.00, 'MOBILE_MONEY', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '431 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd20', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb002', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 55, CURRENT_DATE - 25, 15000.00, 'MOBILE_MONEY', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '55 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd21', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb003', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 117, CURRENT_DATE - 87, 15000.00, 'ESPECES', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '117 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd22', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb004', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2', CURRENT_DATE - 255, CURRENT_DATE - 165, 40000.00, 'MOBILE_MONEY', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '255 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd23', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb005', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 48, CURRENT_DATE - 18, 15000.00, 'CARTE', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '48 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd24', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb006', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 62, CURRENT_DATE - 32, 15000.00, 'ESPECES', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '62 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd25', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb007', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 70, CURRENT_DATE - 40, 15000.00, 'MOBILE_MONEY', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '70 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd26', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb008', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa4', CURRENT_DATE - 54, CURRENT_DATE - 24, 10000.00, 'ESPECES', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '54 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd27', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb009', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 42, CURRENT_DATE - 12, 15000.00, 'ESPECES', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '42 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd28', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb010', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2', CURRENT_DATE - 135, CURRENT_DATE - 75, 40000.00, 'CARTE', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '135 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd29', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb012', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 60, CURRENT_DATE - 30, 15000.00, 'ESPECES', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '60 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd30', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb015', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2', CURRENT_DATE - 155, CURRENT_DATE - 65, 40000.00, 'MOBILE_MONEY', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '155 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd31', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb014', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 59, CURRENT_DATE - 29, 15000.00, 'ESPECES', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '59 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd32', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb016', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2', CURRENT_DATE - 140, CURRENT_DATE - 50, 40000.00, 'CARTE', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '140 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd33', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb017', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1', CURRENT_DATE - 53, CURRENT_DATE - 23, 15000.00, 'MOBILE_MONEY', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '53 days'),
('dddddddd-dddd-4ddd-8ddd-dddddddddd34', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb018', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa4', CURRENT_DATE - 30, CURRENT_DATE, 10000.00, 'ESPECES', 'EXPIRE', '11111111-1111-4111-8111-111111111111', NOW() - INTERVAL '30 days');

-- ---------------------------------------------------------------------
-- Journal des passages (aujourd'hui et six derniers jours)
-- ---------------------------------------------------------------------
INSERT INTO logs_acces (membre_id, identifiant_tente, date_heure_passage, statut_acces, motif_refus, verifie_par) VALUES
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb001', 'cccccccc-cccc-4ccc-8ccc-cccccccccc01', NOW() - INTERVAL '20 minutes', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb002', 'cccccccc-cccc-4ccc-8ccc-cccccccccc02', NOW() - INTERVAL '1 hour', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb003', 'cccccccc-cccc-4ccc-8ccc-cccccccccc03', NOW() - INTERVAL '2 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb004', 'cccccccc-cccc-4ccc-8ccc-cccccccccc04', NOW() - INTERVAL '3 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb005', 'cccccccc-cccc-4ccc-8ccc-cccccccccc05', NOW() - INTERVAL '4 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb008', 'cccccccc-cccc-4ccc-8ccc-cccccccccc08', NOW() - INTERVAL '5 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb011', 'GYM-2026-011', NOW() - INTERVAL '6 hours', 'REFUSE', 'Compte suspendu', '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb006', 'GYM-2026-006', NOW() - INTERVAL '7 hours', 'REFUSE', 'Abonnement expiré', '22222222-2222-4222-8222-222222222222'),
(NULL, 'BADGE-INCONNU', NOW() - INTERVAL '8 hours', 'REFUSE', 'Badge invalide', '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb013', 'GYM-2026-013', NOW() - INTERVAL '9 hours', 'REFUSE', 'Aucun abonnement actif', '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb001', 'GYM-2026-001', NOW() - INTERVAL '1 day 2 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb014', 'GYM-2026-014', NOW() - INTERVAL '1 day 4 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb007', 'GYM-2026-007', NOW() - INTERVAL '1 day 6 hours', 'REFUSE', 'Abonnement expiré', '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb009', 'GYM-2026-009', NOW() - INTERVAL '1 day 8 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb017', 'GYM-2026-017', NOW() - INTERVAL '2 days 3 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb018', 'GYM-2026-018', NOW() - INTERVAL '2 days 5 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb016', 'GYM-2026-016', NOW() - INTERVAL '2 days 7 hours', 'REFUSE', 'Abonnement expiré', '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb015', 'GYM-2026-015', NOW() - INTERVAL '2 days 9 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb012', 'GYM-2026-012', NOW() - INTERVAL '3 days 2 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb008', 'GYM-2026-008', NOW() - INTERVAL '3 days 4 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb011', 'GYM-2026-011', NOW() - INTERVAL '3 days 6 hours', 'REFUSE', 'Compte suspendu', '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb004', 'GYM-2026-004', NOW() - INTERVAL '3 days 8 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb002', 'GYM-2026-002', NOW() - INTERVAL '4 days 3 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb003', 'GYM-2026-003', NOW() - INTERVAL '4 days 5 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
(NULL, 'INCONNU-42', NOW() - INTERVAL '4 days 7 hours', 'REFUSE', 'Badge invalide', '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb005', 'GYM-2026-005', NOW() - INTERVAL '4 days 9 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb001', 'GYM-2026-001', NOW() - INTERVAL '5 days 2 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb015', 'GYM-2026-015', NOW() - INTERVAL '5 days 4 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb006', 'GYM-2026-006', NOW() - INTERVAL '5 days 6 hours', 'REFUSE', 'Abonnement expiré', '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb014', 'GYM-2026-014', NOW() - INTERVAL '5 days 8 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb009', 'GYM-2026-009', NOW() - INTERVAL '6 days 3 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb017', 'GYM-2026-017', NOW() - INTERVAL '6 days 5 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb013', 'GYM-2026-013', NOW() - INTERVAL '6 days 7 hours', 'REFUSE', 'Aucun abonnement actif', '22222222-2222-4222-8222-222222222222'),
('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbb012', 'GYM-2026-012', NOW() - INTERVAL '6 days 9 hours', 'AUTORISE', NULL, '22222222-2222-4222-8222-222222222222');
