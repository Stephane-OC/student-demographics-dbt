# Student Demographics Analytics

This OpenClassrooms project uses dbt and Snowflake to analyze how the demographic profile of students starting Data programs changed from 2022 to 2025. The current pipeline produces annual headcounts and distributions by gender, age group, and region.

## Current milestone

The internal-data pipeline is implemented and validated. The latest dbt build completed successfully with **three models and three data tests**. All 12 year-and-dimension totals matched the annual headcounts in Snowflake.

### Pipeline

| Step | File or model | Purpose |
| --- | --- | --- |
| Set up Snowflake | `scripts/snowflake/01_setup_snowflake.sql` | Create the `P8_WH` warehouse, the `OC_P8` database, and the `RAW` and `ANALYTICS` schemas. |
| Import and verify the CSV | `scripts/snowflake/02_verifications_snowflake.sql` | Check the imported table's columns, row count, year range, student-year uniqueness, and missing gender values. |
| Declare the source | `models/sources.yaml` | Register `OC_P8.RAW.ETUDIANTS_DATA` as the dbt source `openclassrooms_raw.etudiants_data`. |
| Clean the source | `models/staging/stg_etudiants_data.sql` | Trim text, convert blank strings to SQL `NULL`, standardize the case of gender values, and preserve one row per student and start year. |
| Validate the staging model | `models/staging/stg_etudiants_data.yml` and `tests/assert_stg_etudiants_data_unique_etudiant_annee.sql` | Check that the student ID and start year are present and that each student-year pair is unique. |
| Summarize annual headcounts | `models/marts/mart_effectifs_annuels.sql` | Produce one row per year with the student headcount and the count and percentage of missing gender values. |
| Build demographic distributions | `models/marts/mart_repartition_sociodemographique.sql` | Produce one row per year, dimension, and observed category, with counts and shares of the annual headcount. |

dbt creates the staging model and both marts as views in `OC_P8.ANALYTICS`.

### Validation results

The source contains **4,647 student-year records**, **4,010 distinct students** across the full period, and **1,246 student-year records with missing gender**. Students who start a Data program in multiple years contribute to each relevant annual headcount.

| Start year | Students | Missing gender | Missing gender share |
| --- | ---: | ---: | ---: |
| 2022 | 1,696 | 706 | 41.63% |
| 2023 | 1,150 | 390 | 33.91% |
| 2024 | 850 | 86 | 10.12% |
| 2025 | 951 | 64 | 6.73% |

Each distribution uses the full annual headcount as its denominator, including missing values. Missing values form a separate `NULL` group within each dimension. Filter to one dimension at a time when summing counts because each student-year contributes to all three dimensions. The share of missing gender values varies substantially across years, which affects how the gender distributions can be compared.

## Set up dbt on Windows

### 1. Install the prerequisites and open the project

Install [Git for Windows](https://git-scm.com/download/win) and [Python for Windows](https://www.python.org/downloads/windows/). Open PowerShell in a dedicated parent folder for the project. Check that both commands are available.

```powershell
git --version
py --version
```

Copy the repository's clone URL from GitHub and replace `<repository-url>` below. For an existing checkout, open the folder containing `dbt_project.yml` and continue to step 2.

```powershell
git clone "<repository-url>" student_demographics
Set-Location .\student_demographics
```

### 2. Create a virtual environment and install dbt

Run these commands from the folder containing `dbt_project.yml`. The virtual environment lives one level above the project. If the parent folder already contains this project's `.venv`, skip the creation command. The requirements file installs the pinned dbt CLI and its dependencies.

```powershell
py -m venv ..\.venv
..\.venv\Scripts\python.exe -m pip install -r .\requirements-lock.txt
..\.venv\Scripts\dbt.exe --version
```

The validated project version is **dbt 2.0.11**. The version command verifies the local installation before you configure Snowflake. The explicit executable path runs dbt directly from the project's virtual environment.

## Connect dbt to Snowflake

### 1. Prepare the source table

1. Run `scripts/snowflake/01_setup_snowflake.sql` in Snowsight using the `SYSADMIN` role.
2. Obtain the source CSV from the OpenClassrooms project materials if you have access. Keep the working copy at `data/raw/student_demographics_raw.csv` and add `/data/raw/` to the project's `.gitignore`. Keep that copy local. A public demo can use clearly labeled synthetic data with the same six columns under `data/sample/`.
3. Import the source CSV into `OC_P8.RAW.ETUDIANTS_DATA`. Use the OpenClassrooms data dictionary to confirm the columns. Load `USER_ID` as text and `YEAR_PATH_STARTED` as a numeric field.
4. Run `scripts/snowflake/02_verifications_snowflake.sql` with the `P8_WH` warehouse. The expected counts in that script apply to the original course dataset.

Check that Git ignores the original CSV. The command should display the matching `.gitignore` rule.

```powershell
git check-ignore -v -- data/raw/student_demographics_raw.csv
```

### 2. Configure the local dbt profile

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

## Build and inspect the models

```powershell
..\.venv\Scripts\dbt.exe build --select "+mart_repartition_sociodemographique"
..\.venv\Scripts\dbt.exe show --inline "select * from {{ ref('mart_effectifs_annuels') }} order by annee"
..\.venv\Scripts\dbt.exe show --inline "select annee, axe, sum(nb_etudiants) as nb_etudiants from {{ ref('mart_repartition_sociodemographique') }} group by annee, axe order by annee, axe" --limit 12
```

With the supplied CSV, the build should report six successes. The last query should show the annual headcount three times for each year, once each for `genre`, `tranche_age`, and `region`.

## Next milestone

1. Select and document an official INSEE dataset for regional population comparisons.
2. Match student region labels to INSEE region codes and verify that the years and geographic coverage are comparable.
3. Add the INSEE source and comparison model to dbt, then validate the geographic mapping and comparison denominators.

The remaining project deliverables include documenting the data protection decisions, preparing the final analysis CSV, and summarizing the findings in a presentation of up to 15 slides.
