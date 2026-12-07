# STAT 5200 individual final project. Run from the repository root.
# All reported estimates, confidence intervals, tables, and figures originate here.
required <- c("sandwich", "ggplot2")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install required packages: ", paste(missing, collapse = ", "))
if (!file.exists("data/smoking.rda")) stop("Run from the project root; see README.md.")
for (folder in c("output/tables", "output/figures", "report/generated")) {
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
}
load("data/smoking.rda")
stopifnot(nrow(smoking) == 1209L, !anyDuplicated(smoking[c("state", "year")]))

# Construct the proposed sample before inspecting model outcomes. Baseline income
# is centered using one 1972 observation per state, not the unbalanced panel mean.
baseline <- subset(smoking, year == 1972, c(state, lnincome))
baseline_mean <- mean(baseline$lnincome)
names(baseline)[2] <- "baseline_raw"
panel <- merge(smoking, baseline, by = "state", sort = TRUE)
panel <- panel[order(panel$state, panel$year), ]
panel$baseline_income <- panel$baseline_raw - baseline_mean
panel$log_sales <- log(panel$cigsale)
panel$log_price <- log(panel$retprice)
panel$time <- panel$year - 1972
analysis <- subset(panel, year >= 1972 & year <= 1997 &
                     !(state == "California" & year >= 1989))
stopifnot(nrow(analysis) == 1005L, length(unique(analysis$state)) == 39L,
          !anyNA(analysis[c("log_sales", "log_price", "lnincome", "baseline_income")]),
          all(analysis$cigsale > 0), all(analysis$retprice > 0))
write.csv(analysis, "output/analysis_sample.csv", row.names = FALSE)

# Year-by-baseline-income terms allow a separate income gradient in each year.
# In the trend model, a common trend and an income-weighted trend are already
# spanned by those terms. Drop two state trends to obtain a full-rank basis for
# the same fitted space. The omitted states have distinct baseline incomes.
fit_model <- function(d, interaction = TRUE, trends = FALSE, differences = FALSE) {
  if (differences) {
    formula <- d_log_sales ~ d_log_price + d_lnincome + factor(year) +
      d_log_price:baseline_income + factor(year):baseline_income
  } else {
    formula <- log_sales ~ log_price + lnincome + factor(state) + factor(year)
    if (interaction) formula <- update(formula, . ~ . + log_price:baseline_income +
                                         factor(year):baseline_income)
    if (trends) {
      states <- sort(unique(d$state))
      omitted <- if (interaction) 2L else 1L
      if (interaction) {
        b <- unique(d[c("state", "baseline_raw")])
        stopifnot(diff(b$baseline_raw[match(tail(states, 2), b$state)]) != 0)
      }
      trend_names <- paste0("state_trend_", seq_len(length(states) - omitted))
      for (j in seq_along(trend_names)) {
        d[[trend_names[j]]] <- as.numeric(d$state == states[j]) * d$time
      }
      formula <- update(formula, paste(". ~ . +", paste(trend_names, collapse = "+")))
    }
  }
  model <- lm(formula, data = d, na.action = na.fail)
  stopifnot(!anyNA(coef(model)))
  covariance <- sandwich::vcovCL(model, cluster = d$state, type = "HC1", cadjust = TRUE)
  list(model = model, covariance = covariance, clusters = length(unique(d$state)),
       df = length(unique(d$state)) - 1L, data = d)
}

# Use a t(G-1) reference distribution rather than normal critical values.
tidy_model <- function(fit, name) {
  terms <- intersect(c("log_price", "log_price:baseline_income", "lnincome",
                       "d_log_price", "d_log_price:baseline_income", "d_lnincome"),
                     names(coef(fit$model)))
  estimate <- coef(fit$model)[terms]
  se <- sqrt(diag(fit$covariance))[terms]
  critical <- qt(.975, fit$df)
  data.frame(model = name, term = terms, estimate = unname(estimate),
             se = unname(se), lower = unname(estimate - critical * se),
             upper = unname(estimate + critical * se),
             p = unname(2 * pt(-abs(estimate / se), fit$df)),
             n = nobs(fit$model), states = fit$clusters, df = fit$df)
}
models <- list(M1 = fit_model(analysis, interaction = FALSE),
               M2 = fit_model(analysis), M3 = fit_model(analysis, trends = TRUE))
main <- do.call(rbind, lapply(names(models), function(nm) tidy_model(models[[nm]], nm)))
write.csv(main, "output/tables/main_models.csv", row.names = FALSE)

# Robustness checks do not change the proposed primary specification (M2).
no_california <- subset(analysis, state != "California")
sensitivity_models <- list(
  S1 = fit_model(analysis, interaction = FALSE, trends = TRUE),
  S2 = fit_model(no_california),
  S3 = fit_model(no_california, trends = TRUE))
diff_data <- do.call(rbind, lapply(split(analysis, analysis$state), function(d) {
  d <- d[order(d$year), ]
  out <- d[-1, ]
  stopifnot(all(diff(d$year) == 1))
  out$d_log_sales <- diff(d$log_sales)
  out$d_log_price <- diff(d$log_price)
  out$d_lnincome <- diff(d$lnincome)
  out
}))
sensitivity_models$S4 <- fit_model(diff_data, differences = TRUE)
sensitivity <- do.call(rbind, lapply(names(sensitivity_models), function(nm) {
  tidy_model(sensitivity_models[[nm]], nm)
}))
write.csv(sensitivity, "output/tables/sensitivity_models.csv", row.names = FALSE)

# Report slopes at income quartiles and their difference, using the full
# covariance of the main price coefficient and its interaction.
income_quartiles <- quantile(baseline$baseline_raw, c(.25, .5, .75))
marginal_slope <- function(fit, income, name, label) {
  weights <- setNames(rep(0, length(coef(fit$model))), names(coef(fit$model)))
  weights["log_price"] <- 1
  weights["log_price:baseline_income"] <- income - baseline_mean
  estimate <- sum(weights * coef(fit$model))
  se <- sqrt(drop(t(weights) %*% fit$covariance %*% weights))
  data.frame(model = name, income_percentile = label, baseline_log_income = income,
             estimate = estimate, se = se,
             lower = estimate - qt(.975, fit$df) * se,
             upper = estimate + qt(.975, fit$df) * se)
}
marginals <- do.call(rbind, lapply(c("M2", "M3"), function(nm) {
  do.call(rbind, lapply(seq_along(income_quartiles), function(i) {
    marginal_slope(models[[nm]], income_quartiles[i], nm, names(income_quartiles)[i])
  }))
}))
write.csv(marginals, "output/tables/income_marginal_slopes.csv", row.names = FALSE)
iqr_width <- unname(income_quartiles[3] - income_quartiles[1])
iqr_results <- main[main$term == "log_price:baseline_income", ]
for (v in c("estimate", "se", "lower", "upper")) iqr_results[[v]] <- iqr_results[[v]] * iqr_width
iqr_results$term <- "75th minus 25th percentile slope"
write.csv(iqr_results, "output/tables/income_iqr_contrast.csv", row.names = FALSE)

# Precision-based sensitivity benchmark, not retrospective observed power.
# A normal approximation gives roughly 80% power for a two-sided 5% test at
# (t_crit + z_.8) * SE. Treat the estimated variance as fixed for this benchmark.
precision <- iqr_results[c("model", "se", "df")]
precision$approx_detectable_iqr_difference <- (qt(.975, precision$df) + qnorm(.8)) * precision$se
precision$approx_power <- .8
precision$alpha <- .05
write.csv(precision, "output/tables/income_precision.csv", row.names = FALSE)
source("code/wild_cluster.R")
wild <- do.call(rbind, lapply(c("M2", "M3"), function(nm) {
  out <- wild_cluster_test(models[[nm]], "log_price:baseline_income")
  out$model <- nm
  out
}))
write.csv(wild, "output/tables/wild_cluster_interaction.csv", row.names = FALSE)

# Leave each state out and refit all nuisance parameters. Original baseline
# centering is retained so coefficients are comparable across exclusions.
loo <- do.call(rbind, lapply(sort(unique(analysis$state)), function(state_out) {
  d <- subset(analysis, state != state_out)
  do.call(rbind, lapply(c("M2", "M3"), function(nm) {
    out <- tidy_model(fit_model(d, trends = nm == "M3"), nm)
    out$excluded_state <- state_out
    out
  }))
}))
write.csv(loo, "output/tables/leave_one_state_out.csv", row.names = FALSE)

# Descriptive statistics and variation remaining after state and year effects.
description <- do.call(rbind, lapply(c("cigsale", "retprice", "lnincome"), function(v) {
  x <- analysis[[v]]
  data.frame(variable = v, n = length(x), mean = mean(x), sd = sd(x),
             min = min(x), max = max(x))
}))
write.csv(description, "output/tables/descriptive_statistics.csv", row.names = FALSE)
price_fe <- lm(log_price ~ factor(state) + factor(year), analysis)
within_price <- analysis$log_price - ave(analysis$log_price, analysis$state, FUN = mean)
variation <- data.frame(
  pooled_within_state_sd = sqrt(sum(within_price^2) / (nrow(analysis) - 39)),
  two_way_residual_rms = sqrt(mean(residuals(price_fe)^2)))
write.csv(variation, "output/tables/price_variation.csv", row.names = FALSE)
analysis$price_residual <- residuals(price_fe)
state_variation <- aggregate(price_residual^2 ~ state, analysis, sum)
names(state_variation)[2] <- "sum_squared_two_way_price_residual"
state_variation$share <- state_variation[[2]] / sum(state_variation[[2]])
write.csv(state_variation, "output/tables/state_price_variation.csv", row.names = FALSE)

# An independent FWL and cluster-score calculation checks the M2 coefficient
# and its sandwich variance, rather than testing only stored output labels.
X <- model.matrix(models$M2$model)
j <- match("log_price", colnames(X))
z <- lm.fit(X[, -j, drop = FALSE], X[, j])$residuals
fwl_beta <- sum(z * analysis$log_sales) / sum(z^2)
cluster_scores <- rowsum(z * residuals(models$M2$model), analysis$state)
manual_variance <- sum(cluster_scores^2) / sum(z^2)^2 *
  (nrow(X) - 1) / (nrow(X) - ncol(X)) * 39 / 38
stopifnot(isTRUE(all.equal(unname(coef(models$M2$model)[j]), fwl_beta, tolerance = 1e-8)),
          isTRUE(all.equal(unname(models$M2$covariance[j, j]), manual_variance, tolerance = 1e-8)))
writeLines(c("Sample and full-rank checks passed.",
             "Independent FWL coefficient and cluster-score HC1 variance agree with M2.",
             "M2 and M3 bootstrap-t calculations agree with direct OLS refits for deterministic sign patterns.",
             sprintf("Data MD5: %s", tools::md5sum("data/smoking.rda"))),
           "output/validation.txt")

# Save both PDF (LaTeX) and PNG (easy preview) versions of each figure.
library(ggplot2)
theme_set(theme_minimal(base_size = 11) +
            theme(panel.grid.minor = element_blank(), legend.position = "bottom"))
save_figure <- function(plot, name, width = 7, height = 4) {
  ggsave(paste0("output/figures/", name, ".pdf"), plot, width = width, height = height)
  ggsave(paste0("output/figures/", name, ".png"), plot, width = width, height = height, dpi = 180)
}
# Use the balanced 38-state panel for trends to avoid a composition break in 1989.
annual <- aggregate(cbind(cigsale, log_price) ~ year, no_california, mean)
save_figure(ggplot(annual, aes(year, cigsale)) + geom_line(linewidth = .8, colour = "#204B62") +
              labs(x = "Year", y = "Annual sales (packs per capita)",
                   subtitle = "Unweighted mean across 38 states, excluding California throughout"),
            "sales_trend")
save_figure(ggplot(analysis, aes(year, price_residual, group = state)) +
              geom_hline(yintercept = 0, colour = "grey60") +
              geom_line(alpha = .45, linewidth = .35, colour = "#204B62") +
              labs(x = "Year", y = "Residual log retail price",
                   subtitle = "Price after removing state and year fixed effects; analysis sample"),
            "price_variation")
grid <- seq(min(baseline$baseline_raw), max(baseline$baseline_raw), length.out = 100)
slope_grid <- do.call(rbind, lapply(c("M2", "M3"), function(nm) {
  do.call(rbind, lapply(grid, function(income) marginal_slope(models[[nm]], income, nm, "grid")))
}))
save_figure(ggplot(slope_grid, aes(baseline_log_income, estimate, colour = model, fill = model)) +
              geom_hline(yintercept = 0, colour = "grey55", linetype = 2) +
              geom_ribbon(aes(ymin = lower, ymax = upper), alpha = .13, colour = NA) +
              geom_line(linewidth = .8) +
              geom_rug(data = baseline, aes(x = baseline_raw), inherit.aes = FALSE, alpha = .4) +
              scale_colour_manual(values = c("M2" = "#204B62", "M3" = "#A34258")) +
              scale_fill_manual(values = c("M2" = "#204B62", "M3" = "#A34258")) +
              labs(x = "Baseline log income (1972)", y = "Price-sales slope",
                   colour = "Model", fill = "Model",
                   subtitle = "Pointwise 95% confidence intervals; state-clustered HC1, t(38)"),
            "income_slopes")
loo_price <- subset(loo, term == "log_price")
save_figure(ggplot(loo_price, aes(estimate, reorder(excluded_state, estimate), colour = model)) +
              geom_point(position = position_dodge(width = .5), size = 1.6) +
              geom_vline(xintercept = main$estimate[main$term == "log_price" & main$model == "M2"],
                         colour = "#204B62", linetype = 2) +
              geom_vline(xintercept = main$estimate[main$term == "log_price" & main$model == "M3"],
                         colour = "#A34258", linetype = 2) +
              scale_colour_manual(values = c("M2" = "#204B62", "M3" = "#A34258")) +
              labs(x = "Price-sales slope at original mean baseline income", y = "Excluded state",
                   colour = "Model", subtitle = "Dashed lines show full-sample coefficients"),
            "leave_one_state_out", height = 7)

# LaTeX tables and macros keep all reported numerical results synchronized.
fmt <- function(x, digits = 3) formatC(x, digits = digits, format = "f")
write_table <- function(path, header, rows, alignment) {
  writeLines(c(paste0("\\begin{tabular}{", alignment, "}"), "\\toprule",
               paste0(paste(header, collapse = " & "), " \\\\"), "\\midrule",
               paste0(apply(rows, 1, paste, collapse = " & "), " \\\\"),
               "\\bottomrule", "\\end{tabular}"), path)
}
cell <- function(table, model, term) {
  r <- table[table$model == model & table$term == term, ]
  if (!nrow(r)) return("--")
  paste0(fmt(r$estimate), " (", fmt(r$se), ")")
}
rows <- rbind(
  c("Log retail price", vapply(names(models), function(m) cell(main, m, "log_price"), "")),
  c("Price $\\times$ baseline income", vapply(names(models), function(m) cell(main, m, "log_price:baseline_income"), "")),
  c("Contemporaneous log income", vapply(names(models), function(m) cell(main, m, "lnincome"), "")),
  c("State and year effects", "Yes", "Yes", "Yes"),
  c("Year $\\times$ baseline income", "No", "Yes", "Yes"),
  c("State linear trends", "No", "No", "Yes"),
  c("Observations / states", "1,005 / 39", "1,005 / 39", "1,005 / 39"))
write_table("report/generated/main_table.tex", c("", "M1", "M2", "M3"), rows, "lrrr")
labels <- c("Sales (packs per capita)", "Retail price (cents per pack)", "Log income")
rows <- cbind(labels, fmt(description$mean, 2), fmt(description$sd, 2),
              fmt(description$min, 2), fmt(description$max, 2))
write_table("report/generated/descriptives.tex", c("Variable", "Mean", "SD", "Min", "Max"), rows, "lrrrr")
rows <- do.call(rbind, lapply(seq_len(nrow(marginals)), function(i) {
  r <- marginals[i, ]; c(r$model, paste0(sub("%", "", r$income_percentile), "th percentile"), fmt(r$estimate),
                        paste0("[", fmt(r$lower), ", ", fmt(r$upper), "]"))
}))
write_table("report/generated/marginals.tex", c("Model", "Baseline income", "Slope", "95\\% CI"), rows, "llrr")
sensitivity_labels <- c(S1 = "S1: Trends, common slope", S2 = "S2: Exclude California",
                        S3 = "S3: Exclude CA + trends", S4 = "S4: First differences")
rows <- do.call(rbind, lapply(names(sensitivity_models), function(nm) {
  price <- if (nm == "S4") "d_log_price" else "log_price"
  r <- subset(sensitivity, model == nm & term == price)
  c(sensitivity_labels[nm], cell(sensitivity, nm, price),
    cell(sensitivity, nm, paste0(price, ":baseline_income")), paste(r$n, r$states, sep = " / "))
}))
write_table("report/generated/sensitivity.tex", c("Specification", "Price (SE)", "Interaction (SE)", "$N$ / states"), rows, "lrrr")
rows <- do.call(rbind, lapply(c("M2", "M3"), function(nm) {
  r <- subset(wild, model == nm)
  p <- subset(main, model == nm & term == "log_price:baseline_income")$p
  c(nm, fmt(p), fmt(r$wild_p), fmt(r$mc_se), format(r$replications, scientific = FALSE))
}))
write_table("report/generated/wild_cluster.tex", c("Model", "$t$-test $p$", "Wild $p$", "MC SE", "Draws"), rows, "lrrrr")
macros <- character()
add_macro <- function(name, value) {
  macros <<- c(macros, paste0("\\newcommand{\\", name, "}{", value, "}"))
}
for (nm in names(models)) {
  prefix <- c(M1 = "One", M2 = "Two", M3 = "Three")[[nm]]
  for (term in c("log_price", "log_price:baseline_income")) {
    r <- main[main$model == nm & main$term == term, ]
    if (!nrow(r)) next
    suffix <- if (term == "log_price") "Price" else "Interaction"
    for (v in c("estimate", "se", "lower", "upper", "p")) {
      add_macro(paste0(prefix, suffix, tools::toTitleCase(v)), fmt(r[[v]]))
    }
  }
}
for (nm in c("M2", "M3")) {
  r <- subset(iqr_results, model == nm)
  prefix <- if (nm == "M2") "Two" else "Three"
  for (v in c("estimate", "lower", "upper")) add_macro(paste0(prefix, "Iqr", tools::toTitleCase(v)), fmt(r[[v]]))
  x <- subset(loo_price, model == nm)$estimate
  add_macro(paste0(prefix, "LooMin"), fmt(min(x)))
  add_macro(paste0(prefix, "LooMax"), fmt(max(x)))
}
add_macro("PriceWithin", fmt(variation$pooled_within_state_sd))
add_macro("PriceResidual", fmt(variation$two_way_residual_rms))
add_macro("TenPercentTwo", fmt(100 * (1.1^models$M2$model$coefficients["log_price"] - 1), 1))
add_macro("TenPercentThree", fmt(100 * (1.1^models$M3$model$coefficients["log_price"] - 1), 1))
add_macro("IncomeIqr", fmt(iqr_width))
add_macro("MeanSales", fmt(mean(analysis$cigsale), 1))
add_macro("PacksTwo", fmt(abs(mean(analysis$cigsale) * (1.1^coef(models$M2$model)["log_price"] - 1)), 1))
add_macro("SpendTwo", fmt(100 * (1.1^(1 + coef(models$M2$model)["log_price"]) - 1), 1))
add_macro("SpendThree", fmt(100 * (1.1^(1 + coef(models$M3$model)["log_price"]) - 1), 1))
for (nm in c("M2", "M3")) {
  prefix <- if (nm == "M2") "Two" else "Three"
  add_macro(paste0(prefix, "Detectable"), fmt(subset(precision, model == nm)$approx_detectable_iqr_difference))
  add_macro(paste0(prefix, "Wildp"), fmt(subset(wild, model == nm)$wild_p))
}
for (nm in names(sensitivity_models)) {
  prefix <- c(S1 = "CommonTrend", S2 = "NoCalifornia", S3 = "NoCaliforniaTrend", S4 = "Difference")[[nm]]
  price_term <- if (nm == "S4") "d_log_price" else "log_price"
  r <- subset(sensitivity, model == nm & term == price_term)
  for (v in c("estimate", "lower", "upper")) add_macro(paste0(prefix, tools::toTitleCase(v)), fmt(r[[v]]))
}
writeLines(macros, "report/generated/numbers.tex")
saveRDS(list(main = main, sensitivity = sensitivity, marginals = marginals,
             iqr = iqr_results, variation = variation), "output/analysis_summary.rds")
writeLines(sub("[[:space:]]+$", "", capture.output(sessionInfo())), "output/sessionInfo.txt")
print(main)
print(sensitivity)
print(iqr_results)
cat("\nAnalysis complete. Independent numerical checks passed.\n")
