-- ============================================================
-- Projet Student Demographics
-- mart_repartition_sociodemographique.sql
-- Modèle analytique dbt / Snowflake
--
-- Mesurer la répartition des étudiants par genre, âge et région
-- La vue produit une ligne par année, axe et modalité observée
-- ============================================================

{{ config(materialized='view') }}

-- ============================================================
-- 1. Sélection des variables démographiques
-- ============================================================
with etudiants as (

    select
        year_path_started as annee,
        gender,
        age_group,
        region
    from {{ ref('stg_etudiants_data') }}

),

-- ============================================================
-- 2. Construction des trois axes
--
-- Chaque étudiant contribue une fois par année à chacun
-- des axes genre, tranche d’âge et région
-- ============================================================
profils as (

    select annee, 'genre' as axe, gender as modalite
    from etudiants

    union all

    select annee, 'tranche_age' as axe, age_group as modalite
    from etudiants

    union all

    select annee, 'region' as axe, region as modalite
    from etudiants

),

-- ============================================================
-- 3. Comptage des effectifs par modalité
--
-- Les valeurs NULL forment un groupe distinct dans chaque axe
-- ============================================================
effectifs as (

    select
        annee,
        axe,
        modalite,
        count(*) as nb_etudiants
    from profils
    group by annee, axe, modalite

)

-- ============================================================
-- 4. Calcul de la part dans l’effectif annuel
--
-- Le dénominateur provient du modèle des effectifs annuels
-- et inclut les valeurs non renseignées
-- ============================================================
select
    effectifs.annee,
    effectifs.axe,
    effectifs.modalite,
    effectifs.nb_etudiants,
    annuels.nb_etudiants as nb_etudiants_annee,
    round(100.0 * effectifs.nb_etudiants / annuels.nb_etudiants, 2)
        as pct_etudiants
from effectifs
inner join {{ ref('mart_effectifs_annuels') }} as annuels
    on effectifs.annee = annuels.annee