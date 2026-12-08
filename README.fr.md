# Évolution du profil des étudiants des parcours Data

[English version](./README.md)

![Profil des étudiants OpenClassrooms de 2022 à 2025](docs/images/student-demographics-banner.png)

Comment le profil des étudiants qui commencent un parcours Data chez OpenClassrooms évolue-t-il entre 2022 et 2025 ? Le projet suit les effectifs, l’âge, le genre et la région des étudiants. Les estimations de population de l’Insee permettent de comparer la répartition des étudiants avec celle de la population métropolitaine.

Snowflake héberge les données et exécute les requêtes SQL. dbt organise les transformations et les tests. Avec les fichiers d’origine, le projet produit six vues, réussit huit tests et fournit un CSV de 152 lignes de résultats.

## 1. Installer dbt sous Windows

Installer [Python pour Windows](https://www.python.org/downloads/windows/). Pour travailler depuis GitHub, installer aussi [Git pour Windows](https://git-scm.com/download/win) et cloner le dépôt. Avec le ZIP de la soutenance, décompresser l’archive et ouvrir PowerShell dans le dossier du workflow, au même niveau que `dbt_project.yml`.

Créer l’environnement Python dans le dossier parent. Si cet environnement existe déjà pour le projet, commencer à la deuxième commande.

```powershell
py -m venv ..\.venv
..\.venv\Scripts\python.exe -m pip install -r .\requirements-lock.txt
..\.venv\Scripts\dbt.exe --version
```

La version utilisée pour ce projet est dbt 2.0.11. Le chemin vers `dbt.exe` permet d’utiliser directement la version installée dans cet environnement.

## 2. Préparer les deux sources dans Snowflake

Les scripts numérotés se trouvent dans [scripts/snowflake](./scripts/snowflake/). Les ouvrir dans Snowsight. Si les tables contiennent déjà les données, commencer par les contrôles avant tout nouvel import. Un deuxième chargement peut ajouter les mêmes lignes.

1. Exécuter [01_setup_snowflake.sql](scripts/snowflake/01_setup_snowflake.sql) avec le rôle prévu pour le projet, `SYSADMIN`. Le script prépare le warehouse `P8_WH`, la base `OC_P8` et les schémas `RAW` et `ANALYTICS`.
2. Charger le CSV étudiants fourni avec le cours dans `OC_P8.RAW.ETUDIANTS_DATA`. Vérifier les six colonnes dans l’aperçu : `USER_ID`, `PATH_CATEGORY_NAME`, `AGE_GROUP`, `GENDER`, `REGION` et `YEAR_PATH_STARTED`. Le fichier individuel reste en local. Il faut disposer du fichier d’origine ou avoir accès à la table déjà chargée pour reproduire les effectifs publiés.
3. Exécuter [02_verifications_snowflake.sql](scripts/snowflake/02_verifications_snowflake.sql) pour vérifier les volumes, la période, l’unicité du couple étudiant et année, et les valeurs manquantes du genre. Le [script 03](scripts/snowflake/03_verifications_regions_openclassrooms.sql) permet ensuite de vérifier les libellés de région avant le rapprochement avec l’Insee.
4. Exécuter [04_setup_insee.sql](scripts/snowflake/04_setup_insee.sql), puis charger le [CSV régional de l’Insee](data/reference/insee/insee_population_regions_2022_2025.csv) dans `OC_P8.RAW.INSEE_POPULATION_REGIONS`. Vérifier les colonnes `ANNEE`, `CODE_REGION`, `REGION` et `POPULATION`. Le code région est du texte pour conserver le zéro initial.
5. Exécuter [05_verifications_insee.sql](scripts/snowflake/05_verifications_insee.sql). Les estimations régionales de population au 1er janvier, édition 2026, donnent ici 72 lignes pour la période étudiée, soit 18 régions par année dont cinq en outre-mer.

## 3. Connecter dbt à Snowflake

Dans le dossier personnel Windows, créer ou compléter `%USERPROFILE%\.dbt\profiles.yml`. Remplacer les deux valeurs entre chevrons par l’identifiant du compte Snowflake et le nom de connexion de l’utilisateur.

```yaml
student_demographics:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: "<organisation>-<compte>"
      user: "<nom de connexion Snowflake>"
      authenticator: username_password_mfa
      password: "{{ env_var('DBT_ENV_SECRET_SNOWFLAKE_PASSWORD') }}"
      role: SYSADMIN
      warehouse: P8_WH
      database: OC_P8
      schema: ANALYTICS
      threads: 1
```

Dans PowerShell, saisir le mot de passe à l’invite masquée et tester la connexion.

```powershell
$snowflakePassword = Read-Host "Mot de passe Snowflake" -AsSecureString
$env:DBT_ENV_SECRET_SNOWFLAKE_PASSWORD = [System.Net.NetworkCredential]::new('', $snowflakePassword).Password
..\.venv\Scripts\dbt.exe debug
```

La variable est propre au terminal ouvert. Si un fichier chiffré a déjà été configuré sur ce compte Windows, la commande suivante peut remplacer la ligne `Read-Host`. Exécuter ensuite l’affectation de la variable et `dbt debug` dans le même terminal.

```powershell
$snowflakePassword = Get-Content -LiteralPath "$env:USERPROFILE\.dbt\snowflake-password.dpapi" | ConvertTo-SecureString
```

## 4. Construire les vues et vérifier les résultats

```powershell
..\.venv\Scripts\dbt.exe build
```

[models/sources.yaml](models/sources.yaml) déclare les deux tables sources de `RAW`. Les modèles de [staging](models/staging/) préparent les données. Les [marts](models/marts/) construisent ensuite les indicateurs dans `OC_P8.ANALYTICS`.

| Vue | Ce que représente une ligne |
| --- | --- |
| `stg_etudiants_data` | Un étudiant pour une année de début de parcours, après nettoyage des champs texte. |
| `stg_insee_population_regions` | La population d’une région Insee pour une année. |
| `mart_effectifs_annuels` | L’effectif d’une année et le nombre de genres non renseignés. |
| `mart_repartition_sociodemographique` | L’effectif et la part d’une catégorie pour une année et un axe d’analyse. |
| `mart_comparaison_regionale` | La part étudiante, la part de population et leur écart en points pour une région métropolitaine et une année. |
| `mart_export_analyse` | Un résultat agrégé destiné au CSV et aux graphiques. |

Le build de référence compte 14 succès. Les huit tests portent sur deux champs obligatoires, l’unicité du couple étudiant et année, la couverture Insee, la correspondance des régions, les totaux régionaux, les petits effectifs et la cohérence des totaux des profils exportés.

Sur les quatre années, la source contient **4 647 observations pour 4 010 étudiants distincts**. Un étudiant qui commence un parcours sur deux années différentes compte dans les deux cohortes. Le genre manque dans 1 246 observations.

| Année de début | Étudiants | Genre non renseigné | Part non renseignée |
| --- | ---: | ---: | ---: |
| 2022 | 1 696 | 706 | 41,63 % |
| 2023 | 1 150 | 390 | 33,91 % |
| 2024 | 850 | 86 | 10,12 % |
| 2025 | 951 | 64 | 6,73 % |

Pour lire une répartition, sélectionner un seul axe à la fois. Chaque étudiant contribue à la répartition par âge, à celle par genre et à celle par région. Le dénominateur est l’effectif annuel complet, valeurs manquantes comprises. La forte variation du taux de genre non renseigné invite à interpréter avec prudence l’évolution des parts par genre.

## 5. Exporter le CSV final

Ouvrir [06_export_analyse.sql](scripts/snowflake/06_export_analyse.sql) dans Snowsight avec le warehouse `P8_WH`. La première requête vérifie le nombre de lignes par analyse. Sélectionner ensuite le dernier `SELECT`, l’exécuter et télécharger le résultat au format CSV depuis **Results**.

L’export contient 12 colonnes et 152 lignes hors en-tête. La colonne `ANALYSE` permet de retrouver les résultats :

| Valeur | Lignes | Contenu |
| --- | ---: | --- |
| `effectifs_annuels` | 4 | Un effectif par année. |
| `profil_etudiants` | 96 | Les profils par année, à filtrer sur `genre`, `tranche_age` ou `region`. |
| `comparaison_regionale` | 52 | Les 13 régions métropolitaines sur quatre ans. |

Les deux parts de la comparaison régionale utilisent les totaux métropolitains. Les données étudiantes regroupent les régions d’outre-mer, tandis que l’Insee les distingue. La Corse reste dans le calcul même lorsque son effectif étudiant est nul. La population de référence inclut tous les âges. Les pourcentages sont déjà exprimés sur une échelle de 0 à 100.

## 6. Reproduire les cinq graphiques

Dans Snowsight, ouvrir chaque script dans un onglet, exécuter le `SELECT` avec **Ctrl + Entrée**, vérifier les colonnes dans **Table**, puis passer à **Chart**. Les cinq scripts interrogent directement `OC_P8.ANALYTICS.MART_EXPORT_ANALYSE`.

| Script | Réglage dans Snowsight | Repère de lecture |
| --- | --- | --- |
| [07 Effectifs annuels](scripts/snowflake/07_graphique_effectifs_annuels.sql) | Courbe. X = `ANNEE` croissante, Y = `NB_ETUDIANTS`, sans regroupement. | Après le minimum de 850 en 2024, l’effectif remonte à 951 en 2025. |
| [08 Tranches d’âge](scripts/snowflake/08_graphique_tranches_age.sql) | Barres empilées. X = `ANNEE`, Y = somme de `PCT_ETUDIANTS`, regroupement par `TRANCHE_AGE`. | Huit tranches d’âge. Chaque barre annuelle représente environ 100 % après arrondi. |
| [09 Genre non renseigné](scripts/snowflake/09_graphique_genre_non_renseigne.sql) | Courbe. X = `ANNEE`, Y = `PCT_GENRE_NON_RENSEIGNE`, sans regroupement. | La part passe de 41,63 % en 2022 à 6,73 % en 2025. |
| [10 Écarts régionaux en 2025](scripts/snowflake/10_graphique_ecarts_regionaux_2025.sql) | Barres. X = `REGION`, Y = `ECART_POINTS`. Activer **Flip orientation**, garder le zéro visible et désactiver **Abbreviate large numbers**. | L’Île-de-France représente 41,82 % des étudiants métropolitains et 18,85 % de la population métropolitaine, soit un écart de +22,97 points. |
| [11 Répartition par genre](scripts/snowflake/11_graphique_repartition_genre.sql) | Barres empilées. X = `ANNEE`, Y = somme de `PCT_ETUDIANTS`, regroupement par `GENRE`. | Garder « Non renseigné ». Sa part correspond à la valeur du graphique 09 pour la même année. |
