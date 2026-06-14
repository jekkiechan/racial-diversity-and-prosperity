# The Effect of Racial Diversity on Prosperity in the United States

A county-level study of whether racial diversity is associated with higher wages across the
United States. Final group project for **STAT 333 (Applied Regression Analysis), University of
Wisconsin–Madison, 2017.**

By Tanapat R., Byung Jun Bae, and Somsakul Somboon.

<p align="center">
  <img src="figures/diversity_index_map.jpeg" alt="Diversity index across US counties" width="500">
</p>

## Research question

With immigration policy a live political question, we asked whether more racially diverse
counties tend to be more economically prosperous. If diverse labor markets let firms hire and
innovate faster, that growth could translate into higher pay — a measurable, county-level
correlation rather than a moral argument.

## Approach

**Measuring diversity — an entropy index.** For each of the ~3,000 US counties we computed a
Shannon entropy index over racial proportions (White, Black, Hispanic, Asian, Amerindian,
Other). The index is 0 for a completely homogeneous county and rises as the population is spread
more evenly across groups. Because raw entropy is unstable when a county has a tiny sliver of
some race, we added 0.05 to every proportion and renormalized — a smoothed index that is less
sensitive to near-zero shares. The original vs. adjusted distributions are compared in
[`figures/`](figures).

**Measuring prosperity — average annual pay.** We used BLS private-sector average annual pay per
county and modeled `log(pay)` to improve interpretability and tame heteroskedasticity.

**Controlling for confounders.** Education levels, unemployment rate, median age, population, and
urban/rural status were included as covariates, since each plausibly drives both diversity and
wages. We fit **separate multiple linear regressions for urban and rural counties** (urban defined
via USDA Rural-Urban Continuum Codes ≤ 3).

## Key finding

Controlling for the confounders above, **urban counties with a higher entropy index tend to have
higher average annual pay.** The relationship is weaker and less clear among rural counties.
Full coefficients, diagnostics, and caveats are in the [final report](report/final_report.pdf).

## Repository layout

```
.
├── R/
│   ├── diversity_wage_regression.R   # main analysis: entropy index + urban/rural wage regressions
│   ├── entropy_unadjusted.R          # same pipeline using the raw (un-smoothed) entropy index
│   ├── choropleth_maps.R             # county choropleths of the entropy index and wages
│   └── bls_exploration.R             # pulling/mapping BLS labor-force data (exploratory)
├── data/                             # input CSVs (see Data sources)
├── figures/                          # maps, distributions, and regression diagnostics
└── report/
    ├── final_report.pdf              # written report
    └── presentation.pdf              # slides
```

## Data sources

All inputs are in [`data/`](data):

| File | Contents | Source |
|------|----------|--------|
| `wage.csv` | County average annual pay (private sector) | BLS Quarterly Census of Employment and Wages |
| `Counties.csv` | County racial composition, education, median age | US Census / ACS |
| `unemployed.csv` | 2015 county unemployment rate | USDA ERS |
| `rural_urban.csv` | Rural-Urban Continuum Codes (RUCC 2013) | USDA ERS |
| `population.csv` | County population | American Community Survey |

Counties are joined on FIPS code.

## Running the analysis

Requires R with the following packages:

```r
install.packages(c("tidyr", "stringr", "dplyr", "choroplethr", "blscrapeR", "car", "stargazer"))
```

Run from the repository root so the relative `data/` paths resolve:

```r
setwd("/path/to/racial-diversity-and-prosperity")
source("R/diversity_wage_regression.R")   # fits wage_reg_urban / wage_reg_rural; summaries in sum_u / sum_r
source("R/choropleth_maps.R")             # renders the county maps
```

## Figures

| | |
|---|---|
| [`diversity_index_map.jpeg`](figures/diversity_index_map.jpeg) | Entropy (diversity) index by county |
| [`entropy_index_map.jpeg`](figures/entropy_index_map.jpeg) | Adjusted entropy index, R-rendered |
| `histogram_entropy_{original,adjusted}.jpeg` | Effect of the 0.05 smoothing on the index distribution |
| `boxplot_entropy_{original,adjusted}.jpeg` | Same comparison, as boxplots |
| `diagnostics_{urban,rural}.jpeg` | Residual / diagnostic plots for each regression |

## Caveats

This is an undergraduate course project. The analysis is **correlational, not causal** — the
entropy adjustment, the urban/rural split, and the choice of confounders are modeling decisions,
not settled methodology. Read the findings as an exercise in applied regression rather than a
policy conclusion.
