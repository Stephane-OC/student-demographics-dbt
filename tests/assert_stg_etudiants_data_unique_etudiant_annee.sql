-- ============================================================
-- Projet Student Demographics
-- assert_stg_etudiants_data_unique_etudiant_annee.sql
-- Test de données dbt / Snowflake
--
-- Vérifier l’unicité du couple étudiant–année dans le staging
-- Une ligne de résultat signale un couple présent plusieurs fois
-- Le test réussit lorsque la requête renvoie zéro ligne
-- ============================================================

select
    user_id,
    year_path_started,
    count(*) as nb_lignes
from {{ ref('stg_etudiants_data') }}
group by
    user_id,
    year_path_started
having count(*) > 1