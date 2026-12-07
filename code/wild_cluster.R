# Null-imposed wild cluster bootstrap-t for one OLS coefficient (WCR11).
# Fixed regressors, restricted residuals, state-level Rademacher signs, and
# the same clustered HC1 studentization as the main analysis. No extra packages.
wild_cluster_test <- function(fit, term, B = 9999L, seed = 20261206L) {
  X <- model.matrix(fit$model)
  y <- model.response(model.frame(fit$model))
  j <- match(term, colnames(X))
  stopifnot(!is.na(j), B > 0, fit$model$rank == ncol(X))
  groups <- factor(fit$data$state)
  G <- nlevels(groups)
  restricted <- lm.fit(X[, -j, drop = FALSE], y)
  u0 <- restricted$residuals
  z <- lm.fit(X[, -j, drop = FALSE], X[, j])$residuals
  ss <- sum(z^2)
  Q <- qr.Q(qr(X))
  correction <- (nrow(X) - 1) / (nrow(X) - ncol(X)) * G / (G - 1)
  # S contains restricted cluster scores. A and C allow exact calculation of
  # unrestricted bootstrap residual scores without an N-by-B refitting loop.
  S <- drop(rowsum(z * u0, groups))
  A <- rowsum(z * Q, groups)
  C <- rowsum(u0 * Q, groups)
  H <- A %*% t(C)
  observed_t <- unname(coef(fit$model)[j] / sqrt(fit$covariance[j, j]))
  calculate_t <- function(W) {
    scores <- S * W - H %*% W
    beta <- drop(crossprod(S, W)) / ss
    variance <- correction * colSums(scores^2) / ss^2
    beta / sqrt(variance)
  }
  # Verify the optimized calculation against direct OLS and cluster scores for
  # deterministic sign patterns, including all +1 (the original sample).
  check_W <- cbind(rep(1, G), rep(c(-1, 1), length.out = G))
  fast_t <- calculate_t(check_W)
  for (i in seq_len(ncol(check_W))) {
    y_star <- restricted$fitted.values + u0 * check_W[as.integer(groups), i]
    direct <- lm.fit(X, y_star)
    scores <- rowsum(z * direct$residuals, groups)
    direct_se <- sqrt(correction * sum(scores^2) / ss^2)
    stopifnot(abs(fast_t[i] - direct$coefficients[j] / direct_se) < 1e-7)
  }
  stopifnot(abs(fast_t[1] - observed_t) < 1e-7)
  set.seed(seed)
  W <- matrix(sample(c(-1, 1), G * B, replace = TRUE), nrow = G)
  bootstrap_t <- calculate_t(W)
  stopifnot(all(is.finite(bootstrap_t)))
  exceedances <- sum(abs(bootstrap_t) >= abs(observed_t))
  p <- (exceedances + 1) / (B + 1)
  data.frame(term = term, observed_t = observed_t, wild_p = p,
             mc_se = sqrt(p * (1 - p) / B), replications = B,
             seed = seed, states = G, exceedances = exceedances)
}
