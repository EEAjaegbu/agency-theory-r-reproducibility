# 02_descriptives_models.R -------------------------------------------------
# Descriptive statistics, reliability, correlation, EH1-EH8 and joint model.

cronbach_alpha <- function(items) {
  k <- ncol(items)
  if (k < 2) return(NA_real_)
  total_var <- stats::var(rowSums(items))
  if (!is.finite(total_var) || total_var <= 0) return(NA_real_)
  (k / (k - 1)) * (1 - sum(vapply(items, stats::var, numeric(1))) / total_var)
}

adjusted_skew <- function(x) {
  n <- length(x)
  s <- stats::sd(x)
  if (n < 3 || s == 0) return(NA_real_)
  n / ((n - 1) * (n - 2)) * sum(((x - mean(x)) / s)^3)
}

summarise_constructs <- function(scores, items) {
  descriptive <- do.call(rbind, lapply(names(CONSTRUCTS), function(name) {
    x <- scores[[name]]
    data.frame(Construct = name, N = length(x), Mean = mean(x),
               SD = stats::sd(x), Min = min(x), Max = max(x),
               Skewness = adjusted_skew(x),
               Shapiro_W = unname(stats::shapiro.test(x)$statistic),
               Shapiro_p = stats::shapiro.test(x)$p.value)
  }))
  alpha <- do.call(rbind, lapply(names(CONSTRUCTS), function(name) {
    ids <- CONSTRUCTS[[name]]
    data.frame(Construct = name, Item_count = length(ids),
               Alpha = cronbach_alpha(items[ids]))
  }))
  rownames(descriptive) <- rownames(alpha) <- NULL
  list(descriptive = descriptive, reliability = alpha)
}

correlation_tables <- function(scores) {
  variables <- names(CONSTRUCTS)
  p <- stats::cor(scores[variables], method = 'pearson')
  s <- stats::cor(scores[variables], method = 'spearman')
  long <- do.call(rbind, lapply(c('Pearson', 'Spearman'), function(method) {
    m <- if (method == 'Pearson') p else s
    z <- as.data.frame(as.table(m), stringsAsFactors = FALSE)
    names(z) <- c('Construct_X', 'Construct_Y', 'Correlation')
    z$Method <- method
    z
  }))
  list(pearson = p, spearman = s, long = long)
}

MODEL_SPECS <- list(
  EH1 = PAC ~ IA,
  EH2 = AC ~ PAC,
  EH4 = IA ~ IAE,
  EH5 = MA ~ IAE,
  EH6 = IAE ~ BI,
  EH7 = MA ~ BI
)

fit_primary_models <- function(scores) {
  models <- lapply(MODEL_SPECS, function(f) stats::lm(f, data = scores))
  models$Total_IA_AC <- stats::lm(AC ~ IA, data = scores)
  models$Mediation_Joint <- stats::lm(AC ~ IA + PAC, data = scores)
  models$Governance_Joint <- stats::lm(MA ~ BI + IAE, data = scores)
  centered <- scores
  centered$IAE_c <- centered$IAE - mean(centered$IAE)
  centered$BI_c <- centered$BI - mean(centered$BI)
  centered$IAE_BI <- centered$IAE_c * centered$BI_c
  models$Moderation_Main <- stats::lm(MA ~ IAE_c + BI_c, data = centered)
  models$EH8 <- stats::lm(MA ~ IAE_c + BI_c + IAE_BI, data = centered)
  models
}

extract_coefficient_table <- function(models, scores) {
  do.call(rbind, lapply(names(models), function(name) {
    fit <- models[[name]]
    coef_tab <- summary(fit)$coefficients
    conf <- stats::confint(fit)
    outcome <- all.vars(formula(fit))[1]
    tbl <- data.frame(
      Model = name, Term = rownames(coef_tab),
      B = coef_tab[, 1], OLS_SE = coef_tab[, 2],
      t_value = coef_tab[, 3], OLS_p = coef_tab[, 4],
      OLS_CI_low = conf[, 1], OLS_CI_high = conf[, 2],
      R_squared = summary(fit)$r.squared,
      Adjusted_R_squared = summary(fit)$adj.r.squared,
      stringsAsFactors = FALSE, row.names = NULL
    )
    # Standardized beta makes sense for named original composite predictors.
    tbl$Standardized_Beta <- vapply(tbl$Term, function(term) {
      if (!term %in% names(scores)) return(NA_real_)
      as.numeric(coef(fit)[[term]]) * stats::sd(scores[[term]]) /
        stats::sd(scores[[outcome]])
    }, numeric(1))
    tbl
  }))
}

summarise_moderation <- function(models) {
  base <- models$Moderation_Main
  full <- models$EH8
  change <- summary(full)$r.squared - summary(base)$r.squared
  compare <- stats::anova(base, full)
  data.frame(
    R2_without = summary(base)$r.squared,
    R2_with = summary(full)$r.squared,
    Change_R2 = change,
    Interaction_B = coef(full)[['IAE_BI']],
    Interaction_p = summary(full)$coefficients['IAE_BI', 4],
    Nested_F = compare$F[2], Nested_p = compare$`Pr(>F)`[2]
  )
}

summarise_joint <- function(models) {
  bionly <- models$EH7
  together <- models$Governance_Joint
  comp <- stats::anova(bionly, together)
  data.frame(
    R2_BI_only = summary(bionly)$r.squared,
    R2_BI_IAE = summary(together)$r.squared,
    Added_R2_IAE = summary(together)$r.squared - summary(bionly)$r.squared,
    Nested_p = comp$`Pr(>F)`[2]
  )
}
