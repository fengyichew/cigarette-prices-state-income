# Cigarette prices, sales, and initial state income

STAT 5200 individual final project, Feng Yi Chew, December 2026.

## Report

- [Final report PDF](report/final_project.pdf)
- [Editable LaTeX source](report/final_project.tex)
- [Data provenance and definitions](data/README.md)
- [Analysis decisions and inference](docs/analysis_decisions.md)
- [Plain-English guide](docs/analysis_guide.md)
- [Literature sources](docs/literature_notes.md)

The analysis uses 1,005 observations across 39 states during 1972-1997, excluding California after 1988. The price-sales association is negative across specifications, with a coefficient of -0.846 at mean baseline log income in the interaction model and -0.589 with state trends. The income comparison remains inconclusive; wild cluster bootstrap p-values are 0.678 and 0.490. Full interpretation, references, and limitations appear in the report.

## Reproduce

Open `cigarette-prices-state-income-final.Rproj` in RStudio, or run from this repository's root. Requirements: R, `sandwich`, `ggplot2`, and LaTeX providing `pdflatex`.

```r
# Install missing packages once:
install.packages(c("sandwich", "ggplot2"))

# Rebuild analysis and report:
source("code/02_analysis.R")
source("code/03_build_report.R")
```

Shell equivalent:

```sh
Rscript code/02_analysis.R
Rscript code/03_build_report.R
```

The analysis sources `code/wild_cluster.R` automatically. For wording-only changes, edit `report/final_project.tex` and run only the report-build script. Generated tables and numerical macros are updated through the analysis script.

LaTeX packages: `geometry`, `fontenc`, `lmodern`, `amsmath`, `amssymb`, `booktabs`, `graphicx`, `natbib`, `xcolor`, `hyperref`, `caption`, and `float`.

## Files

`code/` contains final analysis, bootstrap, and report-build scripts. `docs/` contains final methods, a reading guide, and source notes. `data/` contains the original public dataset, a CSV export, and provenance. `output/tables/` contains results and inference checks; `output/figures/` contains PDF figures. `report/generated/` contains LaTeX tables and numbers. The analysis sample, software versions, and computational checks are recorded in `output/analysis_sample.csv`, `output/sessionInfo.txt`, and `output/validation.txt`. `config/repository_url.txt` supplies the link embedded in the report.

## Attribution

The individual project builds on the public data setting and earlier individual feasibility work. The separate joint replication with Ying Zhang is credited in the report and available at https://github.com/zhangyingxiy/prop99-synthetic-control-replication. AI assistance is acknowledged in the report.
