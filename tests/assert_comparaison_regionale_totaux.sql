-- ============================================================
-- Projet Student Demographics
-- assert_comparaison_regionale_totaux.sql
-- Test dbt / Snowflake
--
-- Vérifier le périmètre métropolitain, les totaux et les parts
-- ============================================================

-- 1. Calculer les effectifs étudiants de référence par année

with effectifs_source as (

    select year_path_started as annee, count(*) as nb_etudiants
    from {{ ref('stg_etudiants_data') }}
    where upper(region) <> 'DROM'
    group by year_path_started

),

-- 2. Regrouper les résultats du modèle de comparaison par année

comparaison as (

    select
        annee,
        count(*) as nb_regions,
        count(distinct code_region) as nb_codes,
        sum(nb_etudiants) as nb_etudiants,
        min(nb_etudiants_metropole) as min_etudiants_metropole,
        max(nb_etudiants_metropole) as max_etudiants_metropole,
        sum(population_insee) as population_insee,
        min(population_insee_metropole) as min_population_metropole,
        max(population_insee_metropole) as max_population_metropole,
        sum(pct_etudiants) as pct_etudiants,
        sum(pct_population) as pct_population
    from {{ ref('mart_comparaison_regionale') }}
    group by annee

)

-- 3. Signaler les écarts en tenant compte de l'arrondi des parts

select
    coalesce(e.annee, c.annee) as annee,
    e.nb_etudiants as nb_etudiants_source,
    c.nb_etudiants as nb_etudiants_comparaison,
    c.nb_regions,
    c.pct_etudiants,
    c.pct_population
from effectifs_source as e
full outer join comparaison as c on e.annee = c.annee
where e.annee is null
    or c.annee is null
    or c.nb_regions <> 13
    or c.nb_codes <> 13
    or c.nb_etudiants <> e.nb_etudiants
    or c.min_etudiants_metropole <> e.nb_etudiants
    or c.max_etudiants_metropole <> e.nb_etudiants
    or c.min_population_metropole <> c.population_insee
    or c.max_population_metropole <> c.population_insee
    or c.pct_etudiants is null
    or abs(c.pct_etudiants - 100) > 0.07
    or abs(c.pct_population - 100) > 0.07