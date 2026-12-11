# 03_bootstrap_robustness.R ------------------------------------------------
# Mediation, HC3 robust inference and respondent influence analysis.
# Formula for mediation: a = IA -> PAC, b = PAC -> AC conditional on IA.
# Indirect association = a*b; NOT an identified causal mediation effect.

bootstrap_mediation <- function(data, B = 10000L, seed = 20260929L) {
  if (B < 1000L) warning('Fewer than 1,000 bootstrap draws: use for demos only.')
  set.seed(seed)
  n <- nrow(data)
  a_fit <- stats::lm(PAC ~ IA, data = data)
  total_fit <- stats::lm(AC ~ IA, data = data)
  joint_fit <- stats::lm(AC ~ IA + PAC, data = data)
  a <- unname(coef(a_fit)[['IA']])
  b <- unname(coef(joint_fit)[['PAC']])
  direct <- unname(coef(joint_fit)[['IA']])
  total <- unname(coef(total_fit)[['IA']])
  ab <- a * b
  draws <- numeric(B)
  for (i in seq_len(B)) {
    # Resample a FULL respondent record, not individual questionnaire cells.
    rows <- sample(seq_len(n), size = n, replace = TRUE)
    d <- data[rows, , drop = FALSE]
    am <- stats::lm(PAC ~ IA, data = d)
    bm <- stats::lm(AC ~ IA + PAC, data = d)
    draws[i] <- unname(coef(am)[['IA']] * coef(bm)[['PAC']])
  }
  invalid <- sum(!is.finite(draws))
  if (invalid > 0) {
    warning(sprintf('%d singular/invalid bootstrap estimates excluded.', invalid))
  }
  ok <- draws[is.finite(draws)]
  if (length(ok) < B * 0.95) stop('Too many invalid bootstrap fits.')
  ci <- unname(stats::quantile(ok, c(.025, .975), names = FALSE))
  summary <- data.frame(
    N = n, B_requested = B, B_valid = length(ok),
    Path_a = a, Path_b = b, Total_c = total, Direct_cprime = direct,
    Indirect_ab = ab, Decomposition_error = total - (direct + ab),
    Bootstrap_mean = mean(ok), Bootstrap_SE = stats::sd(ok),
    Bootstrap_bias = mean(ok) - ab,
    CI_low = ci[1], CI_high = ci[2],
    P_positive = mean(ok > 0),
    CI_excludes_zero = (ci[1] > 0 || ci[2] < 0)
  )
  list(summary = summary, draws = ok)
}

# HC3 robust covariance matrix using only base R.
# V_HC3 = (X'X)^(-1) X' diag(e_i^2/(1-h_i)^2) X (X'X)^(-1)
# Normal-reference z tests are used to match the published Python analysis.
# Small-sample tests with different reference distributions can yield other p-values.
hc3_table <- function(model) {
  x <- stats::model.matrix(model)
  e <- stats::residuals(model)
  h <- stats::hatvalues(model)
  if (any(h >= 1 - 1e-10)) stop('HC3 undefined due to leverage near one.')
  bread <- solve(crossprod(x))
  weighted_x <- x * as.numeric(e / (1 - h))
  V <- bread %*% crossprod(weighted_x) %*% bread
  est <- stats::coef(model)
  se <- sqrt(diag(V))
  z <- as.numeric(est) / se
  data.frame(
    Term = names(est), B = unname(est), HC3_SE = unname(se),
    HC3_z = z, HC3_p = 2 * stats::pnorm(abs(z), lower.tail = FALSE),
    HC3_CI_low = unname(est) - stats::qnorm(.975) * se,
    HC3_CI_high = unname(est) + stats::qnorm(.975) * se,
    row.names = NULL
  )
}

compute_hc3_models <- function(models) {
  keys <- c('EH1', 'EH2', 'EH4', 'EH5', 'EH6', 'EH7',
            'Governance_Joint', 'EH8')
  do.call(rbind, lapply(keys, function(key) {
    z <- hc3_table(models[[key]])
    z$Model <- key
    z
  }))
}

influence_diagnostics <- function(model) {
  data.frame(
    Respondent_row = seq_len(stats::nobs(model)),
    Fitted = stats::fitted(model), Residual = stats::residuals(model),
    Studentized = stats::rstudent(model),
    Leverage = stats::hatvalues(model),
    Cooks_D = stats::cooks.distance(model)
  )
}

# Koenker studentized Breusch-Pagan test without external dependencies.
# This is an auxiliary n*R2 test from regressing squared residuals on X.
breusch_pagan <- function(model) {
  e <- stats::residuals(model)
  X <- stats::model.matrix(model)
  if (ncol(X) < 2) stop('At least one predictor is required.')
  aux <- stats::lm.fit(x = X, y = e^2)
  fitted <- as.vector(X %*% aux$coefficients)
  r_squared <- 1 - sum((e^2 - fitted)^2) / sum((e^2 - mean(e^2))^2)
  stat <- length(e) * r_squared
  df <- ncol(X) - 1L
  data.frame(BP_statistic = stat, df = df,
             p_value = stats::pchisq(stat, df = df, lower.tail = FALSE))
}

leave_one_out_EH5 <- function(data) {
  # Sensitivity diagnostics. Do NOT remove cases from primary analysis.
  indexes <- c(NA_integer_, 28L, 26L, 21L)
  labels <- c('All respondents', 'Excluding row 28',
              'Excluding row 26', 'Excluding row 21')
  do.call(rbind, lapply(seq_along(indexes), function(j) {
    idx <- indexes[j]
    d <- if (is.na(idx)) data else data[-idx, , drop = FALSE]
    m <- stats::lm(MA ~ IAE, data = d)
    robust <- hc3_table(m)
    iae <- robust[robust$Term == 'IAE', ]
    data.frame(Sample = labels[j], N = nrow(d),
               B = unname(coef(m)[['IAE']]),
               OLS_p = summary(m)$coefficients['IAE', 4],
               HC3_SE = iae$HC3_SE, HC3_p = iae$HC3_p,
               R_squared = summary(m)$r.squared)
  }))
}

eligibility_regression_table <- function(samples) {
  keys <- c('EH1', 'EH2', 'EH5', 'EH6', 'EH7')
  do.call(rbind, lapply(names(samples), function(sample_name) {
    d <- samples[[sample_name]]
    fits <- fit_primary_models(d)
    do.call(rbind, lapply(keys, function(key) {
      fit <- fits[[key]]
      slope <- names(coef(fit))[2]
      ci <- stats::confint(fit)[slope, ]
      data.frame(
        Sample = sample_name, N = nrow(d), Hypothesis = key,
        Predictor = slope, B = unname(coef(fit)[[slope]]),
        OLS_p = summary(fit)$coefficients[slope, 4],
        CI_low = ci[1], CI_high = ci[2],
        R_squared = summary(fit)$r.squared,
        row.names = NULL
      )
    }))
  }))
}

# Measurement-overlap robustness from the published methods.
# BI3 and BI4 explicitly concern interactions with the audit function.
# BIcore consists of BI1, BI2, BI5 and BI6 only; this is a predefined check.
measurement_overlap <- function(items, scores) {
  d <- scores
  d$BIcore <- rowMeans(items[c('BI1', 'BI2', 'BI5', 'BI6')])
  rel <- cronbach_alpha(items[c('BI1', 'BI2', 'BI5', 'BI6')])
  audit_fit <- stats::lm(IAE ~ BIcore, data = d)
  accountability_fit <- stats::lm(MA ~ BIcore, data = d)
  out <- do.call(rbind, lapply(list(
    IAE_on_BIcore = audit_fit,
    MA_on_BIcore = accountability_fit
  ), function(m) {
    term <- 'BIcore'
    ci <- stats::confint(m)[term, ]
    data.frame(
      N = nrow(d), B = unname(coef(m)[[term]]),
      OLS_p = summary(m)$coefficients[term, 4],
      R_squared = summary(m)$r.squared,
      CI_low = ci[1], CI_high = ci[2]
    )
  }))
  out$Relationship <- rownames(out)
  rownames(out) <- NULL
  list(table = out, BIcore_alpha = rel)
}

# Useful diagnosis in the two-predictor governance model.
# With two predictors the variance-inflation factors are identical.
joint_governance_vif <- function(scores) {
  r <- stats::cor(scores$BI, scores$IAE)
  data.frame(Term = c('BI', 'IAE'), VIF = rep(1/(1 - r^2), 2))
}
