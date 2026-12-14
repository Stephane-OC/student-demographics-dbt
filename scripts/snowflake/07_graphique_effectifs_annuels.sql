-- =====================================================================
-- 07 | Évolution des effectifs annuels
-- =====================================================================
-- Objectif : suivre les entrées en parcours Data de 2022 à 2025
-- Snowsight : exécuter le SELECT, puis Results > Chart
-- Chart type : Line chart
-- X-axis : ANNEE | Y-axis : NB_ETUDIANTS
-- Aggregate : Sum | Group by : None
-- Format > X-axis label : Année de début du parcours
-- Format > Y-axis label : Nombre d'étudiants
-- Fill : On | Format > Abbreviate large numbers : Off
-- TO_VARCHAR permet de traiter l'année comme une catégorie
-- =====================================================================

SELECT
    TO_VARCHAR(annee) AS annee,
    nb_etudiants
FROM OC_P8.ANALYTICS.MART_EXPORT_ANALYSE
WHERE analyse = 'effectifs_annuels'
ORDER BY annee;