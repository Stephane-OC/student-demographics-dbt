# Student Demographics Analytics

[Version française](./README.fr.md)

![OpenClassrooms student demographics project, 2022-2025](docs/images/student-demographics-banner.png)

How did the profile of students starting OpenClassrooms Data programs change from 2022 to 2025? This project uses Snowflake and dbt to count students, describe their demographic profiles and compare their regional distribution with INSEE population estimates.

The latest full build on the original inputs produced **6 views and passed 8 data tests**. The final analysis CSV contains **152 rows**. If you are taking over an existing installation with both source tables populated, start with the source checks in step 2, then connect with your own login and run steps 3-6.

## 1. Set up dbt on Windows

### Install the prerequisites and open the project

Install [Git for Windows](https://git-scm.com/download/win) and [Python for Windows](https://www.python.org/downloads/windows/). Open PowerShell in a dedicated parent folder for the project. Check that both commands are available.

```powershell
git --version
py --version
```

Copy the repository's clone URL from GitHub and replace `<repository-url>` below. For an existing checkout, open the folder containing `dbt_project.yml` and continue with the virtual environment instructions below.

```powershell
git clone "<repository-url>" student_demographics
Set-Location .\student_demographics
```

### Create a virtual environment and install dbt

Run these commands from the folder containing `dbt_project.yml`. The virtual environment lives one level above the project. If the parent folder already contains this project's `.venv`, skip the creation command. The requirements file installs the pinned dbt CLI and its dependencies.

```powershell
py -m venv ..\.venv
..\.venv\Scripts\python.exe -m pip install -r .\requirements-lock.txt
..\.venv\Scripts\dbt.exe --version
```

The validated project version is **dbt 2.0.11**. The version command verifies the local installation before you configure Snowflake. The explicit executable path runs dbt directly from the project's virtual environment.

## 2. Prepare and check the two sources in Snowflake

Use a Snowflake account where you can create the project objects or access an existing installation. Open the numbered SQL files in Snowsight. Run setup scripts when setting up a fresh environment. On an existing installation, check the tables before loading a CSV again, since the default load method appends rows.

| Order | File or action | What to check |
| --- | --- | --- |
| 01 | `scripts/snowflake/01_setup_snowflake.sql` | Set up warehouse `P8_WH`, database `OC_P8`, and schemas `RAW` and `ANALYTICS` using the project role `SYSADMIN`. |
| Load students | Obtain `student_demographics_raw.csv` from the course materials if you have access. In Snowsight, choose **Upload local files** and load it into `OC_P8.RAW.ETUDIANTS_DATA`. | Match the CSV header to the six fields below. Keep the local copy under `data/raw/`. |
| 02 | `scripts/snowflake/02_verifications_snowflake.sql` | Check the student columns, row count, years, unique student-year pairs and missing gender values. |
| 03 | `scripts/snowflake/03_verifications_regions_openclassrooms.sql` | Inspect the region labels used by OpenClassrooms before matching them to INSEE regions. |
| 04 | `scripts/snowflake/04_setup_insee.sql` | Prepare `OC_P8.RAW.INSEE_POPULATION_REGIONS` for the population estimates. |
| Load INSEE | Upload the repository file `data/reference/insee/insee_population_regions_2022_2025.csv` into the table from step 04. | Check the preview maps `ANNEE`, `CODE_REGION`, `REGION` and `POPULATION`. Region codes are two-character text values, including leading zeros. |
| 05 | `scripts/snowflake/05_verifications_insee.sql` | Expect 72 rows across 2022-2025, with 18 distinct regions per year, including five overseas regions. |

The student input contains `USER_ID` (text), `PATH_CATEGORY_NAME`, `AGE_GROUP`, `GENDER`, `REGION` and `YEAR_PATH_STARTED` (numeric). To reproduce the published counts, use the original course input. A clearly labeled synthetic sample with the same columns can demonstrate the workflow with different results.

Keep the original student CSV local. From the project directory, the following command should show the matching ignore rule. If needed, add `/data/raw/` to the project's `.gitignore`.

```powershell
git check-ignore -v -- data/raw/student_demographics_raw.csv
```

## 3. Connect dbt with your own Snowflake login

Create or update `%USERPROFILE%\.dbt\profiles.yml` outside the repository. Replace the placeholders with your Snowflake account identifier and the user's Snowflake `LOGIN_NAME`. The example uses the password-and-MFA method that was validated for the development setup.

```yaml
student_demographics:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: "<organization>-<account>"
      user: "<Snowflake login name>"
      authenticator: username_password_mfa
      password: "{{ env_var('DBT_ENV_SECRET_SNOWFLAKE_PASSWORD') }}"
      role: SYSADMIN
      warehouse: P8_WH
      database: OC_P8
      schema: ANALYTICS
      threads: 1
```

At the masked prompt, enter your current Snowflake password. Run the remaining commands in the same PowerShell session. In a new terminal, set the password variable again before running commands that connect to Snowflake.

```powershell
$snowflakePassword = Read-Host "Snowflake password" -AsSecureString
$env:DBT_ENV_SECRET_SNOWFLAKE_PASSWORD = [System.Net.NetworkCredential]::new('', $snowflakePassword).Password
..\.venv\Scripts\dbt.exe debug
```

A new PowerShell session needs its own password variable. If you already use the project's local encrypted password file on this Windows account, you can replace the `Read-Host` line with the following command. Then run the environment-variable assignment and `dbt debug` above in the same terminal. Someone setting up their own machine can use the masked prompt.

```powershell
$snowflakePassword = Get-Content -LiteralPath "$env:USERPROFILE\.dbt\snowflake-password.dpapi" | ConvertTo-SecureString
```

## 4. Build and validate the models

From the directory containing `dbt_project.yml`, run the full build once the connection test succeeds.

```powershell
..\.venv\Scripts\dbt.exe build
```

With the original inputs, expect **14 successes**. The two source declarations in `models/sources.yaml` point dbt to the tables in `RAW`. The build creates the following views in `OC_P8.ANALYTICS`.

| Model | What one row represents |
| --- | --- |
| `stg_etudiants_data` | One student and start year, with text cleaned and blank values standardized. |
| `stg_insee_population_regions` | One INSEE region and year, with its region code and population. |
| `mart_effectifs_annuels` | One year, including student headcount and missing gender. |
| `mart_repartition_sociodemographique` | One year, dimension and observed category, with a count and share. |
| `mart_comparaison_regionale` | One metropolitan region and year, with student share, population share and their difference in percentage points. |
| `mart_export_analyse` | One aggregate result for annual headcount, demographic profile or regional comparison. This view feeds the final CSV. |

The eight tests check two required student fields, uniqueness per student and year, INSEE coverage, student-region matching, regional totals, small groups in the export, and reconciliation of exported profile counts. Both inputs are loaded into Snowflake directly. The project therefore uses no dbt seeds or snapshots.

### Student headcounts

The source contains **4,647 student-year records**, **4,010 distinct students** across the full period, and **1,246 student-year records with missing gender**. Students who start a Data program in multiple years contribute to each relevant annual headcount.

| Start year | Students | Missing gender | Missing gender share |
| --- | ---: | ---: | ---: |
| 2022 | 1,696 | 706 | 41.63% |
| 2023 | 1,150 | 390 | 33.91% |
| 2024 | 850 | 86 | 10.12% |
| 2025 | 951 | 64 | 6.73% |

In the demographic distribution mart, each distribution uses the full annual headcount as its denominator, including missing values. Missing values form a separate `NULL` group within each dimension. Filter to one dimension at a time when summing counts because each student-year contributes to all three dimensions. The share of missing gender values varies substantially across years, which affects how the gender distributions can be compared.

## 5. Download the final analysis CSV

1. Open `scripts/snowflake/06_export_analyse.sql` in Snowsight with warehouse `P8_WH`.
2. Run the first query to check the row counts below.
3. Select and run the **last SELECT** in the script. Its result contains all 12 export columns. In **Results**, use the download arrow and choose **CSV**.
4. Save the file as `analyse_demographique_2022_2025.csv`. For local charts or a project handover, a convenient location is `../exports/`, alongside the repository folder.

| Value of `ANALYSE` | Expected rows | How to use it |
| --- | ---: | --- |
| `effectifs_annuels` | 4 | Plot the number of students by start year. |
| `profil_etudiants` | 96 | Filter to one `AXE` at a time, such as `genre`, `tranche_age` or `region`. Each uses the full annual cohort. |
| `comparaison_regionale` | 52 | Compare the 13 metropolitan regions for each of the four years. |
| **Total** | **152** | Excludes the CSV header. |

For the regional comparison, both shares use metropolitan totals. OpenClassrooms groups overseas regions together, while INSEE records them separately. Corsica remains in the comparison even when its student count is zero. A positive `ECART_POINTS` means the region accounts for a larger share of metropolitan students than of the metropolitan population. The INSEE benchmark includes all ages. Percentage columns already use a 0-100 scale.

For a handover, share the queries and tests so the next person can reproduce the export with their own access. The analysis CSV contains aggregated results. Keep it local for the presentation unless the course's distribution terms permit publication.

## 6. Reproduce the five charts in Snowflake

After building the dbt views, open each SQL file below in a separate Snowsight Workspace tab. Run its SELECT with **Ctrl + Enter**. Check the columns in **Table**, then switch to **Chart**. All five queries read `OC_P8.ANALYTICS.MART_EXPORT_ANALYSE` directly. You can reproduce the visuals without uploading the exported CSV.

| Question and SQL file | Chart settings | Check the result |
| --- | --- | --- |
| How did annual student counts change? [07 · Annual headcounts](scripts/snowflake/07_graphique_effectifs_annuels.sql) | **Line chart**. X = `ANNEE` in ascending order, Y = `NB_ETUDIANTS`. Group by = None. | From left to right the values are **1,696 → 1,150 → 850 → 951**. The decline through 2024 is followed by a rebound of 101 students in 2025. |
| How did the age profile change? [08 · Age groups](scripts/snowflake/08_graphique_tranches_age.sql) | **Stacked bar chart**. X = `ANNEE`, Y = `PCT_ETUDIANTS`, Aggregate = Sum, Group by = `TRANCHE_AGE`. | Expect four bars and eight age groups. Each bar totals approximately 100% after rounding. Use one colour per age group and retain the legend. |
| How complete was gender reporting? [09 · Missing gender](scripts/snowflake/09_graphique_genre_non_renseigne.sql) | **Line chart**. X = `ANNEE`, Y = `PCT_GENRE_NON_RENSEIGNE`. Group by = None. | The missing share fell from **41.63%** in 2022 to **6.73%** in 2025. See chart 11 for the full distribution. |
| Which metropolitan regions were over- or under-represented in 2025? [10 · Regional gaps](scripts/snowflake/10_graphique_ecarts_regionaux_2025.sql) | **Bar chart**. Set X = `REGION` and Y = `ECART_POINTS`, then enable **Flip orientation**. Keep zero visible. Disable **Abbreviate large numbers** for decimal labels. | Expect 13 bars. Île-de-France accounts for **41.82%** of metropolitan students and **18.85%** of the metropolitan population, a gap of **+22.97 percentage points**. |
| How did the gender distribution change? [11 · Gender distribution](scripts/snowflake/11_graphique_repartition_genre.sql) | **Stacked bar chart**. X = `ANNEE`, Y = `PCT_ETUDIANTS`, Aggregate = Sum, Group by = `GENRE`. | Expect one bar per year, totalling about 100%. Keep `Non renseigné` in each cohort. Its segment should match the percentage in chart 09 for the same year. |