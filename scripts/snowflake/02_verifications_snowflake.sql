-- ============================================================
-- Projet Student Demographics
-- Fichier : 02_verifications_snowflake.sql
-- Objectif : contrôler l'import du CSV avant le premier modèle dbt
-- SGBD : Snowflake / Snowsight
-- ============================================================
--
-- À exécuter APRÈS :
--   1. 01_setup_snowflake.sql
--   2. l'import de student_demographics_raw.csv dans
--      OC_P8.RAW.ETUDIANTS_DATA
--
-- Dans Snowsight, sélectionner SYSADMIN et P8_WH dans l'éditeur
-- Exécuter chaque instruction dans l'ordre. Les contrôles
-- lisent la table source sans modifier ses données
-- ============================================================

-- ============================================================
-- 1. Vérification de la structure de la table
--
-- Colonnes attendues :
--   USER_ID, PATH_CATEGORY_NAME, AGE_GROUP, GENDER, REGION,
--   YEAR_PATH_STARTED
-- USER_ID doit être de type texte et YEAR_PATH_STARTED
-- de type numérique
-- ============================================================

DESCRIBE TABLE OC_P8.RAW.ETUDIANTS_DATA;

-- ============================================================
-- 2. Vérification du volume et de la période
--
-- Résultats attendus pour le CSV fourni :
--   nb_lignes              = 4647
--   nb_etudiants_distincts  = 4010
--   premiere_annee         = 2022
--   derniere_annee         = 2025
--   statut                 = OK
--
-- Un étudiant peut figurer dans plusieurs années
-- ============================================================

WITH volumes AS (
  SELECT
    COUNT(*) AS nb_lignes,
    COUNT(DISTINCT user_id) AS nb_etudiants_distincts,
    MIN(year_path_started) AS premiere_annee,
    MAX(year_path_started) AS derniere_annee
  FROM OC_P8.RAW.ETUDIANTS_DATA
)
SELECT
  nb_lignes,
  nb_etudiants_distincts,
  premiere_annee,
  derniere_annee,
  CASE
    WHEN nb_lignes = 4647
     AND nb_etudiants_distincts = 4010
     AND premiere_annee = 2022
     AND derniere_annee = 2025
    THEN 'OK'
    ELSE 'A CONTROLER'
  END AS statut
FROM volumes;

-- ============================================================
-- 3. Vérification du couple étudiant–année
--
-- Résultats attendus :
--   lignes_incompletes = 0
--   couples_repetes    = 0
--   statut            = OK
-- Un couple répété est compté une fois s'il a plusieurs lignes
-- pour le même étudiant et la même année
-- ============================================================

WITH cles AS (
  SELECT
    NULLIF(TRIM(user_id), '') AS user_id,
    year_path_started
  FROM OC_P8.RAW.ETUDIANTS_DATA
),
lignes_incompletes AS (
  SELECT COUNT(*) AS lignes_incompletes
  FROM cles
  WHERE user_id IS NULL OR year_path_started IS NULL
),
couples_repetes AS (
  SELECT user_id, year_path_started
  FROM cles
  WHERE user_id IS NOT NULL AND year_path_started IS NOT NULL
  GROUP BY user_id, year_path_started
  HAVING COUNT(*) > 1
),
doublons AS (
  SELECT COUNT(*) AS couples_repetes
  FROM couples_repetes
)
SELECT
  lignes_incompletes.lignes_incompletes,
  doublons.couples_repetes,
  CASE
    WHEN lignes_incompletes.lignes_incompletes = 0
     AND doublons.couples_repetes = 0
    THEN 'OK'
    ELSE 'A CONTROLER'
  END AS statut
FROM lignes_incompletes
CROSS JOIN doublons;

-- ============================================================
-- 4. Vérification du genre non renseigné par année
--
-- Une chaîne vide et une valeur NULL sont toutes deux considérées
-- comme non renseignées. Le fichier source en compte 1 246
-- Ces absences restent dans les données et seront prises en compte
-- lors de l'analyse
-- ============================================================

SELECT
  year_path_started AS annee,
  COUNT(*) AS nb_lignes,
  SUM(CASE WHEN NULLIF(TRIM(gender), '') IS NULL THEN 1 ELSE 0 END)
    AS nb_genres_non_renseignes
FROM OC_P8.RAW.ETUDIANTS_DATA
GROUP BY year_path_started
ORDER BY year_path_started;