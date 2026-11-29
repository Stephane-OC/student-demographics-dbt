-- ============================================================
-- Projet Student Demographics
-- assert_etudiants_regions_rapprochees.sql
-- Test dbt / Snowflake
--
-- Vérifier que chaque région étudiante hors DROM correspond
-- à exactement une région métropolitaine INSEE pour son année
-- ============================================================

-- 1. Recenser les libellés étudiants à contrôler

with regions_etudiants as (

    select distinct year_path_started as annee, region
    from {{ ref('stg_etudiants_data') }}
    where region is null or upper(region) <> 'DROM'

)

-- 2. Signaler les libellés sans correspondance ou avec plusieurs correspondances

select
    etudiants.annee,
    etudiants.region,
    count(insee.code_region) as nb_correspondances
from regions_etudiants as etudiants
left join {{ ref('stg_insee_population_regions') }} as insee
    on etudiants.annee = insee.annee
    and lower(replace(etudiants.region, '-', ' ')) = insee.cle_region
    and insee.est_metropole
group by etudiants.annee, etudiants.region
having count(insee.code_region) <> 1