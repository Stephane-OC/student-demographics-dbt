-- ============================================================
-- Projet Student Demographics
-- assert_export_analyse_profils_reconcilies.sql
-- Test dbt / Snowflake
--
-- Vérifier que chaque profil retrouve l'effectif annuel
-- Le test réussit si la requête renvoie zéro ligne
-- ============================================================

-- ============================================================
-- 1. Définir les trois axes attendus pour chaque année
-- ============================================================

with axes_attendus as (

    select 'genre' as axe
    union all select 'tranche_age'
    union all select 'region'

),

attendus as (

    select
        effectifs.annee,
        axes.axe,
        effectifs.nb_etudiants as total_attendu
    from {{ ref('mart_effectifs_annuels') }} as effectifs
    cross join axes_attendus as axes

),

-- ============================================================
-- 2. Calculer les totaux observés dans le profil exporté
-- Contrôler aussi le dénominateur de chaque ligne
-- ============================================================

constates as (

    select
        annee,
        axe,
        sum(nb_etudiants) as total_exporte,
        min(total_etudiants) as denominateur_min,
        max(total_etudiants) as denominateur_max,
        count(*) as nb_lignes,
        count(total_etudiants) as nb_denominateurs_renseignes
    from {{ ref('mart_export_analyse') }}
    where analyse = 'profil_etudiants'
    group by annee, axe

)

-- ============================================================
-- 3. Signaler les profils manquants, inattendus ou incohérents
-- ============================================================

select
    coalesce(attendus.annee, constates.annee) as annee,
    coalesce(attendus.axe, constates.axe) as axe,
    attendus.total_attendu,
    constates.total_exporte,
    constates.denominateur_min,
    constates.denominateur_max
from attendus
full outer join constates
    on attendus.annee = constates.annee
    and attendus.axe = constates.axe
where attendus.annee is null
    or constates.annee is null
    or constates.total_exporte is distinct from attendus.total_attendu
    or constates.denominateur_min is distinct from attendus.total_attendu
    or constates.denominateur_max is distinct from attendus.total_attendu
    or constates.nb_denominateurs_renseignes <> constates.nb_lignes