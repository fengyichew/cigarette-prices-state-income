# Plain-English guide

## Question

When a state's cigarette prices are higher than expected from its usual level and the national pattern that year, are recorded sales lower? Does this relationship differ between states that started with lower and higher income in 1972?

These are comparisons of states over time, not individual richer and poorer smokers.

## Models

**M1:** Adjust for persistent state characteristics, common annual changes, and current income.

**M2 (secondary income comparison):** Also allow the price-sales slope to vary with baseline state income, and allow initially richer and poorer states different national sales patterns each year. This is the primary income model.

**M3:** Also allow each state a straight-line trend in log sales. This checks whether the relationship persists beyond smooth state trajectories.

Fixed effects and trends address some confounding but do not isolate a price intervention.

## Findings

- M1's price coefficient is about -0.90.
- M2's slope at mean baseline log income is about -0.85. Locally, a 1% price difference is associated with about 0.85% lower fitted sales. Under the model, a 10% difference corresponds to about 7.7% lower fitted sales.
- State trends reduce the slope to about -0.59. The sign persists but its size changes.
- Income interactions are positive but uncertain: 0.375 (SE 0.781) in M2 and 0.606 (SE 0.692) in M3. We cannot reliably establish an income gradient.
- Excluding California entirely gives similar level-model results; removing any one state preserves the negative price coefficient.
- Annual first differences give a smaller slope, about -0.23, using different variation. Do not call this an identified long-run demand parameter.

## Understanding the interaction

M2's fitted price slope is approximately `-0.846 + 0.375 × centered baseline log income`. A state at mean baseline income has centered income zero. Richer states have positive centered income, making the point-estimated slope slightly less negative. But the interaction interval includes both directions.

At the 25th and 75th income percentiles, M2's slopes are about -0.882 and -0.817. Their difference is 0.065, with a 95% interval from -0.209 to 0.339. Both slopes can be negative while their difference is inconclusive.

## What the additional checks say

The null-imposed wild cluster bootstrap gives interaction p-values of 0.678 in M2 and 0.490 in M3, using 9,999 state-level sign draws. It supports the same inconclusive interpretation as the original tests.

At the estimated standard errors, a rough 80%-power benchmark would require an IQR slope difference of about 0.388 in M2 or 0.344 in M3. These are precision benchmarks, not proof that the design could never detect a real effect. The estimated M2 difference is only about 0.065, with a wide interval.

## Economic interpretation

The level-model point estimates are below one in absolute value, although M1 and M2 intervals also include elastic responses; only M3's interval lies entirely between -1 and zero. Mechanically, the fitted proportional fall in packs is smaller than the price increase, so price multiplied by fitted sales rises. That does not directly determine tax revenue because retail price includes more than taxes.

Cross-border buying can make sales more price-sensitive than residents' smoking: some purchases move rather than disappear. This is a plausible mechanism, not one we can measure in this dataset.

Gradual adjustment in addictive consumption can help explain why annual changes show a smaller coefficient. However, levels and first differences are not automatically identified long- and short-run effects. Measurement error, omitted trends, and other model differences can also explain the gap.

## Conclusion

Supported: a negative adjusted price-sales association in this selected historical panel, with sensitivity in its magnitude.

Unresolved: whether initial state income reliably predicts different slopes.

Not established: a causal tax effect, a pure price effect separated from tobacco-control activity, an individual-income pattern, or an all-US population average. Prices can move with other policies and demand; purchases can cross state borders; important policy states are excluded.

## Review questions

1. Why 1,005 observations? 39 states times 26 years, minus California's nine post-1988 observations.
2. Why baseline income? To define a fixed context rather than one changing with later outcomes. It remains observational and aggregate.
3. Why year-by-income terms? To allow initially richer and poorer states different common annual sales patterns.
4. Why state clustering? Annual errors within a state may be related; 1,005 observations are not 1,005 independent policy units.
5. Why does the trend coefficient change? Trends remove additional smooth state variation, which may reflect omitted factors and persistent price-related changes alike.
6. Does a large interaction p-value prove equal slopes? No. The interval is wide and meaningful differences remain possible.
7. Why no causal elasticity claim? The analysis does not establish that price changes are independent of unmeasured sales determinants.
8. How is this different from the replication? The replication uses synthetic control to estimate a California program gap; this project estimates multi-state price associations and income interactions.

See generated CSVs for unrounded estimates and full intervals. The report includes the literature comparisons and their sources.
