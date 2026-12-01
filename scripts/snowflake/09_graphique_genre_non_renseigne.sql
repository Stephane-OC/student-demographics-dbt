-- =====================================================================
-- 09 | Part des étudiants dont le genre est non renseigné
-- =====================================================================
-- Objectif : suivre l'évolution des valeurs manquantes du champ genre
-- Graphique : courbe, avec l'année en X et le pourcentage en Y
-- La part est calculée en amont sur l'ensemble des étudiants de l'année
-- =====================================================================

SELECT
    TO_VARCHAR(annee) AS annee,
    pct_etudiants AS pct_genre_non_renseigne
FROM OC_P8.ANALYTICS.MART_EXPORT_ANALYSE
WHERE analyse = 'profil_etudiants'
  AND axe = 'genre'
  AND modalite = 'Non renseigné'
ORDER BY annee;