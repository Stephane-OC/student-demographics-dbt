-- =====================================================================
-- 11 | Répartition des étudiants par genre de 2022 à 2025
-- =====================================================================
-- Objectif : comparer les cohortes en gardant « Non renseigné »
-- Snowsight : exécuter le SELECT, puis Results > Chart
-- Chart type : Stacked bar chart
-- X-axis : ANNEE | Y-axis : PCT_ETUDIANTS
-- Aggregate : Sum | Group by : GENRE
-- Format > X-axis label : Année de début du parcours
-- Format > Y-axis label : Part des étudiants (%)
-- Color : Custom... | Data labels : On
-- Une couleur par genre. Chaque barre totalise environ 100 %
-- =====================================================================

SELECT
    TO_VARCHAR(annee) AS annee,
    modalite AS genre,
    pct_etudiants
FROM OC_P8.ANALYTICS.MART_EXPORT_ANALYSE
WHERE analyse = 'profil_etudiants'
  AND axe = 'genre'
ORDER BY annee, genre;