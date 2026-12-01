-- =====================================================================
-- GYMFLOW - Schéma de base de données PostgreSQL
-- Projet d'examen : gestion d'une salle de sport et des abonnements
-- Exécution : psql -U postgres -d gymflow -f database/schema.sql
-- =====================================================================

-- Suppression dans l'ordre inverse des dépendances (script réexécutable)
DROP TABLE IF EXISTS logs_acces CASCADE;
DROP TABLE IF EXISTS abonnements CASCADE;
DROP TABLE IF EXISTS membres CASCADE;
DROP TABLE IF EXISTS plans_abonnement CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP FUNCTION IF EXISTS maj_date_modification() CASCADE;

-- ---------------------------------------------------------------------
-- 1. Utilisateurs (personnel et comptes d'accès)
-- ---------------------------------------------------------------------
CREATE TABLE users (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom_complet         VARCHAR(120) NOT NULL,
    email               VARCHAR(160) NOT NULL,
    mot_de_passe_hash   TEXT NOT NULL,
    role                VARCHAR(20) NOT NULL DEFAULT 'MEMBRE'
                        CHECK (role IN ('ADMIN', 'RECEPTIONNISTE', 'MEMBRE')),
    actif               BOOLEAN NOT NULL DEFAULT TRUE,
    cree_le             TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    maj_le              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Unicité de l'email insensible à la casse
CREATE UNIQUE INDEX idx_users_email_unique ON users (LOWER(email));
CREATE INDEX idx_users_role ON users (role);

COMMENT ON TABLE users IS 'Personnel de la salle et comptes mobiles des membres';
COMMENT ON COLUMN users.role IS 'ADMIN = direction, RECEPTIONNISTE = accueil, MEMBRE = adhérent';

-- ---------------------------------------------------------------------
-- 2. Formules d'abonnement
-- ---------------------------------------------------------------------
CREATE TABLE plans_abonnement (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom                 VARCHAR(80) NOT NULL,
    description         TEXT,
    duree_jours         INTEGER NOT NULL CHECK (duree_jours > 0),
    prix                NUMERIC(12, 2) NOT NULL CHECK (prix >= 0),
    acces_illimite      BOOLEAN NOT NULL DEFAULT TRUE,
    cree_le             TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    maj_le              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX idx_plans_nom_unique ON plans_abonnement (LOWER(nom));

COMMENT ON TABLE plans_abonnement IS 'Formules commerciales (mensuel, trimestriel, annuel...)';

-- ---------------------------------------------------------------------
-- 3. Membres (adhérents de la salle)
-- ---------------------------------------------------------------------
CREATE TABLE membres (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID UNIQUE REFERENCES users (id) ON DELETE SET NULL,
    matricule           VARCHAR(20) NOT NULL UNIQUE,
    nom                 VARCHAR(80) NOT NULL,
    prenom              VARCHAR(80) NOT NULL,
    telephone           VARCHAR(30) NOT NULL,
    email               VARCHAR(160),
    photo_url           TEXT,
    qr_code_token       UUID NOT NULL UNIQUE DEFAULT gen_random_uuid(),
    statut              VARCHAR(20) NOT NULL DEFAULT 'EXPIRE'
                        CHECK (statut IN ('ACTIF', 'EXPIRE', 'SUSPENDU')),
    date_inscription    DATE NOT NULL DEFAULT CURRENT_DATE,
    cree_le             TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    maj_le              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_membres_statut ON membres (statut);
CREATE INDEX idx_membres_nom ON membres (LOWER(nom), LOWER(prenom));
CREATE INDEX idx_membres_telephone ON membres (telephone);
CREATE INDEX idx_membres_user ON membres (user_id);

COMMENT ON TABLE membres IS 'Adhérents identifiés par un matricule et un badge QR unique';
COMMENT ON COLUMN membres.statut IS 'ACTIF / EXPIRE / SUSPENDU (recalculé selon l''abonnement)';

-- ---------------------------------------------------------------------
-- 4. Abonnements et paiements
-- ---------------------------------------------------------------------
CREATE TABLE abonnements (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    membre_id           UUID NOT NULL REFERENCES membres (id) ON DELETE CASCADE,
    plan_id             UUID NOT NULL REFERENCES plans_abonnement (id) ON DELETE RESTRICT,
    date_debut          DATE NOT NULL,
    date_fin            DATE NOT NULL,
    montant_paye        NUMERIC(12, 2) NOT NULL CHECK (montant_paye >= 0),
    mode_paiement       VARCHAR(20) NOT NULL
                        CHECK (mode_paiement IN ('ESPECES', 'MOBILE_MONEY', 'CARTE')),
    statut              VARCHAR(20) NOT NULL DEFAULT 'EN_COURS'
                        CHECK (statut IN ('EN_COURS', 'EXPIRE', 'ANNULE')),
    enregistre_par      UUID REFERENCES users (id) ON DELETE SET NULL,
    cree_le             TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    maj_le              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_dates_abonnement CHECK (date_fin >= date_debut)
);

CREATE INDEX idx_abonnements_membre ON abonnements (membre_id, date_fin DESC);
CREATE INDEX idx_abonnements_statut ON abonnements (statut);
CREATE INDEX idx_abonnements_date_fin ON abonnements (date_fin);
CREATE INDEX idx_abonnements_cree_le ON abonnements (cree_le);

COMMENT ON TABLE abonnements IS 'Historique des souscriptions et des paiements';
COMMENT ON COLUMN abonnements.montant_paye IS 'Montant réellement encaissé en dollars (USD)';

-- ---------------------------------------------------------------------
-- 5. Journal des passages (contrôle d'accès)
-- ---------------------------------------------------------------------
CREATE TABLE logs_acces (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    membre_id           UUID REFERENCES membres (id) ON DELETE SET NULL,
    identifiant_tente   VARCHAR(160),
    date_heure_passage  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    statut_acces        VARCHAR(20) NOT NULL
                        CHECK (statut_acces IN ('AUTORISE', 'REFUSE')),
    motif_refus         VARCHAR(160),
    verifie_par         UUID REFERENCES users (id) ON DELETE SET NULL,
    CONSTRAINT chk_motif_refus
        CHECK (statut_acces <> 'REFUSE' OR motif_refus IS NOT NULL)
);

CREATE INDEX idx_logs_date ON logs_acces (date_heure_passage DESC);
CREATE INDEX idx_logs_membre ON logs_acces (membre_id, date_heure_passage DESC);
CREATE INDEX idx_logs_statut ON logs_acces (statut_acces);

COMMENT ON TABLE logs_acces IS 'Traçabilité des entrées autorisées et des refus';
COMMENT ON COLUMN logs_acces.membre_id IS 'NULL si le badge présenté est inconnu';
COMMENT ON COLUMN logs_acces.identifiant_tente IS 'Valeur scannée/saisie en cas de badge inconnu';

-- ---------------------------------------------------------------------
-- Trigger générique de mise à jour de maj_le
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION maj_date_modification()
RETURNS TRIGGER AS $$
BEGIN
    NEW.maj_le = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_maj BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION maj_date_modification();
CREATE TRIGGER trg_plans_maj BEFORE UPDATE ON plans_abonnement
    FOR EACH ROW EXECUTE FUNCTION maj_date_modification();
CREATE TRIGGER trg_membres_maj BEFORE UPDATE ON membres
    FOR EACH ROW EXECUTE FUNCTION maj_date_modification();
CREATE TRIGGER trg_abonnements_maj BEFORE UPDATE ON abonnements
    FOR EACH ROW EXECUTE FUNCTION maj_date_modification();
