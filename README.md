# Capstone-Project

# European Union Deforestation Regulation (EUDR) Compliance and Analysis (Cocoa and Palm Oil)

A data analytics capstone on the EU Deforestation Regulation (EUDR). It combines Trase trade and deforestation data with a company compliance layer and answers one question:

> Which cocoa and palm oil flows into the EU carry deforestation risk, and how ready are companies to prove compliance?

---

## Background

The EUDR (Regulation (EU) 2023/1115) bans placing cocoa, palm oil and other commodities on the EU market unless they are deforestation-free (no deforestation after **31 December 2020**) and legal. Companies must collect the geolocation of every production plot, assess the risk, and file a **due diligence statement (DDS)** before the goods reach customs. The rules apply from **30 December 2026** for large and medium companies and from **30 June 2027** for micro and small ones.

## Scope

- **Commodities and countries:** cocoa from Côte d'Ivoire, palm oil from Indonesia
- **Market data:** Trase, annual, 2020–2024
- **Company data:** synthetic compliance data, monthly, January 2021 to October 2026 (15 tables). It is generated for this project and does not describe real companies.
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
        │  pandas: clean and harmonise (notebooks)
        ▼
PostgreSQL  eudr_capstone
   raw_real (4 tables), raw_synth (15 tables)          ← loaded as they are
        │  dbt Core
        ▼
   staging (3 views)  →  prep (4 views)  →  marts (3 tables)    [schema: analytics]
        │
        ▼
   Tableau dashboards (4)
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
├── README.md
├── images/                       # dashboard screenshots
├── Capstone_dashboard.twbx       # Tableau workbook (includes extracts)
├── main_joint.ipynb              # harmonise the real data
├── chk_synthetic.ipynb           # validate the synthetic data
├── load_postgres.ipynb           # load raw tables into PostgreSQL
├── eudr_dbt/                     # dbt project (models, tests, config)
│   ├── models/staging|prep|marts
│   └── tests/
└── data/                         # not in the repository (see below)
```

## How to run it

The `data/` folder is not in the repository because of file size. The market data comes from [Trase](https://trase.earth), and the synthetic company tables were generated for this project.

1. Create a PostgreSQL database called `eudr_capstone`.
2. Put the clean CSVs in `data/clean/` and the synthetic CSVs in `data/synthetic/`.
3. Run `load_postgres.ipynb` to create the `raw_real` and `raw_synth` schemas.
4. Add a dbt profile to `~/.dbt/profiles.yml` (host `localhost`, port `5432`, database `eudr_capstone`, schema `analytics`). Never commit this file.
5. From `eudr_dbt/`:
   ```
   dbt debug
   dbt build
   dbt docs generate && dbt docs serve
   ```
6. Open `Capstone_dashboard.twbx` in Tableau. It contains extracts of the three marts, so it opens with data and no database connection.

## Dashboards (Tableau)

Four dashboards, each built from one mart. Each commodity is shown one at a time with its own axis, because palm oil volume is about 25 times cocoa.

### 1. Company readiness (synthetic company data)

The four KPIs over time, by commodity and country (`mart_kpi_monthly`).

![Company readiness](images/dashboard1_company_readiness.png)

### 2. EU exposure (Trase)

EU share of volume, volume per commodity and unknown-origin share, 2020–2024 (`mart_country_commodity_year`).

![EU exposure](images/dashboard2_eu_exposure.png)

### 3. Producing regions (Trase)

Top regions by volume and deforestation by region (`mart_flows_region_year`).

![Producing regions](images/dashboard3_producing_regions.png)

### 4. Market exposure and company readiness (the bridge)

Deforestation, EU share and the four readiness KPIs side by side, one commodity at a time, 2021–2024 (`mart_country_commodity_year`, `mart_kpi_monthly`, `mart_flows_region_year`). The layers are linked only at country, commodity and year, so the comparison shows context, not cause.

![Market exposure and company readiness](images/dashboard4_bridge.png)

### Tableau story

The workbook also contains a five-point story, *EUDR readiness from market exposure to company proof*, that walks through the dashboards in order:

1. **EU exposure:** cocoa's EU share is 55–66%, palm oil's below 10%.
2. **Producing regions:** production and deforestation sit in a few regions, and about 61% of cocoa volume has no known region.
3. **Company readiness:** traceability and on-time filing improve over time (synthetic data).
4. **Bridge, cocoa:** readiness improves, but the high-risk share stays at about 54%.
5. **Bridge, palm oil:** the high-risk share falls from 56% to 36%.

Open the *Story* tab in `Capstone_dashboard.twbx` and use Present mode to click through it.

## Key findings

- **Scale differs:** palm oil volume is roughly 25 times cocoa over 2020–2024, so the two never share an axis.
- **EU exposure differs:** cocoa's EU share rises from 55.5% to 66.2% (2021 to 2024), while palm oil's stays below about 10% (4.0% in 2024). Palm oil totals include large domestic Indonesian flows.
- **Cocoa origin gap:** about 61% of cocoa volume (5.54 of 9.07 million tonnes, 2020–2024) is assigned to the non-geographic categories *Indirect sourcing* (about 4.0 million t) and *Unknown* (about 1.5 million t), so no producing region is known for it and it has no deforestation record. Cocoa's unknown-origin share falls from 60.7% in 2021 to 51.8% in 2024. All palm oil volume matches a region.
- **Market data stops at the mill:** Trase shows known origin only to department or mill, not plot. Plot-level proof, which EUDR requires, can only come from company data, which is why the synthetic layer exists.
- **Readiness improves, but not equally (synthetic data, 2021 to 2024):**

  |                          | Cocoa             | Palm oil       |
  | ------------------------ | ----------------- | -------------- |
  | Plot traceability        | 21% to 34%        | 25% to 52%     |
  | DDS filed before customs | 12% to 43%        | 21% to 62%     |
  | High-risk volume share   | 54% to 53% (flat) | 56% to 36%     |
  | Value at risk            | €28M to €117M   | €24M to €19M |

  Better paperwork does not automatically lower risk: for cocoa the high-risk share stays at about 54%, and value at risk rises with volume. The improvement trend is built into the synthetic data, so these results show how the dashboard behaves, not how real companies perform.

## Limitations

- **Synthetic company data:** KPI values are illustrative. The data has an improvement trend built in, which is an assumption, and no batch falls in the Low risk band.
- **Trase deforestation is all-cause:** it is not limited to the cultivation of one commodity.
- **First destination:** Trase records the first destination of a flow (for example a Dutch trading hub), not the final consumer.
- **EU files cover all commodities:** they have no commodity column, so they are used for context only.
- **Finer detail in 2024:** the jump in cocoa rows in 2024 reflects finer cooperative-level detail, so year-on-year row counts are not comparable.
- **Narrow bridge:** market and company data link only at country, commodity and year for two country–commodity pairs, 2021–2024.

## Data sources

- Trase (supply chain flows and territorial deforestation): [https://trase.earth](https://trase.earth)
- Synthetic company data: generated for this project

## Tools

Python (pandas, SQLAlchemy), PostgreSQL, dbt Core, Tableau, VS Code, Git.
