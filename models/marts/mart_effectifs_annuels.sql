-- ============================================================
-- Projet Student Demographics
-- mart_effectifs_annuels.sql
-- Modèle analytique dbt / Snowflake
--
-- Suivre les effectifs étudiants et la complétude du genre
-- La vue produit une ligne par année de début de parcours
-- ============================================================

{{ config(materialized='view') }}

-- ============================================================
-- 1. Calcul des effectifs annuels
--
-- Le comptage s’appuie sur le grain étudiant–année
-- La différence entre COUNT(*) et COUNT(gender) donne
-- le nombre de genres non renseignés
-- ============================================================
with effectifs_par_annee as (

    select
        year_path_started as annee,
        count(*) as nb_etudiants,
        count(*) - count(gender) as nb_genres_non_renseignes
    from {{ ref('stg_etudiants_data') }}
    group by year_path_started

)

-- ============================================================
-- 2. Calcul de la part de genres non renseignés
--
-- Le dénominateur correspond à l’effectif total de l’année
-- ============================================================
select
    annee,
    nb_etudiants,
    nb_genres_non_renseignes,
    round(100.0 * nb_genres_non_renseignes / nb_etudiants, 2)
        as pct_genres_non_renseignes
from effectifs_par_annee