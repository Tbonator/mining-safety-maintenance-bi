# Mining Intelligence — Qlik Sense starter kit

This is the Qlik Sense authoring version of the existing Power BI project. It reuses the same PostgreSQL marts and metric definitions, with a Qlik-specific associative model and a dark navy/teal theme.

**Status:** source load script, 18 master-measure definitions, four sheet specifications, and a theme package are prepared. Qlik Sense is not set up in the current environment. No native `.qvf` application has been created, reloaded, rendered or published, and the expressions and theme have not been executed in a Qlik engine.

## Files

| File | Use |
| --- | --- |
| [load.qvs](load.qvs) | Paste into the Qlik Data load editor after creating the PostgreSQL connection |
| [master-measures.json](master-measures.json) | Copy expressions into master measures; this is an authoring specification, not a native import file |
| [sheets.json](sheets.json) | Four-sheet layout, fields, measures and sorting specifications; build these sheets in Qlik |
| [mining-intelligence-theme.zip](mining-intelligence-theme.zip) | Theme extension package for installation in Qlik |
| [theme/theme.json](theme/theme.json) | Editable theme source |
| [validate_sources.py](validate_sources.py) | Read-only PostgreSQL source validation; does not validate Qlik execution |

## Set up Qlik and its connection

1. Set up Qlik Cloud or Qlik Sense Desktop using an account and the appropriate product entitlement. Authentication and licensing are user-managed steps.
2. Start the existing PostgreSQL warehouse and complete ingestion and dbt transformations.
3. Create an empty Qlik application named **MSHA Mining Intelligence**.
4. Add a PostgreSQL connection with access to `marts` tables and `etl.run_log`. Name the saved connection **MSHA_PostgreSQL**, matching `LIB CONNECT TO` in the script. Keep credentials in Qlik's connection settings.
5. For Desktop on the same Windows machine as Docker, the database is exposed at `localhost:5432`, database `mining_dw`. Use the credentials configured for this project.
6. For Qlik Cloud, the service cannot use your laptop's `localhost` as the database host. Configure a supported **Qlik Data Gateway — Direct Access** connection to the local warehouse. The host is resolved from the gateway machine/container, so use the database address reachable from that gateway. Configure this connection before attempting a reload.
7. Paste [load.qvs](load.qvs) into the Data load editor and reload. If the connection's actual name differs, replace the single `LIB CONNECT TO` line.

Qlik documents [PostgreSQL connections](https://help.qlik.com/en-US/connectors/Subsystems/ODBC_connector_help/Content/Connectors_ODBC/PostgresSQL/PostgresSQL-connector.htm) and [Direct Access gateway connections](https://help.qlik.com/en-US/cloud-services/Subsystems/Hub/Content/Sense_Helpsites/Connectors_SaaS.htm).

## Associative model

```mermaid
flowchart LR
    Link["MineQuarterLink<br/>Mine, state, commodity, year and quarter"]
    Accidents["AccidentFacts<br/>One row per report"]
    Operators["OperatorQuarterFacts<br/>One row per mine-quarter"]
    National["NationalQuarterFacts<br/>Independent national filters"]
    Status["PipelineStatus<br/>Independent ETL timestamp"]
    Link ---|"%MineQuarterKey"| Accidents
    Link ---|"%MineQuarterKey"| Operators
```

Only `%MineQuarterKey` is shared between the local tables. It encodes mine ID, year and quarter. The link table includes keys from both facts, retaining mine-quarters that have hours but no accidents and reports with no matching employment record. It avoids linking two facts independently through both mine and date dimensions, which could introduce synthetic keys or association loops in Qlik.

The national table is deliberately disconnected and uses `NationalYear`, `NationalQuarter` and `NationalYearQuarter`. This prevents a local equipment or mine selection from changing a national denominator. Local `Year` and national `NationalYear` must be selected separately. This is an intentional difference from the shared date slicer in Power BI.

`PipelineStatus` is also disconnected, so selecting a report period does not hide the latest successful pipeline timestamp. That timestamp is explicitly converted to Africa/Johannesburg time.

### Protect operator measures from accidental exposure filtering

Qlik selections persist across sheets. Selecting an equipment group or an experience band can restrict the linked mine-quarters to those containing matching accident reports. There are no equipment-hour or experience-hour denominators to support that comparison.

The three operator master measures therefore return null when an accident-detail field is explicitly selected, including selected values that have become excluded. Clear equipment, experience, severity, report-date and other accident-detail selections before interpreting operator counts and rates. The guard variable is defined at the end of `load.qvs`.

On the Mine & workforce sheet, add a text object: **“Operator KPIs are unavailable while accident-detail filters are selected. Clear those selections to restore operator metrics.”** The experience chart remains an injury-count comparison; selecting a band intentionally blanks operator measures. Do not remove the guard to produce equipment or experience injury rates.

See Qlik's [synthetic-key guidance](https://help.qlik.com/en-us/sense/May2024/Subsystems/Hub/Content/Sense_Hub/Scripting/synthetic-keys.htm) and [GetSelectedCount documentation](https://help.qlik.com/en-US/sense/May2026/Subsystems/Hub/Content/Sense_Hub/ChartFunctions/FieldFunctions/getselectedcount.htm).

## Create the measures and sheets

After a successful reload, create each master measure from `master-measures.json`. Paste its `expression` into the expression editor and set its numeric format using `format`. The manifest is not automatically imported by Qlik. The operator expressions use the script variable `vAccidentDetailSelections` and therefore require the provided script to have reloaded successfully.

Create the four sheets described in [sheets.json](sheets.json):

| Sheet | Filter fields | Visuals |
| --- | --- | --- |
| Safety overview | `Year`, `State`, `Commodity`, `MineType` | Four KPIs; incident trend; severity breakdown |
| Equipment safety priorities | `Year`, `State`, `Commodity`, `EquipmentGroup` | Four KPIs; equipment fatality chart; frequency/severity table |
| Mine & workforce detail | `Year`, `State`, `Commodity`, `MineName` | Operator KPIs and days lost; experience chart; mine comparison |
| National safety benchmark | `NationalYear`, `NationalQuarter` | National KPIs; rate trend; prior-year change; last successful load |

Use the 24-column grid specified in the sheet manifest: filters at the top, four peer KPI objects beneath, and two primary chart/table panels below. Add sheet-navigation buttons using Qlik's native sheet-navigation action. Retain the visible selection bar so viewers can see the analysis scope.

Sort quarterly charts by their corresponding `YearQuarterSort` field, severity by `SeveritySort`, and experience by `ExperienceBandSort`. Keep Not recorded in equipment charts. Display the fatality count and report count alongside severity ratios.

### Previous-year comparisons

Select exactly one `NationalYear`; optionally select one or more `NationalQuarter` values. The prior-year expressions replace only the selected year and retain the quarter selection. They intentionally return null for all-years selections, multiple years, or a direct selection of `NationalYearQuarter`/its sort key. A missing or zero prior-year denominator also returns null. This avoids an apparent 0% comparison across the entire dataset.

### Dark theme

Install [mining-intelligence-theme.zip](mining-intelligence-theme.zip) using Qlik Cloud's theme administration, or place the two files from `theme/` into the appropriate Qlik Sense Desktop extension directory. Apply **Mining Intelligence Dark** to the app.

The package contains a QEXT definition and `theme.json`, following Qlik's [custom-theme structure](https://qlik.dev/extend/create-custom-themes/). It uses navy `#101923`, panel `#1B2B36`, teal `#52C4C5`, and light text. Native object styling varies by Qlik version; inspect the KPI, filter pane and straight table after installation and adjust object-level styling if necessary. No screenshot or rendered-theme verification has been performed yet.

## Reconcile with Power BI

Reload both tools from the same warehouse state, clear all selections, then select local `Year` **2015 through 2025**. For national checks select `NationalYear` **2015 through 2025** separately.

| Check | Expected from the warehouse review on 1 December 2026 |
| --- | ---: |
| Report count, 2015–2025 | 70,715 |
| Injuries, 2015–2025 | 59,904 |
| Fatalities, 2015–2025 | 336 |
| Days lost, 2015–2025 | 2,008,745 |
| Equipment recorded, 2015–2025 | 44.2% |
| National all-injury rate, 2025 only | 1.73 per 200,000 hours |

These are dated reference results, not hardcoded values in the Qlik expressions. Recalculate after a new source refresh. Use [the existing analysis SQL](../docs/insights.sql) as the evidence source.

Before calling the Qlik version complete:

- Confirm the local facts each associate only through `%MineQuarterKey`; no unintended `$Syn` tables or association loops should appear. The national and timestamp tables are intentionally disconnected.
- Select a mine and confirm local report and operator metrics change; national results must remain unchanged.
- Select an equipment group and confirm the operator measures become null. Clear the selection and confirm they return.
- Select `NationalYear = 2025`, compare the rate with 2024, and test matching quarter selections. All-years prior-year cards must be blank.
- Inspect all four sheets and export genuine Qlik screenshots. Export the native app as `MSHA_MINING_INTELLIGENCE.qvf` once it exists; do not rename the Power BI project to `.qvf`.
- Record the successful reload and validation date. Qlik reload is separate from the existing Airflow/dbt workflow.

No Qlik app, external connection, account, publishing job or Git operation is created by this starter kit.
