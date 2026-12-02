# Mining Safety & Maintenance BI

An end-to-end business intelligence project using public US Mine Safety and Health Administration (MSHA) data. It connects automated ingestion, a tested PostgreSQL warehouse, and a four-page Power BI report to investigate incident trends, equipment priorities, workforce experience, and national injury rates.

The business question is: **where should analysts focus further investigation to reduce injury burden and understand severe incidents?** The current implementation covers safety reporting. Maintenance work orders, equipment downtime, repair costs, and maintenance compliance are future extensions.

## Project summary

I built an end-to-end mining safety analytics platform using public MSHA data covering **276,013 accident, injury and illness reports** in the reviewed extract. The project demonstrates the full journey from source files to a data warehouse and interactive business reporting.

I used **Python and dlt** to ingest four datasets into **PostgreSQL**, then used **dbt and SQL** to clean and transform the data into a star schema with consistent business definitions and automated data-quality tests. **Apache Airflow** orchestrates ingestion and transformation, with scheduled execution, download retries and pipeline logging. **Docker** packages the database and orchestration environment for reproducible local setup.

I developed a four-page **Power BI report using DAX** to analyse incident trends, equipment involvement, workforce experience and national injury rates. Analysis of completed years identified a **24.9% reduction in the national injury rate between 2015 and 2025**, alongside an increase in fatalities from 2024 to 2025 and substantial gaps in equipment reporting. These findings support focused investigation rather than claims of causation.

**Skills demonstrated:** Python ingestion, SQL transformation, workflow orchestration, dimensional modelling, data-quality testing, DAX, dashboard design and business analysis.

## Power BI report

Open [MSHA_POWERBI.pbip](powerbi/MSHA_POWERBI.pbip) in Power BI Desktop. The project uses the accompanying report and semantic-model folders; keep all three together.

| Page | Business question | Main visuals and measures |
| --- | --- | --- |
| Safety overview | How are reported incidents and their consequences changing? | Report, injury, fatality and days-lost cards; quarterly incident trend; severity breakdown |
| Equipment safety priorities | Which equipment groups combine incident volume with severe outcomes? | Equipment fatalities; comparison table; days lost; fatalities per 1,000 reports; equipment-recording coverage |
| Mine & workforce detail | How do operator rates and injury counts vary across mines and experience bands? | Operator injuries, hours and injury rate; mine comparison; injuries by experience at the mine |
| National safety benchmark | Is the national injury rate improving when hours worked are considered? | National all-injury rate, injuries, fatalities and hours; quarterly rate trend; prior-year comparison; successful ETL timestamp |

The report uses a dark navy canvas, teal chart marks, light labels, and page-navigation buttons. In Desktop edit mode, use **Ctrl+click** on navigation buttons. Local pages provide mine-related slicers; the national page uses year and quarter only.

### Power BI report snapshots

Actual Power BI Desktop screenshots supplied on **1 December 2026**, showing the report's dark theme and four analytical pages. The screenshots retain their captured filters and imported data; their totals therefore differ from the **2015–2025, all-mine analysis** below.

#### Safety overview

The summary combines incident KPIs, the quarterly report trend, and a severity breakdown. **Captured filters:** Year = All, State = All, Commodity = All, Mine type = Underground. This is an underground-only view, not an all-mine total.

![Power BI Safety overview showing the underground mine selection, incident KPIs, quarterly trend and severity breakdown](docs/images/powerbi-safety-overview.png)

#### Equipment safety priorities

Equipment groups are compared by fatality count, report volume, days lost and fatalities per 1,000 reports. **Captured filters:** Year, State, Commodity and Equipment group = All. The Not recorded category remains visible, alongside the equipment-recording coverage KPI.

![Power BI Equipment safety priorities showing equipment coverage, fatalities by equipment group and the frequency and severity comparison table](docs/images/powerbi-equipment-priorities.png)

#### Mine & workforce detail

Operator injuries and hours provide an exposure-based mine comparison, while the experience chart shows the distribution of injury counts. **Captured filters:** Year, State, Commodity and Mine = All. Operator injury rates exclude contractor injuries; the days-lost measure includes all reported workers.

![Power BI Mine and workforce detail showing operator injury KPIs, injuries by experience at the mine and the mine comparison table](docs/images/powerbi-mine-workforce.png)

#### National safety benchmark

The national page combines operator and contractor hours to calculate injury rates. **Captured filters:** Year = All and Quarter = All. The screenshot displays the imported model's last successful ETL timestamp as **27 November 2026, 13:23**; this differs from the later warehouse log reviewed for the analysis below. Select a specific year or matched period before interpreting the prior-year comparison card.

![Power BI National safety benchmark showing the all-injury rate, national injury and fatality totals, quarterly rate trend and imported ETL timestamp](docs/images/powerbi-national-benchmark.png)

To reproduce the findings below, refresh the imported model, select **2015–2025**, and clear local slicers, including the Underground selection shown in the Safety overview screenshot.

## Qlik Sense version

A [Qlik Sense starter kit](qliksense/README.md) reuses the same warehouse and metric definitions. It includes a PostgreSQL load script, **18 master-measure expressions**, the same four analytical sheet specifications, and an installable navy/teal theme package.

The Qlik model connects accident and operator facts through a mine-quarter link table to avoid unintended multi-field associations. National measures use independent year and quarter filters, and operator measures are guarded against accident-detail selections that have no matching exposure denominator.

**Status:** source SQL has been checked against PostgreSQL, but Qlik Sense is not yet set up. A native `.qvf` app, Qlik reload, rendered sheets and Qlik screenshots remain pending; the existing Power BI screenshots do not represent Qlik Sense.

## Verified business insights

**Analysis reviewed: 1 December 2026.** Findings below were recalculated with read-only SQL against the local warehouse, using the same definitions as the report measures. They are not estimates taken from the design mockup.

The main comparison period is **1 January 2015–31 December 2025**, across all mines, states and commodities. The extract also contains 2026 reports through **16 November 2026**; that incomplete year is excluded from full-year comparisons. Figures are reproducible in [docs/insights.sql](docs/insights.sql).

| Measure | 2015–2025 result |
| --- | ---: |
| Accident, injury and illness reports | 70,715 |
| Reports classified as employee injuries, including fatalities | 59,904 |
| Fatalities | 336 |
| Reported days away from work | 2,008,745 |
| Reports without equipment recorded | 39,453 / 70,715 — 55.8% |

### 1. National injury frequency improved, but fatal outcomes need separate attention

The calculated national all-injury rate fell from **2.31 injuries per 200,000 hours in 2015 to 1.73 in 2025**, a **24.9% decrease** using unrounded rates. It also fell **4.9% between 2024 and 2025**. However, fatalities increased from **28 to 34** over that latest full-year comparison, a **21.4% increase**.

**Business implication:** a falling all-injury rate does not demonstrate that fatal outcomes are improving. Review injury frequency and fatalities separately, and investigate the circumstances behind the additional fatal reports before attributing the change to a cause.

| Year | Employee injuries | Fatalities | Hours worked | Calculated all-injury rate |
| --- | ---: | ---: | ---: | ---: |
| 2023 | 5,191 | 40 | 563,952,335 | 1.84 |
| 2024 | 5,141 | 28 | 564,067,800 | 1.82 |
| 2025 | 4,856 | 34 | 560,336,875 | 1.73 |

These are rates calculated by this project's pipeline, rather than a claim of exact equality with published MSHA figures. The existing published-rate benchmark allows a 5% difference and is configured as a warning test.

### 2. High-frequency injuries and fatal incidents have different concentrations

**Handling of materials** and **slip or fall of person** classifications account for **33,318 injuries**, or **55.6% of all injuries**, and **1,166,020 days lost**, or **58.0% of recorded days lost**. In contrast, **powered haulage** and **machinery** account for **195 fatalities**, or **58.0% of fatalities**.

**Business implication:** use separate investigation priorities for frequent injuries and severe outcomes. Material handling and falls warrant attention for their large injury and days-lost burden; haulage and machinery warrant a dedicated review of fatal incident patterns. Classification alone does not establish equipment failure or maintenance as the cause.

### 3. Equipment priorities depend on whether volume or severity is being assessed

Among named equipment groups, haul trucks have the highest fatality count: **53 fatalities across 2,710 reports**. Conveyors and chutes have the highest fatality-to-report ratio among named groups: **31.25 fatalities per 1,000 reports**, based on **28 fatalities across 896 reports**.

| Equipment group | Reports | Fatalities | Fatalities per 1,000 reports |
| --- | ---: | ---: | ---: |
| Haul trucks | 2,710 | 53 | 19.56 |
| Loaders and LHDs | 2,882 | 32 | 11.10 |
| Light vehicles and support | 2,636 | 30 | 11.38 |
| Conveyors and chutes | 896 | 28 | 31.25 |
| Shovels and excavators | 1,086 | 25 | 23.02 |

Mobile equipment is associated with **169 of the 271 fatalities for which equipment was recorded (62.4%)**. This denominator excludes the **65 fatalities with equipment unrecorded**.

**Business implication:** review haul trucks for fatality burden and conveyors for severity among recorded reports. These ratios do not measure failure probability or risk per machine operating hour; equipment exposure data is unavailable.

### 4. Workers new to a mine form a substantial share of reported injuries

Workers with **under one year at the mine** account for **17,423 injuries (29.1%)** and **123 fatalities (36.6%)**. The **one-to-five-year** experience band has the largest injury count: **20,698**.

**Business implication:** investigate onboarding, task assignment, supervision and experience alongside incident circumstances. Experience at the mine is not the same as total mining experience. Without workforce counts or hours by experience band, these shares cannot establish that newer workers have a higher injury rate.

### 5. Underground operations have the highest reported aggregate operator injury rate

| Mine type | Operator injuries | Operator hours | Injuries per 200,000 operator hours |
| --- | ---: | ---: | ---: |
| Underground | 18,434 | 1,076,629,583 | 3.42 |
| Facility | 7,195 | 618,375,808 | 2.33 |
| Surface | 26,878 | 3,197,935,117 | 1.68 |

The underground aggregate rate is approximately **2.04 times** the surface rate. Surface operations have more operator injuries in absolute terms, illustrating why counts and rates answer different questions.

**Business implication:** investigate underground operations using exposure-normalized measures, while retaining absolute counts for resource planning. These are unadjusted comparisons using current mine attributes; they do not control for task mix or prove that mine type causes injuries. Nine mine-quarter records have operator injuries without positive reported hours, so individual mine rankings require additional checks.

### 6. Equipment completeness is a major constraint on interpretation

Equipment is unrecorded in **55.8% of reports** and for **65 of 336 fatalities (19.3%)**. Missing equipment therefore affects a large share of the injury burden and a material share of fatal outcomes.

**Business implication:** retain a visible Not recorded category and the equipment-coverage KPI. Investigate whether missingness varies by period, mine or severity before generalizing the recorded-equipment findings to all incidents. A missing equipment entry does not prove that no equipment was involved.

## Interpretation and data-quality limits

- **Report counts are not necessarily unique physical incidents.** `[Accidents]` counts report rows. `[Injuries]` counts rows with the project's injury flag, rather than summing the separate `injury_count` source field. Illness-only and no-injury reports are excluded from the injury measure.
- **Rate denominators must match the population.** National rates use operator plus contractor injuries and hours. Mine-level operator rates exclude contractor injuries because contractor hours are not allocated to individual mines in this source.
- **Sum first, then divide.** Rates are calculated from total injuries and total hours; do not average rates across mines or quarters.
- **Quarterly exposure data needs quarterly or annual filtering.** Its date key is the first day of each quarter. Daily or arbitrary monthly selections can omit exposure records.
- **2026 is incomplete.** The current extract has 4,965 reports and 31 fatalities in 2026, but must not be compared directly with an entire prior year. Late reporting and revisions can also change recent values.
- **Days lost are reported days away from work.** They are not equipment downtime, a repair-cost estimate, or a complete economic-loss measure. Recent reports have had less time to accumulate days lost.
- **Current attributes are not historical ownership.** `dim_mine` describes current mine attributes. An SCD Type 2 snapshot captures changes observed between pipeline runs, but does not reconstruct all historical ownership from 2000 onward.
- **Freshness is distinct from validation.** The latest successful ETL log reviewed was **1 December 2026, 12:22 SAST**. This does not by itself prove that every warning test passed or that Power BI's imported cache was refreshed.

## Architecture and stack

![Project architecture showing MSHA data ingestion with Python and dlt, Airflow orchestration, dbt transformations, the PostgreSQL warehouse, and Power BI reporting](docs/images/project-architecture.png)

[Open the full-size architecture diagram](docs/images/project-architecture.png).

**Architecture pattern: ELT** — source data is extracted and loaded first, then transformed within PostgreSQL using dbt. Airflow orchestrates the pipeline; Power BI's imported model requires its own refresh.

| Component | Implementation |
| --- | --- |
| Warehouse | PostgreSQL 16 in Docker |
| Ingestion | Python, pandas and dlt; four MSHA extracts loaded as text and replaced on refresh |
| Orchestration | Apache Airflow; ingestion cron configured for Saturdays at 10:00; default timezone Africa/Johannesburg |
| Transformation | dbt staging, intermediate, marts and mine-history snapshots |
| BI | Existing Power BI project with DAX measures and four report pages |
| Validation | Uniqueness, relationships, date parsing, equipment mapping, fatality reconciliation and published-rate comparison |
| Environment | Docker Compose runs PostgreSQL and Airflow services; the Airflow image includes ingestion dependencies and a separate dbt virtual environment |
| Qlik Sense | Starter load script, measures, sheet specifications and dark theme; native app setup and validation pending |
| Future extensions | Qlik Sense app completion and synthetic maintenance data sharing the equipment dimension |

The source files are configured in [ingestion/msha.py](ingestion/msha.py). See the [dbt overview](dbt/mining_dw/models/overview.md), [model descriptions](dbt/mining_dw/models/marts/_marts__models.yml), and [business definitions](dbt/mining_dw/models/marts/_marts__docs.md).

### How the components work together

1. **Ingest the source data.** [Python ingestion](ingestion/msha.py) downloads four ZIP extracts: mines, accident reports, mine employment/production, and contractor employment/production. It reads the pipe-delimited files in 50,000-row chunks and loads them with dlt. Each refresh replaces the raw tables, preserving source columns as text for downstream transformation.
2. **Store and organise the data.** [PostgreSQL initialization](warehouse/init/01_init.sql) creates the raw, staging, intermediate, marts and ETL schemas, plus a pipeline run-log table. [Docker Compose](docker-compose.yml) provides persistent database storage and the services needed to run Airflow locally.
3. **Transform and model the data.** [dbt configuration](dbt/mining_dw/dbt_project.yml) separates staging views, intermediate business rules and reporting tables. Staging renames fields, converts dates and numbers, and cleans text. Intermediate models classify injury severity, equipment groups, mine status and experience bands. Reporting marts provide date, mine and equipment dimensions alongside accident-report, mine-quarter and national-quarter fact tables.
4. **Validate data and retain observed history.** dbt tests check keys, relationships, accepted values and business reconciliations. Equipment types are mapped into 13 named groups plus Not recorded. A [mine snapshot](dbt/mining_dw/snapshots/snap_msha__mines.yml) uses SCD Type 2 to retain ownership, operator and status changes observed between runs. The published-rate comparison is a warning test with a 5% tolerance.
5. **Orchestrate the workflow.** The [ingestion DAG](airflow/dags/msha_ingestion.py) schedules downloads and loads, retries failed downloads, and logs loaded row counts. Only after all four loads succeed does it publish the raw-data asset. This triggers the [dbt DAG](airflow/dags/dbt_build.py), which builds models, seeds, snapshots and tests, generates documentation, and logs success or failure.
6. **Deliver business insights.** The [Power BI project](powerbi/MSHA_POWERBI.pbip) imports the reporting marts. DAX measures calculate counts, days lost, recording coverage, injury rates and prior-year comparisons. Interactive slicers and page navigation let readers move from safety trends to equipment, workforce and national analysis. Power BI's imported data requires a separate refresh after warehouse updates.

### An important analytical design decision

National and mine-level rates use different populations. National rates include **operator and contractor injuries and hours**. Mine-level rates use **operator injuries and operator hours only**, because the contractor employment extract has no mine ID. Keeping those populations aligned avoids dividing contractor-inclusive injury counts by operator-only hours.

This distinction, together with the separation of incident counts, exposure-based rates and data completeness, demonstrates the business reasoning behind the model and report.

### Supporting project documentation

| Document | Purpose |
| --- | --- |
| [Project notes](docs/notes.md) | Development learning log and earlier exploratory findings; use the explicitly scoped, verified findings in this README for current comparisons |
| [Raw column inventory](docs/raw_columns.txt) | Source fields for mines, accidents and mine employment/production |
| [Contractor column inventory](docs/raw_contractor_columns.txt) | Contractor employment fields and the absence of a mine identifier |
| [Source profiling](docs/profile_values.txt) | Observed category values and counts used to inform cleaning and classification |
| [Reproducible insight queries](docs/insights.sql) | Read-only SQL supporting the business findings in this README |

### Data lineage

![dbt lineage connecting MSHA source data, transformations, reporting marts and validation tests](docs/images/lineage_graph.png)

## Run locally

1. Copy `.env.example` to `.env` and configure the database and Airflow credentials. Do not commit `.env`.
2. Start the stack with `docker compose up -d`.
3. Open Airflow at [localhost:8080](http://localhost:8080), sign in, and run `check_warehouse` to check connectivity.
4. Enable and trigger `msha_ingestion`. Successful ingestion updates the raw-data asset, which schedules `dbt_build`.
5. Confirm the dbt tasks and relevant tests complete; review warnings as well as failures.
6. Open [powerbi/MSHA_POWERBI.pbip](powerbi/MSHA_POWERBI.pbip), configure the local PostgreSQL connection if requested, and refresh the imported model.
7. Select 2015–2025 and clear local slicers when reproducing the findings above. National comparisons use year and quarter filters only.

To reproduce the README analysis, execute [docs/insights.sql](docs/insights.sql) against the `mining_dw` database in a SQL client. It runs inside a read-only transaction and returns the evidence for the findings without modifying data.
