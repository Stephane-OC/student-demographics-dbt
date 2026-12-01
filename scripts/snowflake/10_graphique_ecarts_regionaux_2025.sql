-- =====================================================================
-- 10 | Écarts de représentation régionale en 2025
-- =====================================================================
-- Objectif : comparer, pour chaque région de France métropolitaine,
-- sa part parmi les étudiants à sa part dans la population INSEE
-- L'écart correspond à la part des étudiants moins celle de la population
-- Graphique : barres par région, triées par écart décroissant, en points
-- =====================================================================

SELECT
    modalite AS region,
    ecart_points
FROM OC_P8.ANALYTICS.MART_EXPORT_ANALYSE
WHERE analyse = 'comparaison_regionale'
  AND annee = 2025
ORDER BY ecart_points DESC, region;