# Sales & Profitability Analysis

An end-to-end analytics project evaluating commercial performance across 2023–2026, focusing on granular loss drivers, regional disparities, and the financial impact of aggressive discounting strategies.

![Key findings](images/key_findings.png)

## Executive Summary & Key KPIs

| Metric                    | Value   | Context                                                                          |
| ------------------------- | ------- | -------------------------------------------------------------------------------- |
| **Total Sales**           | $2.33M  | Consistent upward trajectory from 2023 to 2026, with a 4.2% dip in 2024          |
| **Total Profit**          | $292K   | Net profitability impacted by high discount outliers                             |
| **Overall Profit Margin** | ~12.6%  | Stabilized around 13% after 2024                                                 |
| **Order Lines**           | 10,192  | 5,111 orders; cleaned and validated records (2 exact duplicates removed)         |

> **Note on dates:** the dataset's dates were shifted to 2023–2026, so the timeline is simulated and should not be read as real calendar results.

## Tools & Tech Stack

- **Python (Pandas)** — Data quality assessment, exact-duplicate detection, postal code standardization, strict datetime validation, and an automated rule check that stops the notebook if any rule fails. A second notebook uses `statsmodels` (weighted and unweighted regressions with robust standard errors) to test whether discounting explains Central's margin gap.
- **PostgreSQL** — Schema design, a star-schema view layer (one fact view and four dimension views) serving Power BI, validation queries that reconcile every layer, and analytical queries with CTEs and window functions (LAG).
- **Power BI Desktop** — Interactive dashboards connected directly to PostgreSQL through the native connector, with filtering by period, region, category and discount tier.

## Methodology & Data Quality

During the data preparation phase in Python, several data integrity issues were addressed to ensure a reproducible workflow:

- **Duplicates & Schema:** 10,194 raw rows → 2 exact duplicates removed (ignoring the unique row ID, and listed before removal) → 10,192 clean rows. Columns mapped to strict snake_case matching the PostgreSQL schema.
- **Postal & Geographic Consistency:** Handled international records and padded numeric US postal codes to preserve leading zeros.
- **Strict Datetime Validation:** Enforced assertions on date conversions to prevent silent parsing failures.
- **Validation:** Nine data quality rules run before export, and `sql/04_model_checks.sql` reconciles the PostgreSQL star schema against the source table (row counts, totals, orphan keys, duplicate keys).
- **Reproducibility:** Key analytical outputs are stored in [sql/results/](sql/results) for quick auditing.

## Dashboard

![Sales & Profitability Dashboard](images/overview.png)

(For a complete view of all report pages and cross-filtering capabilities, please check the exported PDF report in [Dashboard Report](docs/dashboard_report.pdf)).

The dashboard covers:

- Year-over-Year temporal trajectory and monthly performance
- Granular category and sub-category drill-downs
- Regional performance disparities
- Discount tiers and profitability impact

## Key Findings & Business Insights

One line each; the numbers, tables and caveats are in the [full report](docs/Report.md).

- **Discounts above 20% lose money.** No-discount lines earn a 29.6% margin; lines above 20% lose ~$136K across 1,414 order lines (−37.3%). 20% is the last discount level with a positive margin.
- **Clearance-level discounts (60%+) are most of the loss.** 874 lines (2.8% of sales) account for 57% of it, and 71% of those lines are Binders.
- **Central's gap is a discount story, not a mix story.** Margin 7.9% vs. 15.0% in West; effective discount 24.6% vs. 15.5%; 18.9% of Central's lines are at 60%+ (West: 3.1%). Without those lines the gap falls from 7.1 to 0.9 points.
- **It is concentrated in two states.** Texas and Illinois hold 438 of Central's 442 clearance lines and run a −15.3% margin; the rest of Central earns 30.9%. (Descriptive; not tested with a model.)
- **Regression check.** Controlling for sub-category does not shrink Central's gap; adding discount absorbs about 45% of the dollar-weighted gap (it disappears with discount bands, borderline) and about 81% of the unweighted gap. Both weightings are reported.
- **Loss-making sub-categories.** Tables (−8.5%), Bookcases (−3.1%) and Supplies (−2.5%).
- **Trajectory (simulated dates).** Sales fell 4.2% in 2024 while profit rose 20%, then grew +29.8% in 2025 and +21.4% in 2026 at a ~13% margin.
- **Scenario.** A 20% cap points to $428K–$512K of profit against $292K today, under stated assumptions; the lower end is the safer reading.

*(Query outputs: [sql/results/](sql/results))*

## Strategic Recommendations

1. **Review clearance-level discounts (60%+) first, then cap or review discounts above 20%, testing before rolling out:** they systematically erode operating income; a limited-scope test would measure how much volume a cap costs.
2. **Portfolio Rationalization:** Audit product lines inside the Tables and Bookcases sub-categories to reprice, bundle, or discontinue chronic loss-makers.
3. **Regional Strategy Focus:** Review discounting in Central, starting with its clearance-level discounts and its Office Supplies and Furniture, using West as an internal benchmark for discount levels.

## Report

The full analysis, findings, and recommendations are available in the [Final Report](docs/Report.md).

## How to Reproduce

Run from the repository root (the `\copy` command in step 3 is specific to `psql`):

1. Download the dataset to `data/raw/samplesuperstore.csv` (see [Dataset](#dataset)), run `pip install -r requirements.txt`, then run `notebooks/01_data_quality.ipynb` (it reads the raw file and generates `data/processed/samplesuperstore_clean.csv`).
2. `psql -d <your_database> -f sql/01_create_main.sql`
3. `psql -d <your_database> -f sql/01b_load_main.sql` (should report 10,192 order lines)
4. `psql -d <your_database> -f sql/03_views_star.sql`
5. `psql -d <your_database> -f sql/04_model_checks.sql` (every check should return the result described in its comment)
6. (Optional) Build the dashboard in Power BI Desktop by connecting to the views created in step 4 through the PostgreSQL connector. The `.pbix` file is not versioned; the exported report is in [docs/dashboard_report.pdf](docs/dashboard_report.pdf).

`sql/02_analysis.sql` and the queries `sql/05_regional_mix.sql` to `sql/09_clearance_concentration.sql` can be run at any point after step 4. `notebooks/02_discount_regression.ipynb` reads the same processed CSV and uses the packages in `requirements.txt` (`statsmodels`, `matplotlib`, `numpy`).

## Dataset

The project uses the [Superstore Sales Dataset on Kaggle](https://www.kaggle.com/datasets/himanshuuike/superstore-sales-dataset/data). The dataset is published under the **CC0: Public Domain license.**

The data is not versioned in this repository. To reproduce the analysis, download the CSV from Kaggle and save it as `data/raw/samplesuperstore.csv` (create the `data/raw/` folder if it does not exist).

## Project Structure

```
sales-profitability-analysis/
├── data/
│   ├── raw/
│   └── processed/
├── notebooks/
│   ├── 01_data_quality.ipynb
│   └── 02_discount_regression.ipynb
├── sql/
│   ├── results/
│   ├── 01_create_main.sql
│   ├── 01b_load_main.sql
│   ├── 02_analysis.sql
│   ├── 03_views_star.sql
│   ├── 04_model_checks.sql
│   ├── 05_regional_mix.sql
│   ├── 05b_central_gap.sql
│   ├── 06_discount_scenario.sql
│   ├── 07_clearance_by_region.sql
│   ├── 08_clearance_impact.sql
│   ├── 09_clearance_concentration.sql
│   └── export_results.sql
├── docs/
│   ├── Report.md
│   └── dashboard_report.pdf
├── images/
│   ├── key_findings.png
│   └── overview.png
├── .gitignore
├── LICENSE
├── README.md
└── requirements.txt
```