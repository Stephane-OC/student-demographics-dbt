-- ============================================================
-- Projet Student Demographics
-- 06_export_analyse.sql
-- Snowflake / Snowsight
--
-- Exporter les résultats agrégés pour les graphiques
-- Exécuter ce script après la réussite du build dbt
-- ============================================================

USE ROLE SYSADMIN;
USE WAREHOUSE P8_WH;

-- ============================================================
-- 1. Vérifier le nombre de lignes par analyse
-- Attendre 4 lignes d'effectifs annuels, 96 lignes de profil
-- étudiant et 52 lignes de comparaison régionale
-- ============================================================

SELECT
    analyse,
    COUNT(*) AS nb_lignes
FROM OC_P8.ANALYTICS.MART_EXPORT_ANALYSE
GROUP BY analyse
ORDER BY analyse;

-- ============================================================
-- 2. Préparer les données à télécharger au format CSV
-- ============================================================

SELECT
    annee,
    analyse,
    axe,
    modalite,
    code_region,
    nb_etudiants,
    total_etudiants,
    pct_etudiants,
    population_insee,
    total_population_insee,
    pct_population,
    ecart_points
FROM OC_P8.ANALYTICS.MART_EXPORT_ANALYSE
ORDER BY annee, analyse, axe, modalite;