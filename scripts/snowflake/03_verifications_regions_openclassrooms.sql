-- ============================================================
-- Projet Student Demographics
-- 03_verifications_regions_openclassrooms.sql
-- Snowflake / Snowsight
--
-- Contrôler les libellés géographiques avant le rapprochement INSEE
-- Exécuter les requêtes après la construction de STG_ETUDIANTS_DATA
-- avec le rôle SYSADMIN et le warehouse P8_WH
-- ============================================================

-- ============================================================
-- 1. Inventaire des libellés de région sur 2022–2025
--
-- Le comptage porte sur les lignes étudiant–année
-- REGION reste à NULL lorsque la région est manquante
-- Un groupe DROM peut apparaître dans les données OpenClassrooms
-- ============================================================

SELECT
    region,
    COUNT(*) AS nb_lignes_etudiant_annee
FROM OC_P8.ANALYTICS.STG_ETUDIANTS_DATA
WHERE year_path_started BETWEEN 2022 AND 2025
GROUP BY region
ORDER BY nb_lignes_etudiant_annee DESC, region;

-- ============================================================
-- 2. Contrôle de la couverture géographique par année
--
-- Les lignes DROM comptent parmi les régions renseignées
-- Le détail annuel servira à vérifier le périmètre de comparaison
-- ============================================================

SELECT
    year_path_started AS annee,
    COUNT(*) AS nb_lignes_etudiant_annee,
    COUNT(region) AS nb_lignes_region_renseignee,
    COUNT(*) - COUNT(region) AS nb_lignes_region_manquante,
    SUM(CASE WHEN region = 'DROM' THEN 1 ELSE 0 END) AS nb_lignes_drom
FROM OC_P8.ANALYTICS.STG_ETUDIANTS_DATA
WHERE year_path_started BETWEEN 2022 AND 2025
GROUP BY year_path_started
ORDER BY annee;