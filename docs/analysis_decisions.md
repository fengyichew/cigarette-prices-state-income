# Analysis decisions and replication-feedback response

The research question, 1972-1997 sample, and exclusion of California after 1988 follow the individual HW 4 proposal. The main aim is the price-sales association and its specification sensitivity. Baseline-income slope differences are a secondary aim. These models were estimated during feasibility work; this is not a preregistered analysis.

## Models and inference

1. Do not delete observations on unused beer or demographic variables. Center baseline income across the original 39 states once and preserve that centering in exclusion checks.
2. Use state-clustered HC1 covariance estimates, including G/(G-1) and (N-1)/(N-K) adjustments, and t(G-1) reference distributions. Count all estimated model columns consistently. State effects nested within clusters are included in K; alternative conventions may give somewhat smaller standard errors.
3. Include year-by-baseline-income terms. Compute marginal slopes from the full covariance and test their IQR contrast directly. State fixed effects absorb the time-invariant baseline-income main effect.
4. Fit the full state-trend space after omitting redundant columns: two in M3 and one in the common-slope trend model. Verify no aliased coefficients.
5. Compare California exclusion, first differences, and all leave-one-state-out fits. These diagnose sensitivity without isolating a causal price effect.
6. Plot descriptive means on the balanced 38-state panel to prevent composition artifacts when California leaves the main analysis sample in 1989.
7. Generate reported numbers, tables, and figures from one workflow. Independently verify M2's price coefficient and HC1 variance using FWL and cluster scores.

## Additional inference and precision

The income interactions use a null-imposed wild cluster bootstrap-t with 9,999 state-level Rademacher draws, seed 20261206, restricted residuals, and refitted clustered HC1 studentization. The optimized computation is algebraically equivalent to OLS refitting and is checked against direct fits for deterministic sign patterns. The p-value is (1 + exceedances)/(B + 1), and Monte Carlo standard errors are saved. This gives p=0.6784 for M2 and p=0.4904 for M3; the income result remains inconclusive.

At the estimated variance, the approximate IQR slope contrasts needed for 80% power in a two-sided 5% test are 0.388 (M2) and 0.344 (M3). The formula is (t_crit + z_0.80) times the contrast SE. This is a precision benchmark, not a prospective power analysis or retrospective observed-power claim. It does not prove that heterogeneity is absent.

## Replication feedback applied

The two replication referee reports emphasize counterfactual stability, policy interpretation, and reproducibility; Qiaoshi Yang's report additionally addresses mismatches between shared code and presented diagnostics. The reports are not redistributed in this individual repository.

| Theme | Individual-project response | Remaining limit |
| --- | --- | --- |
| Counterfactual stability | Trends and first-difference checks | No causal counterfactual is identified |
| Influential donor states | Leave every state out of the regressions in turn | Regression exclusions are distinct from synthetic-control donor exclusions |
| Program effects versus prices | Exclude post-1988 California; check full California exclusion | Other policy confounding remains |
| Sales versus consumption | Discuss purchasing-location responses explicitly | No neighboring-price measure is available in the main panel |
| Shared code and results | One documented pipeline and generated report values | Computational agreement does not establish model validity |
| Clear descriptive comparisons | Balanced plotting sample and explicit equal-state weighting | No national population average is estimated |
| Placebo reference sets | Use regression inference and wild state-level signs here | The joint replication's placebo requests are separate |

The joint synthetic-control replication has not been modified by this project. Its attribution is retained separately from the individual analysis. The expanded literature and economic interpretation are documented in `literature_notes.md`.
