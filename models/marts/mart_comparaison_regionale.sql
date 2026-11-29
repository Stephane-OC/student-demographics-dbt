-- ============================================================
-- Projet Student Demographics
-- mart_comparaison_regionale.sql
-- Modèle dbt / Snowflake
--
-- Comparer la répartition des étudiants et des habitants
-- sur les 13 régions métropolitaines
-- ============================================================

{{ config(materialized='view') }}

-- ============================================================
-- 1. Sélection des régions métropolitaines dans la source INSEE
-- ============================================================

with population_metropolitaine as (

    select annee, code_region, region, cle_region, population
    from {{ ref('stg_insee_population_regions') }}
    where est_metropole

),

-- ============================================================
-- 2. Calcul des effectifs étudiants par année et région
-- Appliquer la même normalisation que dans la vue INSEE
-- ============================================================

effectifs_regionaux as (

    select
        year_path_started as annee,
        lower(replace(region, '-', ' ')) as cle_region,
        count(*) as nb_etudiants
    from {{ ref('stg_etudiants_data') }}
    group by year_path_started, lower(replace(region, '-', ' '))

),

-- ============================================================
-- 3. Rapprochement des sources et calcul des totaux annuels
-- Conserver toutes les régions INSEE, y compris les régions
-- où aucun étudiant n'est recensé dans les données
-- ============================================================

comparaison as (

    select
        insee.annee,
        insee.code_region,
        insee.region,
        coalesce(effectifs.nb_etudiants, 0) as nb_etudiants,
        sum(coalesce(effectifs.nb_etudiants, 0)) over (partition by insee.annee)
            as nb_etudiants_metropole,
        insee.population as population_insee,
        sum(insee.population) over (partition by insee.annee)
            as population_insee_metropole
    from population_metropolitaine as insee
    left join effectifs_regionaux as effectifs
        on insee.annee = effectifs.annee
        and insee.cle_region = effectifs.cle_region

),

-- ============================================================
-- 4. Calcul des parts et de leur écart
-- Calculer l'écart avec les parts avant arrondi
-- ============================================================

parts as (

    select
        *,
        100.0 * nb_etudiants / nullif(nb_etudiants_metropole, 0) as part_etudiants,
        100.0 * population_insee / population_insee_metropole as part_population
    from comparaison

)

select
    annee,
    code_region,
    region,
    nb_etudiants,
    nb_etudiants_metropole,
    round(part_etudiants, 2) as pct_etudiants,
    population_insee,
    population_insee_metropole,
    round(part_population, 2) as pct_population,
    round(part_etudiants - part_population, 2) as ecart_points
from parts