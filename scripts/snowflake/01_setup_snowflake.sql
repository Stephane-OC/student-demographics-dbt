-- ============================================================
-- Projet Student Demographics
-- Fichier : 01_setup_snowflake.sql
-- Objectif : préparer l'environnement Snowflake du projet
-- SGBD : Snowflake / Snowsight
-- ============================================================
--
-- À exécuter dans l'ordre, avec le rôle SYSADMIN
-- IF NOT EXISTS permet de relancer le script si les objets
-- existent déjà. Le script ne remplace pas leurs réglages
-- ============================================================

-- ============================================================
-- 1. Création du warehouse de calcul
--
-- P8_WH exécute les requêtes SQL et les transformations dbt
-- La taille XSMALL convient au volume de ce projet
-- Le warehouse démarre suspendu, reprend à la demande et
-- se suspend après environ une minute d'inactivité
-- ============================================================

CREATE WAREHOUSE IF NOT EXISTS P8_WH
    WAREHOUSE_SIZE = XSMALL
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE;

-- ============================================================
-- 2. Création de la base du projet
-- ============================================================

CREATE DATABASE IF NOT EXISTS OC_P8;

-- ============================================================
-- 3. Création des schémas
--
-- RAW accueille les données sources importées depuis un CSV
-- ANALYTICS accueille les tables et les vues produites par dbt
-- ============================================================

CREATE SCHEMA IF NOT EXISTS OC_P8.RAW;
CREATE SCHEMA IF NOT EXISTS OC_P8.ANALYTICS;