-- =====================================================================
-- 08 | Répartition des étudiants par tranche d'âge
-- =====================================================================
-- Objectif : comparer la composition des cohortes d'une année à l'autre
-- Graphique : barres empilées par année, colorées par tranche d'âge
-- PCT_ETUDIANTS est déjà exprimé sur une échelle de 0 à 100
-- =====================================================================

SELECT
    TO_VARCHAR(annee) AS annee,
    modalite AS tranche_age,
    pct_etudiants
FROM OC_P8.ANALYTICS.MART_EXPORT_ANALYSE
WHERE analyse = 'profil_etudiants'
  AND axe = 'tranche_age'
ORDER BY annee, tranche_age;