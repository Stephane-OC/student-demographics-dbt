-- =====================================================================
-- 07 | Évolution des effectifs annuels
-- =====================================================================
-- Objectif : suivre le nombre d'étudiants ayant commencé un parcours
-- Data chaque année entre 2022 et 2025
-- Graphique : courbe, avec ANNEE en X et NB_ETUDIANTS en Y
-- L'année est convertie en texte pour être utilisée comme catégorie
-- =====================================================================

SELECT
    TO_VARCHAR(annee) AS annee,
    nb_etudiants
FROM OC_P8.ANALYTICS.MART_EXPORT_ANALYSE
WHERE analyse = 'effectifs_annuels'
ORDER BY annee;