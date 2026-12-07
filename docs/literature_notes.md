# Literature sources and interpretation

The report places the project within cigarette-demand research without claiming to replicate these studies. Bibliographic metadata were checked against publisher, author, institutional, or official package sources. Access to some full texts was limited, so numerical claims are restricted to accessible primary material.

| Source | Verified material and source link | Use in the report |
| --- | --- | --- |
| Baltagi and Levin (1986), REStat 68(1), 148-155 | Publisher record: https://www.jstor.org/stable/1924938 ; abstract reproduced by WHO FCTC: https://extranet.who.int/fctcapps/fctcapps/fctc/kh/tobacco-taxation/e-library/estimating-dynamic-demand-cigarettes-using-panel-data | Dynamic state-panel demand and explicit bootlegging modeling. No specific numerical estimate is attributed because full-text access was unavailable |
| Becker, Grossman, and Murphy (1990), NBER Working Paper 3322 | Primary abstract: https://www.nber.org/papers/w3322 ; DOI: https://doi.org/10.3386/w3322 | Specific 4% short-run and 7.5% long-run responses to a permanent 10% price rise; consumption is measured using annual per-capita cigarette sales |
| Becker, Grossman, and Murphy (1994), AER 84(3), 396-418 | Published abstract indexed at https://econpapers.repec.org/article/aeaaecrev/v_3a84_3ay_3a1994_3ai_3a3_3ap_3a396-418.htm | General finding that long-run responses exceed short-run responses. The numerical benchmark is attributed separately to the 1990 working paper |
| Gallet and List (2003), Health Economics 12(10), 821-835 | Publisher abstract: https://onlinelibrary.wiley.com/doi/10.1002/hec.765 | Specification, data, and estimation explain variation in elasticities. No exact meta-analytic mean or median is claimed without the full table |
| Gruber and Kőszegi (2004), JPubE 88(9-10), 1959-1987 | Full author manuscript: https://www.wiwi.uni-bonn.de/koszegi/addictionincidence.pdf | Individual-income differences and welfare incidence under self-control assumptions. Our state-income gradient cannot identify individual incidence or tax progressivity |
| Cameron and Miller (2015), JHR 50(2) | DOI: https://doi.org/10.3368/jhr.50.2.317 ; author manuscript: https://cameron.econ.ucdavis.edu/research/Cameron_Miller_JHR_2015_February.pdf | Clustered inference, fixed-effects conventions, and the wild-cluster bootstrap as a sensitivity check |
| Croissant and Millo (2008), JSS 27(2), 1-43; plm::Cigar | Package paper: https://doi.org/10.18637/jss.v027.i02 ; official dataset documentation: https://cran.r-project.org/web/packages/plm/refman/plm.html | A follow-up panel, documented as 46 units in 1963-1992, with per-capita disposable income, CPI, and minimum adjoining-state price. These fields improve measurement but do not automatically resolve endogeneity |

The original Farrelly et al. (2001), Abadie et al. (2010), and Zeileis et al. (2020) references are retained.

## Interpretive boundaries

- The negative sales association could partly reflect purchase relocation, but the current panel does not measure that component. Cross-border purchasing is not asserted as the established explanation for its magnitude.
- Slow adjustment in addiction models makes different temporal responses plausible. Differencing a correctly specified static equation does not itself identify a short-run effect distinct from a long-run effect.
- The income result is a secondary, imprecise state-level comparison. A wide interval is not evidence of equal responsiveness.
- No lagged-sales model is added merely on the claim that T=26 makes fixed-effects bias moderate. A dynamic model would require its own identification and bias assessment.

The level-model point estimates imply inelastic responses, but M1 and M2 intervals include slopes below -1. Only the M3 interval lies entirely between -1 and zero. Mechanical spending calibrations describe the fitted point estimates.
