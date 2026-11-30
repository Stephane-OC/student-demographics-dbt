-- ============================================================
-- Projet Student Demographics
-- assert_export_analyse_petits_effectifs.sql
-- Test dbt / Snowflake
--
-- Repérer les lignes de l'export qui comptent 1 à 4 étudiants
-- Le test réussit si la requête renvoie zéro ligne
-- ============================================================

select
    annee,
    analyse,
    axe,
    modalite,
    code_region,
    nb_etudiants
from {{ ref('mart_export_analyse') }}
where nb_etudiants between 1 and 4