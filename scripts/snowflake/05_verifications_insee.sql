-- ============================================================
-- Projet Student Demographics
-- 05_verifications_insee.sql
-- Snowflake / Snowsight
--
-- Vérifier la structure et le contenu de la table après l’import
-- ============================================================

USE ROLE SYSADMIN;
USE WAREHOUSE P8_WH;

-- ============================================================
-- 1. Vérification du type des colonnes
-- CODE_REGION doit être en VARCHAR pour préserver les zéros
-- ============================================================

DESCRIBE TABLE OC_P8.RAW.INSEE_POPULATION_REGIONS;

-- ============================================================
-- 2. Vérification de la couverture et des populations par année
-- Attendre 18 lignes et 18 codes distincts pour chaque année
-- ============================================================

SELECT
    annee,
    COUNT(*) AS nb_lignes,
    COUNT(DISTINCT code_region) AS nb_codes,
    SUM(population) AS population_france,
    SUM(
        CASE
            WHEN code_region NOT IN ('01', '02', '03', '04', '06')
                THEN population
            ELSE 0
        END
    ) AS population_metropole
FROM OC_P8.RAW.INSEE_POPULATION_REGIONS
GROUP BY annee
ORDER BY annee;

-- ============================================================
-- 3. Recherche de doublons par année et code région
-- Attendre zéro ligne
-- ============================================================

SELECT
    annee,
    code_region,
    COUNT(*) AS nb_lignes
FROM OC_P8.RAW.INSEE_POPULATION_REGIONS
GROUP BY annee, code_region
HAVING COUNT(*) > 1;

-- ============================================================
-- 4. Vérification des accents et des codes à zéro initial
-- ============================================================

SELECT code_region, region, population
FROM OC_P8.RAW.INSEE_POPULATION_REGIONS
WHERE annee = 2025
  AND code_region IN ('01', '04', '11', '27', '84')
ORDER BY code_region;