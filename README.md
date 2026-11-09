# Capstone-Project



# EUDR Compliance Readiness: Cocoa and Palm Oil

A data analytics capstone on the EU Deforestation Regulation (EUDR). It combines real trade and deforestation data with a synthetic company compliance layer, and answers one question:

> Which cocoa and palm oil flows into the EU carry deforestation risk, and how ready are companies to prove compliance?

---

## Background

The EUDR (Regulation (EU) 2023/1115) bans placing cocoa, palm oil and other commodities on the EU market unless they are deforestation-free (no deforestation after **31 December 2020**) and legal. Companies must collect the geolocation of every production plot, assess the risk, and file a **due diligence statement (DDS)** before the goods reach customs. The rules apply from **30 December 2026** for large and medium companies and from **30 June 2027** for micro and small ones.

## Scope

- **Commodities and countries:** cocoa from Côte d'Ivoire, palm oil from Indonesia
- **Real data:** Trase, annual, 2020–2024
- **Synthetic data:** company compliance data, monthly, January 2021 to October 2026 (15 tables)
- The two layers are linked only at country × commodity × year, so the overlap is 2021–2024.

## The four KPIs

| KPI                      | Formula                                     | Better when |
| ------------------------ | ------------------------------------------- | ----------- |
| Plot traceability        | traceable volume ÷ total volume (kg)       | higher      |
| High-risk volume share   | volume of High-risk batches ÷ total volume | lower       |
| DDS filed before customs | batches filed before customs ÷ all batches | higher      |
| Value at risk            | sum of the euro value of High-risk batches  | lower       |

Rates are always **sum ÷ sum**, never an average of percentages. A batch's risk score combines country (20%), deforestation alerts (30%), supplier (10%), data gaps (30%) and commodity (10%), with a calibration step. Bands: Low below 30, Medium 30 to 60, High above 60.

## Architecture

```
Trase CSVs + synthetic CSVs
        │  pandas: clean and harmonise
        ▼
PostgreSQL  eudr_capstone
   raw_real (4 tables), raw_synth (15 tables)       
        │  dbt Core
        ▼
   staging (3 views)  →  prep (4 views)  →  marts (3 tables)    [schema: analytics]
        │
        ▼
   Tableau dashboard
```

### dbt layers

| Layer   | Models                                                                                                                                           | What it does                                        |
| ------- | ------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------- |
| Staging | `stg_real__trase_flows`, `stg_real__territorial_deforestation`, `stg_synth__kpi_by_country_commodity`                                      | Rename columns, cast types. No joins.               |
| Prep    | `prep_real__flows_country_year`, `prep_real__deforestation_country_year`, `prep_synth__kpi_country_year`, `prep_real__flows_region_year` | Aggregate to a common grain and align join keys.    |
| Marts   | `mart_country_commodity_year`, `mart_kpi_monthly`, `mart_flows_region_year`                                                                | Final tables for Tableau, with the KPIs calculated. |

### Marts

- **`mart_country_commodity_year`** (10 rows): the bridge between market data and company KPIs
- **`mart_kpi_monthly`** (490 rows): KPIs by month, country and commodity, with numerators and denominators kept
- **`mart_flows_region_year`** (290 cocoa and 143 palm oil rows): volume and deforestation by producing region

### Tests

15 tests: `not_null` and `accepted_values` checks, plus three singular tests in `eudr_dbt/tests/` (one row per key; mart volume equals staging volume for both volume marts). `dbt build` runs 10 models and 15 tests: **PASS=25**.

## Repository structure

```
Capstone-Project/
├── main_joint.ipynb        # harmonise the real data
├── chk_synthetic.ipynb     # validate the synthetic data
├── load_postgres.ipynb     # load raw tables into PostgreSQL
├── eudr_dbt/               # dbt project (models, tests, config)
│   ├── models/staging|prep|marts
│   └── tests/
└── data/                   # not in the repository (see below)
```

## How to run it

The `data/` folder is not in the repository because of file size. The real data comes from [Trase](https://trase.earth), and the synthetic company tables were generated for this project.

1. Create a PostgreSQL database called `eudr_capstone`.
2. Put the clean CSVs in `data/clean/` and the synthetic CSVs in `data/synthetic/`.
3. Run `load_postgres.ipynb` to create the `raw_real` and `raw_synth` schemas.
4. Add a dbt profile to `~/.dbt/profiles.yml` (host `localhost`, port `5432`, database `eudr_capstone`, schema `analytics`).
5. From `eudr_dbt/`:
   ```
   dbt debug
   dbt build
   dbt docs generate && dbt docs serve
   ```

## Dashboard (Tableau)

Planned pages, each built from one mart:

1. **EU exposure** (real data): EU share, unknown-origin share and volume by commodity and year (`mart_country_commodity_year`)
2. **Where it comes from** (real data): volume and deforestation by producing region (`mart_flows_region_year`)
3. **Company readiness** (synthetic): the four KPIs over time (`mart_kpi_monthly`)
4. **The bridge**: market data and company KPIs side by side (`mart_country_commodity_year`)


## Key findings (preliminary)

- **Scale differs:** palm oil volume is roughly 25 times cocoa over 2020–2024, as it includes domestic consumption as well along with EU.
- **EU exposure differs:** in the Tableau view of `eu_share`, cocoa stays at roughly 55–66% while palm oil stays below about 10%. Palm oil totals include large domestic Indonesian flows.
- **Region matching gap:** about 61% of cocoa volume (5.54 of 9.07 million tonnes) sits in regions that do not match a deforestation record. All palm oil volume matches.
- **Market data stops at the mill:** Trase shows known origin only to department or mill, not plot. Plot-level proof, which EUDR requires, can only come from company data, which is why the synthetic layer exists.

*[Update with final numbers once the dashboard is complete.]*

## Limitations

- **Synthetic company data:** KPI values show how the dashboard behaves, not how real companies perform. The data has an improvement trend built in, which is an assumption, and no batch falls in the Low risk band.
- **Trase deforestation is all-cause:** it is not limited to the cultivation of one commodity.
- **First destination:** Trase records the first destination of a flow (for example a Dutch trading hub), not the final consumer.
- **EU files cover all commodities:** they have no commodity column, so they are used for context only.
- **Finer detail in 2024:** the jump in cocoa rows in 2024 reflects finer cooperative-level detail, so year-on-year row counts are not comparable.
- **Narrow bridge:** real and synthetic data link only at country, commodity and year for two country–commodity pairs, 2021–2024.

## Data sources

- Trase (supply chain flows and territorial deforestation): [https://trase.earth](https://trase.earth)
- Synthetic company data

## Tools

Python (pandas, SQLAlchemy), PostgreSQL, dbt Core, Tableau, VS Code, Git.
