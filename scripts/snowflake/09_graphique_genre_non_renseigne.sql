-- =====================================================================
-- 09 | Part des étudiants dont le genre est non renseigné
-- =====================================================================
-- Objectif : suivre la part de genres manquants dans chaque cohorte
-- Snowsight : exécuter le SELECT, puis Results > Chart
-- Chart type : Line chart
-- X-axis : ANNEE | Y-axis : PCT_GENRE_NON_RENSEIGNE
-- Aggregate : Sum | Group by : None
-- Format > X-axis label : Année de début du parcours
-- Format > Y-axis label : Genre non renseigné (%)
-- Fill : On | Format > Abbreviate large numbers : Off
-- La part porte sur toute la cohorte et va de 0 à 100 %
-- =====================================================================

SELECT
    TO_VARCHAR(annee) AS annee,
    pct_etudiants AS pct_genre_non_renseigne
FROM OC_P8.ANALYTICS.MART_EXPORT_ANALYSE
WHERE analyse = 'profil_etudiants'
  AND axe = 'genre'
  AND modalite = 'Non renseigné'
ORDER BY annee;