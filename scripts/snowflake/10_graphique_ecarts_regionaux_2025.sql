-- =====================================================================
-- 10 | Écarts de représentation régionale en 2025
-- =====================================================================
-- Objectif : comparer les parts étudiantes et Insee en métropole
-- Snowsight : exécuter le SELECT, puis Results > Chart
-- Chart type : Bar chart
-- X-axis : REGION | Y-axis : ECART_POINTS
-- Aggregate : Sum | Group by : None
-- Format > X-axis label : Région
-- Format > Y-axis label : Écart (points)
-- Flip orientation : On | Data labels : On
-- Format > Abbreviate large numbers : Off
-- Écart en points = part étudiante moins part Insee
-- =====================================================================

SELECT
    modalite AS region,
    ecart_points
FROM OC_P8.ANALYTICS.MART_EXPORT_ANALYSE
WHERE analyse = 'comparaison_regionale'
  AND annee = 2025
ORDER BY ecart_points DESC, region;