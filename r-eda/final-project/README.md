# Final Project: Where Work Pays — U.S. Wages, Inflation, and Geography (R)

In this final project, you will use official **U.S. Bureau of Labor Statistics (BLS)** datasets and R (`tidyverse` / `ggplot2`) to investigate how wages, inflation, job turnover, and geographic location interact across the American labor market. Together, these datasets provide monthly macroeconomic time series (`2015–2025`), county-level industry distributions (~3,140 U.S. counties plus territories), and occupational wage percentiles across ~390 Metropolitan Statistical Areas (MSAs).

> **Important:** The datasets are **not** included in this repository—you must download them yourself by running the starter script `fetch_bls_data.R`. By default, `fetch_bls_data.R` fetches a starter set of series and industries into `data/`, and includes commented-out options that you should **uncomment or extend** to pull additional sectors, geographies, or time series tailored to your report.

---

## Setup & Fetching the Data

### Install Required R Packages
```r
install.packages(c(
  "httr2", "jsonlite", "dplyr", "readr", "readxl", "purrr", "stringr",
  "lubridate", "ggplot2", "tidyr", "scales", "ggridges"
))
```

### Run the Data-Fetching Script
From inside the project directory:
```bash
Rscript fetch_bls_data.R
```

*(Optional)* If you modify `fetch_bls_data.R` to pull 20 years in a single API call instead of 10-year chunks and raise the daily rate limit from 25 to 500 queries, register for a free key at [https://data.bls.gov/registrationEngine/](https://data.bls.gov/registrationEngine/) and set `BLS_API_KEY` before running:
```bash
export BLS_API_KEY="your_key_here"
Rscript fetch_bls_data.R
```

### Generated Starter Datasets (`data/`)

| File | BLS Source | Granularity | Key Columns |
| :--- | :--- | :--- | :--- |
| `data/bls_timeseries.csv` | CPI, CES, LAUS, JOLTS | Monthly (2015–2025) | `series_id`, `metric`, `year`, `month`, `date`, `value`, `footnotes` |
| `data/bls_qcew_county.csv` | QCEW | County × 2-digit NAICS Sector | `area_fips`, `industry_label`, `annual_avg_estabs`, `annual_avg_emplvl`, `total_annual_wages`, `annual_avg_wkly_wage`, `avg_annual_pay` |
| `data/bls_oews_msa.csv` | OEWS | Metro Area (MSA) × Occupation (SOC) | `area`, `area_title`, `occ_code`, `occ_title`, `o_group`, `tot_emp`, `loc_quotient`, `a_mean`, `a_pct10`–`a_pct90` |
| `data/bls_oews_national.csv` | OEWS | National × Occupation (SOC) | `occ_code`, `occ_title`, `o_group`, `tot_emp`, `h_median`, `a_median`, `a_pct10`, `a_pct90` |

---

### BLS Acronyms & Glossary

- **BLS** — *Bureau of Labor Statistics*, the principal U.S. federal agency measuring labor market activity, working conditions, and price changes.
- **CPI / CPI-U** — *Consumer Price Index (All Urban Consumers)*, measuring monthly inflation across consumer goods and services (overall, core, food, shelter, energy).
- **CES** — *Current Employment Statistics*, an employer payroll survey tracking total nonfarm jobs and average hourly earnings.
- **LAUS / CPS** — *Local Area Unemployment Statistics / Current Population Survey*, household-based data producing the official unemployment rate (U-3).
- **JOLTS** — *Job Openings and Labor Turnover Survey*, tracking monthly job openings, hires, voluntary quits, and layoffs/discharges.
- **QCEW** — *Quarterly Census of Employment and Wages*, near-complete county-level employment and weekly wage counts derived from Unemployment Insurance filings.
- **OEWS** — *Occupational Employment and Wage Statistics*, annual estimates of employment and wage percentiles (10th–90th) by occupation and region.
- **NAICS** — *North American Industry Classification System*, numeric codes grouping businesses by industry (e.g., `51` Information, `62` Healthcare).
- **SOC** — *Standard Occupational Classification*, hierarchical codes grouping workers by occupation.
- **MSA** — *Metropolitan Statistical Area*, a U.S. metro region (city + surrounding suburbs).
- **FIPS** — *Federal Information Processing Standards* code, a 5-digit state + county ID (e.g., `"01001"`).
- **Location Quotient (`loc_quotient`)** — Ratio measuring whether an occupation is more (`> 1.0`) or less (`< 1.0`) concentrated in a metro area than the U.S. average.

### Real-World Chart & Dashboard Examples Online

Explore how these exact datasets are visualized publicly for inspiration (notice that official portals mostly use line, bar, and map views—your violin, ridgeline, and dumbbell charts will go deeper):

- **Official BLS Visuals:** [BLS News Release Charts](https://www.bls.gov/charts/) · [The Economics Daily (TED)](https://www.bls.gov/opub/ted/) · [QCEW County Map](https://data.bls.gov/maps/cew/us) · [OEWS Maps](https://www.bls.gov/oes/current/oessrcst.htm) & [Charts](https://www.bls.gov/oes/current/oessrci.htm)
- **Data Journalism:** [FlowingData: *Salary and Occupation*](https://flowingdata.com/2024/03/27/salary-and-occupation/) (interactive beeswarm & percentile spreads from OEWS) · [USAFacts](https://usafacts.org) (nominal vs. real wage comparisons)
- **Interactive Series Explorers (FRED):** [Hourly Earnings (`CES0500000003`)](https://fred.stlouisfed.org/series/CES0500000003) · [CPI (`CPIAUCSL`)](https://fred.stlouisfed.org/series/CPIAUCSL) · [JOLTS Openings (`JTSJOL`)](https://fred.stlouisfed.org/series/JTSJOL) · [Unemployment (`UNRATE`)](https://fred.stlouisfed.org/series/UNRATE)

---

## Project Tasks & Execution Hints

### Task 1: Acquire Data & Define Your Analytical Focus

1. **Download the starter datasets and expand your scope:**
    - Run `Rscript fetch_bls_data.R` to generate the starter CSVs in `data/`.
    - Open `fetch_bls_data.R` and **uncomment or add extra datasets** that fit your topic—for example, additional NAICS industries in `qcew_industries`, extra BLS series IDs in `series_map`, or the commented-out blocks for OEWS statewide (`st`), nonmetropolitan (`bos`), or prior-year/quarterly QCEW data.
2. **Choose one primary lens and write 3–5 research questions** that connect across multiple datasets:
    - **Industry Spotlight:** Compare sectors such as *Information/Tech*, *Healthcare*, *Manufacturing*, *Finance*, or *Retail/Hospitality* across `bls_qcew_county.csv` and `bls_oews_national.csv`.
        - *Hints:* Exclude total/non-county aggregates in QCEW, compare workplace scale (`employment / establishments`) against weekly wages, and group detailed OEWS jobs by their 2-digit SOC prefixes (e.g., `"15-"` Tech/Math, `"29-"` Healthcare, `"51-"` Production, `"41-"`/`"35-"` Retail/Food).
    - **Geographic Divide:** Compare 3–5 states or metro areas (e.g., coastal tech hubs vs. Midwest/Sun Belt, or metro vs. nonmetropolitan areas) using `bls_qcew_county.csv` and `bls_oews_msa.csv`.
        - *Hints:* Slice states in QCEW via the 2-digit State FIPS prefix of `area_fips`, inspect internal county distributions, and compare occupational concentration (`loc_quotient`) vs. pay or major job-mix shares across MSAs.
    - **Career Earnings & Inequality:** Contrast entry-level vs. high-upside occupations using `bls_oews_national.csv` (and optionally `bls_oews_msa.csv`).
        - *Hints:* Isolate `detailed` occupations and engineer spread metrics—such as the 90/10 ratio, dollar gap (`90th - 10th`), and mean-vs-median skewness—to separate flat-pay careers from top-skewed ones.
    - **Inflation vs. Paychecks:** Track real (CPI-adjusted) wage growth and labor-market tightness before, during, and after 2020 using `bls_timeseries.csv`.
        - *Hints:* Reshape long-to-wide on `date` and `metric` (`pivot_wider()`), rescale each series's values across your selected time window (e.g., setting the first month in the window = `100`), deflate nominal earnings by `CPI_All_Items`, and compare Year-over-Year % changes across regimes (`2015–2019`, `2020`, `2021–2023`, `2024–2025`).

---

### Task 2: Audit, Clean & Prepare the Datasets

`fetch_bls_data.R` already parses API dates, drops `"M13"` annual-average duplicates from monthly series, coerces OEWS `*` / `#` / `**` suppression markers to `NA`, and drops QCEW `"N"` suppressed rows. **Real-world gaps and quirks still remain in the downloaded CSVs—you must audit, clean, and document your preparation steps** in your report:

1. **Missing Values in `bls_timeseries.csv` (`2025-10-01`):**
    - *Hint:* Inspect missing values (`colSums(is.na(...))`) and read the `footnotes` column. Several CPI metrics and the unemployment rate are `NA` in October 2025 due to the 2025 lapse in appropriations. Decide and justify how to handle them (e.g., check how `lag(value, 12)` behaves around `2025-10-01`, mask/drop missing dates in real-wage or YoY calculations, and annotate the gap on charts).
2. **Suppressed & Top-Coded Wages in `bls_oews_*.csv`:**
    - *Hint:* Check `NA` counts across wage and employment columns. Jobs without standard 2,080-hour schedules (e.g., teachers, pilots) have `NA` in hourly columns (`h_mean`, `h_median`), ultra-high-paid roles (e.g., surgeons, CEOs) hit BLS's top-coding ceiling (`NA` in `a_pct90` or `a_mean`), and several thousand MSA rows lack `tot_emp` / `loc_quotient`. Use annual columns when comparing across all occupations, and explicitly handle or annotate `NA`s before dumbbells, scatter plots, or regression models.
3. **Leading Zeros, Non-County Rows & Territories in `bls_qcew_county.csv`:**
    - *Hint:* Always force character type when reading `area_fips` (and OEWS `area`) with `read_csv(..., col_types = cols(area_fips = col_character()))` so `"01001"` doesn't become `1001`. Drop statewide/unassigned rows ending in `"000"` or `"999"` (an end-anchored `stringr` regex works cleanly), and filter `str_sub(area_fips, 1, 2) <= "56"` if mapping only the 50 states + DC (excluding Puerto Rico `"72"` and Virgin Islands `"78"`). Guard against zero/non-positive values before computing ratios or log scales. Also check county counts per industry—notice that private-sector Healthcare has noticeably fewer reported counties than Retail due to county-level disclosure suppression, which is worth documenting.
4. **SOC Hierarchy Double-Counting (`bls_oews_*.csv`):**
    - *Hint:* `o_group` mixes `"total"`, `"major"`, `"minor"`, `"broad"`, and `"detailed"` rows in the same table. Always filter to **one** `o_group` level per chart or summary so aggregate rows are never ranked alongside individual jobs or double-counted.
5. **Small-Area Outlier Noise (`bls_oews_msa.csv` & `bls_qcew_county.csv`):**
    - *Hint:* Because `loc_quotient` is a share ratio (local job share ÷ U.S. job share), a tiny MSA with only ~150–200 workers in a rare occupation can spike above `150–300` and squash the x-axis of a scatter plot; similarly, a small rural county with just a few establishments (e.g., one large factory or data center) can produce extreme `workers_per_estab` or weekly wage outliers that stretch violin/ridgeline plots. Test a minimum employment cutoff (e.g., `tot_emp >= 500` or `>= 1,000`) for MSA scatter plots and inspect/annotate upper-tail outliers in county distributions.
6. **Mixed Time-Series Units (`bls_timeseries.csv`):**
    - *Hint:* `value` mixes dollars, percentages, thousands of workers/openings, and CPI index points. Never plot raw values on one shared y-axis—instead, **rescale each series's values for the time segment you are displaying** (for example, normalize to `Index = 100` at the start of the selected window via `100 * value / first_value_in_window` so all lines start at `100` and show % change over that segment, or apply min-max / z-score scaling), compute YoY % changes, or use faceted small multiples (`facet_wrap(~ metric, scales = "free_y")`).
7. **String Cleaning, Dates & Feature Engineering:**
    - *Hint:* Parse `date` with `lubridate` and use ordered month labels (`month(date, label = TRUE)`) so heatmaps stay in calendar order (`Jan` → `Dec`) rather than alphabetical order (`Apr` → `Sep`); note that annual QCEW downloads have `qtr == "A"`. Clean display labels (`industry_label` underscores, long hyphenated MSA names like `"San Jose-Sunnyvale-Santa Clara, CA"`, or `", All Other"` suffixes via `stringr`), and engineer derived features from the table below:

| Engineered Feature | Dataset(s) | Formula | What It Measures |
| :--- | :--- | :--- | :--- |
| **`Real_Wage`** | `bls_timeseries.csv` *(pivoted wide)* | `Avg_Hourly_Earnings_Private × (CPI_base / CPI_month)` | Inflation-adjusted purchasing power of hourly pay in constant dollars of your chosen reference month (`CPI_base`). |
| **`quits_to_layoffs`** | `bls_timeseries.csv` *(pivoted wide)* | `JOLTS_Quits_k / JOLTS_Layoffs_Discharges_k` | Worker bargaining power / labor tightness—values well above `1` mean workers are voluntarily quitting faster than they are being laid off. |
| **`workers_per_estab`** | `bls_qcew_county.csv` | `annual_avg_emplvl / annual_avg_estabs` | Average workplace size (employees per business location) in a county and industry. |
| **`spread_ratio`** | `bls_oews_national.csv` *(or MSA)* | `a_pct90 / a_pct10` | Career earnings upside—how many times more the top 10% earn than the bottom 10% in the same occupation. |
| **`pay_skew`** | `bls_oews_national.csv` *(or MSA)* | `(a_mean - a_median) / a_median` | Top-heaviness of pay—how far high-end earners pull the average (`a_mean`) above the typical worker (`a_median`). |
| **`Metro Pay Premium (%)`** | `bls_oews_msa.csv` + `bls_oews_national.csv` *(joined on `occ_code`)* | `100 × (a_median_msa - a_median_nat) / a_median_nat` | Percentage premium (or discount) a metro area pays for the same occupation compared to the U.S. national median. |

---

### Task 3: Required Investigation — "Typical County" vs. "Typical Worker" (Weighted vs. Unweighted)

In `bls_qcew_county.csv`, do **not** confuse `annual_avg_wkly_wage` (one worker's average weekly paycheck in that county) with `total_annual_wages` (the **entire county's combined annual payroll**, roughly `52 × annual_avg_emplvl × annual_avg_wkly_wage`).

Consider two counties in the same industry:

- **County A:** 10 workers earning `$500/week` → `total_annual_wages` = `$260,000`
- **County B:** 990 workers earning `$1,500/week` → `total_annual_wages` = `$77,220,000`
- **Unweighted county median/mean:** Gives both counties equal weight (`1` vote per county) → `($500 + $1,500) / 2 = $1,000/week` (*typical county*).
- **Employment-weighted average:** Adds total payrolls and divides by `52 × total employment` → `($260,000 + $77,220,000) / (52 × 1,000) = $1,490/week` (*typical worker*). Because `total_annual_wages` already scales by headcount, large metro counties naturally carry proportional weight.

**What you need to do:**

1. After removing `Total_All_Industries` and non-county `000`/`999` rows, compute **both** the unweighted county median weekly wage and the employment-weighted average weekly wage for each `industry_label`. Explain which industries exhibit the largest gap and what that reveals about geographic concentration.
    - *Visualization Hint (`ggplot2`):* Show the county distribution alongside the weighted metric—for example, a violin/boxplot layered with a `geom_point()` summary marker, a dumbbell chart (`geom_segment()`), a grouped bar chart (`position = "dodge"`), or a 50-state scatter of `unweighted_median` vs. `weighted_avg` against a `y = x` (`geom_abline()`) reference line.
2. **Verify against official BLS totals outside your calculations:** Compare your county-summed weighted averages against published national or state figures from any of these official sources:
    - **Raw QCEW CSV summary rows:** The same BLS endpoints used by `fetch_bls_data.R` (e.g., `https://data.bls.gov/cew/data/api/2024/a/industry/51.csv`) include pre-computed `US000` (`agglvl_code == 14`, `own_code == 5` for private sectors; `10`/`0` for Total) and statewide `"XX000"` (`agglvl_code == 54` or `50`) rows.
    - **[BLS QCEW Data Viewer](https://www.bls.gov/cew/data-viewer.htm):** Interactive tables for U.S., state, and county private-sector wages.
    - **[BLS QCEW State & County Map](https://data.bls.gov/maps/cew/us):** Interactive map showing national, state, and county weekly wages side by side.
    - *Hint:* If your county sum differs slightly from `US000`, think about why—small counties with suppressed values (`disclosure_code == "N"`) are excluded from `bls_qcew_county.csv` but included in the national `US000` aggregate. Documenting that discrepancy is a great data-literacy check!

---

### Task 4: Visualizations (`ggplot2` — `6+ Distinct Chart Types`)

Your final report must include **at least 6 distinct chart types**, each answering a specific question with clear titles, subtitles, axis labels with units, zero overlapping text, colorblind-safe palettes, source captions (`Source: U.S. Bureau of Labor Statistics`), and **written insights** explaining what each visualization reveals.

Choose from the following **10 chart prompts & R hints** (adapt them to your chosen Task 1 lens):

1. **Indexed / Multi-Series Line Chart (`bls_timeseries.csv`)**
    - *Question:* Are private-sector wages keeping pace with inflation across categories (Shelter, Food, Energy)?
    - *Hint:* Rescale each series's values for your chosen time window (e.g., `100 * value / first_value_in_window` so every line starts at `100` at the start of that segment) before plotting with `geom_line()`.
2. **Bar / Grouped Bar Chart (`bls_oews_national.csv` or `bls_timeseries.csv`)**
    - *Question:* Which occupations pay the highest/lowest median wages, or how do annual JOLTS Hires, Quits, and Layoffs compare over time?
    - *Hint:* Use `geom_col()` with `reorder()` and `coord_flip()` for long occupation titles, or `position = "dodge"` for annual JOLTS turnover comparisons.
3. **Violin Plot with Boxplot / Quartile Overlay (`bls_qcew_county.csv` or `bls_oews_msa.csv`)**
    - *Question:* How unequal are county-level weekly wages within each industry, or occupational medians across ~390 MSAs?
    - *Hint:* Layer `geom_violin()` with an embedded `geom_boxplot(width = 0.12)` (and optionally handle extreme upper-tail outliers or log scales) to expose bimodal or heavy-tailed distributions that averages hide.
4. **Dumbbell / Range Plot (`bls_oews_national.csv`)**
    - *Question:* Which occupations have the widest gap between entry-level (`a_pct10`) and senior-level (`a_pct90`) annual pay?
    - *Hint:* Combine `geom_segment()` connecting `a_pct10` to `a_pct90` with `geom_point()` endpoints across 12–18 detailed occupations, and handle top-coded `NA`s first.
5. **Scatter / Bubble Plot (`bls_oews_msa.csv`)**
    - *Question:* Does regional job concentration (`loc_quotient`) correlate with higher median pay (`a_median`) across metro areas?
    - *Hint:* Filter to 1–2 occupations, map bubble size to total employment (`tot_emp`, dropping `NA`s first), apply an employment floor to avoid tiny-MSA noise, and highlight key metro labels cleanly.
6. **Calendar Heatmap (`bls_timeseries.csv`)**
    - *Question:* How do seasonality and macroeconomic shocks appear across months and years?
    - *Hint:* Plot `Year × Month` (`month(date, label = TRUE)`) for `Unemployment_Rate_Pct` or MoM CPI % change using `geom_tile()` and a perceptually uniform palette (`scale_fill_viridis_c()`), and note/highlight the missing `2025-10` cell.
7. **Ridgeline Plot or Histogram with Density (`bls_qcew_county.csv`)**
    - *Question:* How do county wage distributions compare across sectors or selected states (`CA`, `TX`, `NY`, `OH`)?
    - *Hint:* Use `ggridges::geom_density_ridges()` or raincloud/half-violin layouts (`geom_violin()` + `geom_jitter()`) to compare full shapes side by side.
8. **Choropleth Map (`bls_qcew_county.csv`)**
    - *Question:* Where are high- and low-wage counties clustered geographically for a given industry?
    - *Hint:* Map 5-digit string `area_fips` using `usmap` or `tigris` / `sf` (`geom_sf()`), filter to one `industry_label`, and exclude non-state territories if mapping the 50 states + DC.
9. **Small Multiples (Faceted Line Chart) or Slopegraph (`bls_timeseries.csv`)**
    - *Question:* How did JOLTS Openings, Hires, Quits, and Layoffs evolve around 2020–2025, or how much did CPI categories shift between two benchmark years?
    - *Hint:* For faceted small multiples across mixed-scale series, use `facet_wrap(~ metric, scales = "free_y")`; for slopegraphs, aggregate to annual means for two years (e.g., `2019` vs. `2024`).
10. **Beeswarm / Strip Plot or Treemap (`bls_oews_national.csv`)**
    - *Question:* How do total employment (`tot_emp`) and median pay (`a_median`) distribute across major occupation groups or detailed 2-digit SOC families?
    - *Hint:* A jittered strip/beeswarm plot (`geom_jitter()` or `ggbeeswarm::geom_beeswarm()`) sized by `tot_emp` across 2-digit SOC families mirrors FlowingData's *Salary and Occupation* view; a treemap (`treemapify::geom_treemap()`) or stacked bar highlights workforce share.

#### *(Optional)* Extra NAICS Sectors You Can Uncomment in `fetch_bls_data.R`

Beyond the 4 starter sectors in `qcew_industries`, `fetch_bls_data.R` includes commented-out 2-digit NAICS sectors ready to uncomment (note that BLS uses underscores for ranges like `48_49`):

| NAICS Code | Industry | Analytical & Visual Hook |
| :--- | :--- | :--- |
| **`31_33`** | Manufacturing | Broadly distributed industrial employment; pairs well with Construction (`23`) and Retail (`44_45`). |
| **`72`** | Accommodation & Food Services | Low median wages with resort/urban outliers—strong contrast against Tech (`51`). |
| **`52`** | Finance & Insurance | Even sharper hub concentration than Tech (NYC, Charlotte, Chicago)—extreme upper-tail violin and weighted-vs-unweighted gap. |
| **`54`** | Professional, Scientific & Technical Services | Pairs with `51` (Tech) and `52` (Finance) for a **"Knowledge Economy Trio."** |
| **`21`** | Mining, Quarrying & Oil/Gas Extraction | Flips the urban-vs-rural pattern: peak wages appear in *rural* energy counties (West Texas, North Dakota, Wyoming). |
| **`23`** | Construction | Broadly present across nearly all counties; pairs naturally with `31_33` (Manufacturing). |
| **`48_49`** | Transportation & Warehousing | Highlights regional logistics/fulfillment hubs vs. `44_45` (Retail Trade). |
| **`61`** | Educational Services (Private) | Contrasts college-town/institutional counties against `62` (Healthcare). |
| **`71`** | Arts, Entertainment & Recreation | Exposes tourism/resort outlier counties on violin + strip plots. |

*Suggested 4-Sector Bundles:* White-Collar Hubs (`51`, `52`, `54`, `62`) · Goods, Logistics & Retail (`23`, `31_33`, `48_49`, `44_45`) · Urban vs. Rural Wealth Engines (`51`, `52`, `21`, `31_33`) · Experience & Care Economy (`61`, `62`, `71`, `72`).

---

### Task 5 *(Optional Extension)*: Regression Modeling (`lm()` & `glm()`)

If you want to go beyond descriptive visualizations, the cross-sectional and time-series datasets support simple linear and logistic regression in R:

- **Linear Regression (`lm()` + `geom_smooth(method = "lm")`):**
    - *Hints:* Test whether log workplace size (`log(workers_per_estab)`), log county employment, and industry explain county weekly wages (`bls_qcew_county.csv`); quantify the slope of `loc_quotient` on median pay for a single occupation (`bls_oews_msa.csv`); or explore the **Phillips Curve** (`wage_yoy_pct` vs. `Unemployment_Rate_Pct` or `quits_to_layoffs` by era using YoY % changes rather than raw trending levels).
- **Logistic Regression (`glm(..., family = binomial)`):**
    - *Hints:* Model binary outcomes such as whether a county pays above its **within-industry** median (`bls_qcew_county.csv`) or whether an MSA beats the national median wage (`bls_oews_msa.csv` joined with `bls_oews_national.csv`), and interpret exponentiated coefficients as odds ratios (`exp(coef(model))`). Watch out for **target leakage** (for example, do not predict `a_pct90 / a_pct10 > 2.5` using `a_pct10` as a predictor), and isolate one `o_group` level and drop `NA`s before fitting.

---

### Task 6 *(Extra Credit)*: Interactive Shiny Dashboard (`Posit Connect Cloud`)

Turn your static BLS analysis into an interactive web dashboard and deploy it live using the course **ER Injuries Shiny Template** (`shiny-project-er-injuries`: `app.R`, `setup.R`, `renv.lock`, `data/`).

- **Live Template Demo:** [ER Injuries Explorer on Posit Connect Cloud](https://connect.posit.cloud/jravi123/content/01a204fc-7f04-0149-2390-5e7ab630b838)

#### 1. Set Up Your Shiny App Folder
Create a dedicated folder inside your own **public** GitHub repository (e.g., `shiny_app/`) modeled after the starter template:

```text
shiny_app/
├── app.R          # Shiny UI (shinydashboard) + reactive server logic
├── setup.R        # Optional helper script to install packages & update renv.lock
├── renv.lock      # Locked R version & CRAN packages (must sit next to app.R)
└── data/          # Pre-cleaned BLS CSVs (do NOT run fetch_bls_data.R inside app.R)
    ├── bls_timeseries.csv
    ├── bls_qcew_county.csv
    └── ...
```

> **Important:** Save your cleaned BLS CSVs into `shiny_app/data/` and load them with relative paths (`read_csv("data/...")`). Never put `install.packages()` or live BLS API calls inside `app.R`—Posit Connect Cloud blocks runtime package installation and live API calls will slow down or break startup.

#### 2. Adapt the Template to Your BLS Research Questions
Keep the `dashboardPage()` layout simple and focused on your Task 1 lens:
- **Left Sidebar (`dashboardSidebar`):** Add 2–4 intuitive inputs, such as an industry dropdown (`industry_label`), state/metro filter, metric toggle (`Nominal` vs. `Real_Wage` or `Weighted` vs. `Unweighted`), and an employment floor slider (`tot_emp` or `annual_avg_emplvl`).
- **Right Pane (`dashboardBody`):** Include a header box showing the active selection, 2–3 KPI `valueBox()` cards (e.g., Total Employment, Weighted Avg Weekly Wage, Median Wage), 1–2 reactive `ggplot2` charts, and a top-N summary `tableOutput()`.

#### 3. Check Your R Version & Generate `renv.lock` (or `manifest.json`)
- **R Version:** Use **R 4.4.x or 4.5.x** if possible (Posit Connect Cloud supports **R 4.0.0–4.6.0**, and the native pipe `|>` requires **R >= 4.1.0**).
- **Test locally:** Run `shiny::runApp()` inside `shiny_app/` and verify every filter updates cleanly without errors.
- **Lock dependencies automatically:** Inside `shiny_app/` (in the exact same folder as `app.R`), run the template's `setup.R` helper (or `renv::snapshot(prompt = FALSE)` / `rsconnect::writeManifest()`):
  ```r
  source("setup.R")
  ```
  This installs any missing packages locally and writes `renv.lock` right next to `app.R`.

#### 4. Push to GitHub & Deploy to Posit Connect Cloud
1. Commit and push `app.R`, `data/`, and `renv.lock` (or `manifest.json`) to your own **public** GitHub repository (`git add app.R data/ renv.lock && git commit -m "Add Shiny app" && git push`).
2. Sign in to [Posit Connect Cloud](https://connect.posit.cloud/) (free account) and click **Publish**.
3. Authorize the **Posit Connect Cloud GitHub App**, select **Shiny** as the framework, choose your GitHub repo and branch, and set **Primary file** to `app.R` (or `shiny_app/app.R`).
4. Click **Publish** and verify your live dashboard loads cleanly at your `https://connect.posit.cloud/...` URL.

---

## Deliverables & Grading Rubric

Submit a reproducible **Quarto (`.qmd`)** or **R Markdown (`.Rmd`)** report rendered to **HTML/PDF** containing:

- **Introduction & Research Questions** (10%) — cohesive focus lens, context, and clear multi-dataset questions
- **Data Cleaning & Preparation** (15%) — documented code handling missing values (including `2025-10-01` time-series gaps and OEWS suppression), `o_group`/FIPS filtering, and reshaping/feature engineering
- **Visualizations (6+ distinct chart types)** (45%) — appropriate encodings, legible labels, zero overlapping text, colorblind-safe palettes
- **Written Insights & Narrative** (20%) — clear interpretation of what each chart reveals (e.g., why violin plots and weighted-vs-unweighted checks expose concentration that averages hide)
- **Code Quality & Reproducibility** (10%) — clean `tidyverse` pipeline that runs end-to-end from `fetch_bls_data.R` without manual edits
- *(Extra Credit)* **Interactive Shiny App** — include both your **live Posit Connect Cloud URL** and **GitHub repository link** (containing `app.R`, `data/`, and `renv.lock` or `manifest.json`) in your report
