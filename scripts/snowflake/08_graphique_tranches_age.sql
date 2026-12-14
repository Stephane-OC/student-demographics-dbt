-- =====================================================================
-- 08 | Répartition des étudiants par tranche d'âge
-- =====================================================================
-- Objectif : comparer la répartition des âges entre les cohortes
-- Snowsight : exécuter le SELECT, puis Results > Chart
-- Chart type : Stacked bar chart
-- X-axis : ANNEE | Y-axis : PCT_ETUDIANTS
-- Aggregate : Sum | Group by : TRANCHE_AGE
-- Format > X-axis label : Année de début du parcours
-- Format > Y-axis label : Part des étudiants (%)
-- Color : Custom... | Data labels : On
-- Une couleur par tranche. Chaque barre totalise environ 100 %
-- =====================================================================

SELECT
    TO_VARCHAR(annee) AS annee,
    modalite AS tranche_age,
    pct_etudiants
FROM OC_P8.ANALYTICS.MART_EXPORT_ANALYSE
WHERE analyse = 'profil_etudiants'
  AND axe = 'tranche_age'
ORDER BY annee, tranche_age;