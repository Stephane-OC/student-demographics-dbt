-- =====================================================================
-- 11 | Répartition des étudiants par genre de 2022 à 2025
-- =====================================================================
-- Objectif : comparer la part de chaque catégorie de genre par année
-- La catégorie « Non renseigné » est conservée pour représenter
-- l'ensemble des étudiants de chaque cohorte
-- Graphique : barres empilées par année, avec une couleur par genre
-- =====================================================================

SELECT
    TO_VARCHAR(annee) AS annee,
    modalite AS genre,
    pct_etudiants
FROM OC_P8.ANALYTICS.MART_EXPORT_ANALYSE
WHERE analyse = 'profil_etudiants'
  AND axe = 'genre'
ORDER BY annee, genre;