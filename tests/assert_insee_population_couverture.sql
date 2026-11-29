-- ============================================================
-- Projet Student Demographics
-- assert_insee_population_couverture.sql
-- Test dbt / Snowflake
--
-- Vérifier la couverture régionale et les totaux INSEE
-- Le test réussit si la requête ne renvoie aucune ligne
-- ============================================================

-- ============================================================
-- 1. Définition des totaux attendus
-- Les valeurs proviennent du CSV INSEE de référence
-- ============================================================

with attendus as (

    select 2022 as annee, 68060207 as population_france, 65846255 as population_metropole
    union all select 2023, 68404843, 66165815
    union all select 2024, 68638377, 66379851
    union all select 2025, 68851996, 66578547

),

-- ============================================================
-- 2. Calcul des résultats observés dans la vue de staging
-- Compter les lignes, les codes et les libellés normalisés
-- Signaler les codes inconnus, les populations invalides
-- et les libellés vides
-- ============================================================

constates as (

    select
        annee,
        count(*) as nb_lignes,
        count(distinct code_region) as nb_codes,
        count(distinct cle_region) as nb_libelles,
        sum(population) as population_france,
        sum(case when est_metropole then population else 0 end) as population_metropole,
        sum(case
            when code_region in ('01', '02', '03', '04', '06', '11', '24', '27', '28',
                                 '32', '44', '52', '53', '75', '76', '84', '93', '94')
                and population > 0 and region <> ''
            then 0 else 1
        end) as nb_lignes_invalides
    from {{ ref('stg_insee_population_regions') }}
    group by annee

)

-- ============================================================
-- 3. Recherche des écarts
-- La jointure complète détecte les années manquantes
-- et les années inattendues
-- Chaque ligne renvoyée indique une année en anomalie
-- ============================================================

select
    coalesce(attendus.annee, constates.annee) as annee,
    constates.nb_lignes,
    constates.nb_codes,
    constates.nb_libelles,
    constates.population_france,
    constates.population_metropole,
    constates.nb_lignes_invalides
from attendus
full outer join constates on attendus.annee = constates.annee
where attendus.annee is null
    or constates.annee is null
    or constates.nb_lignes <> 18
    or constates.nb_codes <> 18
    or constates.nb_libelles <> 18
    or constates.population_france <> attendus.population_france
    or constates.population_metropole <> attendus.population_metropole
    or constates.nb_lignes_invalides > 0