-- ============================================================
-- Projet Student Demographics
-- stg_etudiants_data.sql
-- Modèle de staging dbt / Snowflake
--
-- Nettoyer les inscriptions aux parcours Data.
-- Le grain attendu est une ligne par étudiant et par année de début.
-- ============================================================

{{ config(materialized='view') }}

-- ============================================================
-- 1. Normalisation des champs sources
--
-- Le nettoyage retire les espaces en début et fin de champ.
-- Les chaînes vides deviennent des valeurs NULL.
-- Le genre est standardisé en majuscules.
-- ============================================================

select
    -- Identifiant utilisé pour compter les étudiants distincts
    nullif(trim(user_id), '') as user_id,

    nullif(trim(path_category_name), '') as path_category_name,
    nullif(trim(age_group), '') as age_group,
    nullif(upper(trim(gender)), '') as gender,
    nullif(trim(region), '') as region,

    -- L'année est déjà numérique dans Snowflake
    year_path_started
from {{ source('openclassrooms_raw', 'etudiants_data') }}