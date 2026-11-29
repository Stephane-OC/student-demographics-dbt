-- ============================================================
-- Projet Student Demographics
-- stg_insee_population_regions.sql
-- Préparer les données INSEE pour la comparaison régionale
-- ============================================================

{{ config(materialized='view') }}

select
    annee,
    trim(code_region) as code_region,
    trim(region) as region,

    -- Uniformiser la casse et les tirets pour rapprocher les libellés
    lower(replace(trim(region), '-', ' ')) as cle_region,

    population,

    -- Identifier les régions métropolitaines pour la comparaison
    trim(code_region) not in ('01', '02', '03', '04', '06') as est_metropole
from {{ source('insee_raw', 'population_regions') }}