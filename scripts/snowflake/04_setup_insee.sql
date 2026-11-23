-- ============================================================
-- Projet Student Demographics
-- 04_setup_insee.sql
-- Snowflake / Snowsight
--
-- Préparer la table destinée aux estimations de population INSEE
-- Exécuter ce script avant de charger le CSV 2022–2025
-- ============================================================

-- ============================================================
-- 1. Sélection du rôle et du warehouse
-- ============================================================

USE ROLE SYSADMIN;
USE WAREHOUSE P8_WH;

-- ============================================================
-- 2. Création de la table source INSEE
--
-- IF NOT EXISTS conserve la table si elle a déjà été créée
-- CODE_REGION est stocké en texte pour préserver les zéros
-- initiaux des codes comme 01 et 06
-- ============================================================

CREATE TABLE IF NOT EXISTS OC_P8.RAW.INSEE_POPULATION_REGIONS (
    ANNEE NUMBER(4, 0) NOT NULL,
    CODE_REGION VARCHAR(2) NOT NULL,
    REGION VARCHAR NOT NULL,
    POPULATION NUMBER(38, 0) NOT NULL
);

-- ============================================================
-- 3. Vérification avant le chargement
--
-- Si NB_LIGNES vaut 0, la table est prête à recevoir le CSV
-- Si NB_LIGNES est supérieur à 0, vérifier le chargement existant
-- avec le script 05 avant tout nouvel import
-- ============================================================

SELECT COUNT(*) AS nb_lignes
FROM OC_P8.RAW.INSEE_POPULATION_REGIONS;