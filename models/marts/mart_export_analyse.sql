-- ============================================================
-- Projet Student Demographics
-- mart_export_analyse.sql
-- Modèle dbt / Snowflake
--
-- Rassembler les résultats agrégés pour l'export CSV
-- ============================================================

{{ config(materialized='view') }}

-- ============================================================
-- 1. Préparer les effectifs annuels et les libellés de profil
-- Regrouper les tranches d'âge de 55 ans et plus
-- Donner un libellé explicite aux valeurs manquantes
-- ============================================================

with effectifs_annuels as (

    select annee, nb_etudiants
    from {{ ref('mart_effectifs_annuels') }}

),

profils_normalises as (

    select
        annee,
        axe,
        case
            when axe = 'genre' and modalite = 'F' then 'Femmes'
            when axe = 'genre' and modalite in ('M', 'H') then 'Hommes'
            when axe = 'tranche_age'
                and try_to_number(regexp_substr(modalite, '[0-9]+')) >= 55
                then '55 ans ou plus'
            else coalesce(modalite, 'Non renseigné')
        end as modalite,
        nb_etudiants
    from {{ ref('mart_repartition_sociodemographique') }}

),

-- ============================================================
-- 2. Recalculer les effectifs après le regroupement des libellés
-- Les parts de profil sont calculées sur la cohorte annuelle
-- ============================================================

profils as (

    select
        annee,
        axe,
        modalite,
        sum(nb_etudiants) as nb_etudiants
    from profils_normalises
    group by annee, axe, modalite

)

-- ============================================================
-- 3. Réunir les trois analyses dans un format commun
-- Pour la comparaison régionale, les deux totaux couvrent
-- le périmètre métropolitain
-- ============================================================

select
    annee,
    'effectifs_annuels' as analyse,
    'cohorte' as axe,
    'Tous les étudiants' as modalite,
    cast(null as varchar) as code_region,
    nb_etudiants,
    nb_etudiants as total_etudiants,
    100.00 as pct_etudiants,
    cast(null as number(38, 0)) as population_insee,
    cast(null as number(38, 0)) as total_population_insee,
    cast(null as number(38, 2)) as pct_population,
    cast(null as number(38, 2)) as ecart_points
from effectifs_annuels

union all

select
    profils.annee,
    'profil_etudiants',
    profils.axe,
    profils.modalite,
    null,
    profils.nb_etudiants,
    effectifs_annuels.nb_etudiants,
    round(
        100.0 * profils.nb_etudiants / nullif(effectifs_annuels.nb_etudiants, 0),
        2
    ),
    null,
    null,
    null,
    null
from profils
inner join effectifs_annuels
    on profils.annee = effectifs_annuels.annee

union all

select
    annee,
    'comparaison_regionale',
    'region',
    region,
    code_region,
    nb_etudiants,
    nb_etudiants_metropole,
    pct_etudiants,
    population_insee,
    population_insee_metropole,
    pct_population,
    ecart_points
from {{ ref('mart_comparaison_regionale') }}