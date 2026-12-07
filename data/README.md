# Data provenance and measurement

`smoking.rda` is the original public `tidysynth::smoking` dataset downloaded October 25, 2026. `smoking.csv` is its readable export. The analysis reads the RDA without modifying its source values.

- Download source: https://raw.githubusercontent.com/cran/tidysynth/master/data/smoking.rda
- Package documentation: https://github.com/edunford/tidysynth/blob/master/R/data.R
- Study: Abadie, Diamond, and Hainmueller (2010), https://doi.org/10.1198/jasa.2009.ap08746
- Author manuscript: https://dspace.mit.edu/entities/publication/89e84a6e-7bb5-4327-bfef-53a86a0c8bab
- Original local RDA MD5: `b56f5e4db2dbc80d2196af387e10d1b1`.

The snapshot is retained to avoid depending on a changing upstream branch. There are 1,209 observations: 39 states during 1970-2000. This redistributes the original application panel; it is not a fresh administrative extraction.

| Variable | Interpretation | Qualification |
| --- | --- | --- |
| `state` | State name | California plus 38 selected donors |
| `year` | Calendar year | 1970-2000 |
| `cigsale` | Annual sales, packs per capita | Article units; package per-100,000 description conflicts |
| `retprice` | Retail cigarette price, cents per pack | Article Table 1; regression uses natural log |
| `lnincome` | Supplied logged income | Article prose: per-capita personal income; Table 1: GDP per capita in 1997 dollars; package: log mean income. Do not assert an exact dollar interpretation |
| `age15to24` | Population share aged 15-24 | Not used; incomplete coverage |
| `beer` | Per-capita beer consumption, gallons in article Table 1 | Not used; incomplete coverage and conflicting package units |

Income has 195 missing observations, corresponding to five years outside 1972-1997 across 39 states. Sales and prices are complete. Restricting to 1972-1997 and removing California in 1989-1997 gives 1,005 complete observations for the regression variables. Do not delete cases based on unused beer or demographic variables.

The donor pool excludes states with major tobacco-control programs or large tax increases. It is not an all-state panel. Sales need not equal residents' consumption because purchases can cross state borders. No individual smoking or income records are present.
