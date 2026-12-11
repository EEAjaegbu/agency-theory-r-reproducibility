# AGENCY THEORY RESEARCH — COMPLETE SINGLE-FILE R REPRODUCTION
# This script duplicates the modular functions for users preferring one file.
# Run inside the repository directory; use --mode=original only with approved source data.

# 01_data_preparation.R ----------------------------------------------------
# Recreates the original questionnaire scoring, without editing source data.
# IMPORTANT: the questionnaire column order is part of the analysis contract.
# Columns 1:13 = consent, screening and professional background.
# Columns 14:51 = 38 five-point Likert items in six construct blocks.

CONSTRUCTS <- list(
  IAE = paste0('IAE', 1:9),
  IA  = paste0('IA', 1:5),
  AC  = paste0('AC', 1:5),
  MA  = paste0('MA', 1:6),
  BI  = paste0('BI', 1:6),
  PAC = paste0('PAC', 1:7)
)

CONSTRUCT_LABELS <- c(
  IAE = 'Internal Audit Effectiveness',
  IA  = 'Information Asymmetry',
  AC  = 'Agency Costs',
  MA  = 'Managerial Accountability',
  BI  = 'Board Independence',
  PAC = 'Principal-Agent Conflict'
)

LIKERT <- c(
  'Strongly disagree' = 1,
  'Disagree' = 2,
  'Neither agree nor disagree' = 3,
  'Agree' = 4,
  'Strongly agree' = 5
)

read_questionnaire <- function(path) {
  if (!file.exists(path)) {
    stop(paste('Questionnaire CSV not found:', path), call. = FALSE)
  }
  raw <- utils::read.csv(
    path, check.names = FALSE, stringsAsFactors = FALSE,
    fileEncoding = 'UTF-8', na.strings = c('', 'NA')
  )
  if (ncol(raw) != 51L) {
    stop(sprintf('Expected 51 original columns; found %d. Confirm input CSV.', ncol(raw)))
  }
  if (nrow(raw) < 4L) stop('At least four rows required for regression checks.')
  raw
}

screen_questionnaire <- function(raw) {
  # Screening must use original text BEFORE numeric recoding.
  to_yes <- function(v) trimws(as.character(v)) == 'Yes'
  consent <- trimws(as.character(raw[[2]])) == 'I agree to participate.'
  a1 <- to_yes(raw[[3]])
  a2 <- to_yes(raw[[4]])
  a3 <- to_yes(raw[[5]])
  if (anyNA(consent) || anyNA(a1) || anyNA(a2) || anyNA(a3)) {
    stop('Missing screening fields: review consent and A1-A3.')
  }
  # Never analyse nonconsenting respondents; this is distinct from eligibility.
  consenting <- which(consent)
  list(
    consenting = consenting,
    fi = which(consent & a1),
    strict = which(consent & a1 & a2 & a3),
    counts = data.frame(
      Screen = c('All responses', 'Consented', 'A1 current FI',
                 'A2 at least 1 year', 'A3 sufficient knowledge',
                 'A1 + A2 + A3 and consent'),
      Count = c(nrow(raw), sum(consent), sum(a1 & consent),
                sum(a2 & consent), sum(a3 & consent),
                sum(consent & a1 & a2 & a3))
    )
  )
}

quality_control <- function(raw) {
  blanks <- sum(vapply(raw, function(x) {
    sum(trimws(as.character(x)) == '', na.rm = TRUE)
  }, numeric(1)))
  data.frame(
    Respondents = nrow(raw), Columns = ncol(raw),
    Missing = sum(is.na(raw)), Blank_text = blanks,
    Duplicate_rows = sum(duplicated(raw)),
    Duplicate_timestamps = sum(duplicated(raw[[1]]))
  )
}

score_questionnaire <- function(raw) {
  source_names <- names(raw)[14:51]
  item_ids <- unlist(CONSTRUCTS, use.names = FALSE)
  source_items <- raw[14:51]
  numeric_items <- lapply(source_items, function(x) {
    response <- trimws(as.character(x))
    # Exact string mapping: unexpected values become NA and trigger error.
    unname(as.numeric(LIKERT[response]))
  })
  items <- as.data.frame(numeric_items, check.names = FALSE)
  names(items) <- item_ids
  if (anyNA(items)) {
    bad <- which(is.na(as.matrix(items)), arr.ind = TRUE)
    example <- head(bad, 8)
    stop(paste0('Unmapped or missing Likert responses. Example item rows: ',
                paste(paste(example[, 1], example[, 2], sep = ':'), collapse = ', ')))
  }
  if (!all(unlist(items, use.names = FALSE) %in% 1:5)) {
    stop('Likert responses must be integers from 1 to 5.')
  }
  scores <- as.data.frame(lapply(CONSTRUCTS, function(ids) {
    rowMeans(items[ids], na.rm = FALSE)
  }), check.names = FALSE)
  dictionary <- data.frame(
    Item = item_ids,
    Construct = rep(names(CONSTRUCTS), lengths(CONSTRUCTS)),
    Original_Column = 14:51,
    Original_Question = source_names,
    stringsAsFactors = FALSE
  )
  list(items = items, scores = scores, dictionary = dictionary)
}

prepare_analysis <- function(path, mode = 'demo') {
  raw <- read_questionnaire(path)
  screen <- screen_questionnaire(raw)
  scored <- score_questionnaire(raw)
  samples <- list(
    'All respondents' = scored$scores[screen$consenting, , drop = FALSE],
    'Current FI' = scored$scores[screen$fi, , drop = FALSE],
    'Strictly eligible' = scored$scores[screen$strict, , drop = FALSE]
  )
  sizes <- vapply(samples, nrow, integer(1))
  if (mode == 'original' && !identical(unname(sizes), c(33L, 23L, 20L))) {
    stop(sprintf('Original data screening expected 33 / 23 / 20; got %s.',
                 paste(sizes, collapse = ' / ')))
  }
  if (any(sizes < 8L)) stop('A screening subset is too small for this workflow.')
  list(
    source = raw, screen = screen, items = scored$items,
    full_scores = scored$scores, dictionary = scored$dictionary,
    samples = samples, quality = quality_control(raw),
    sizes = sizes
  )
}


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


# 04_publication_figures.R -----------------------------------------------
# ggplot2 figures: labels use the substantive construct names, and all
# figures are written as 300 dpi PNGs plus editable vector PDFs.
# The figures use the ORIGINAL selected sample when run with --mode=original.
# Do not publicly commit row-level plots without checking study consent.

plot_theme <- function() {
  ggplot2::theme_minimal(base_size = 12, base_family = 'sans') +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = 'bold', size = 16,
                                        colour = '#102C43', margin = ggplot2::margin(b = 6)),
      plot.subtitle = ggplot2::element_text(colour = '#475569', size = 10),
      plot.caption = ggplot2::element_text(colour = '#64748B', size = 9),
      strip.text = ggplot2::element_text(face = 'bold', colour = '#102C43'),
      strip.background = ggplot2::element_rect(fill = '#EFF6F7', colour = NA),
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_line(colour = '#E5EAF0', linewidth = .25),
      axis.title = ggplot2::element_text(colour = '#334155'),
      legend.position = 'bottom',
      plot.margin = ggplot2::margin(15, 20, 15, 15)
    )
}

write_plot <- function(plot, name, out_dir, width = 10, height = 6) {
  dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
  ggplot2::ggsave(file.path(out_dir, paste0(name, '.png')), plot = plot,
                  width = width, height = height, units = 'in', dpi = 300,
                  bg = 'white', limitsize = FALSE)
  # PDF is ideal for editing in vector software or adding to manuscripts.
  ggplot2::ggsave(file.path(out_dir, paste0(name, '.pdf')), plot = plot,
                  width = width, height = height, units = 'in',
                  device = grDevices::pdf, bg = 'white', limitsize = FALSE)
}

fig01_construct_distributions <- function(scores, out_dir) {
  long <- do.call(rbind, lapply(names(CONSTRUCTS), function(name) {
    data.frame(Construct = name, Score = scores[[name]])
  }))
  means <- data.frame(Construct = names(CONSTRUCTS),
                      Mean = vapply(scores[names(CONSTRUCTS)], mean, numeric(1)))
  g <- ggplot2::ggplot(long, ggplot2::aes(x = Score)) +
    ggplot2::geom_histogram(binwidth = .25, boundary = 1,
                            fill = '#9ED6D6', colour = '#FFFFFF') +
    ggplot2::geom_vline(data = means, ggplot2::aes(xintercept = Mean),
                        colour = '#E09E39', linewidth = 1, linetype = 'dashed') +
    ggplot2::facet_wrap(~ Construct, ncol = 3, scales = 'free_y') +
    ggplot2::scale_x_continuous(limits = c(1, 5), breaks = 1:5) +
    ggplot2::labs(title = 'Distribution of six governance constructs',
                  subtitle = 'Composite mean scores on a five-point Likert scale',
                  x = 'Composite score (1 to 5)', y = 'Respondents',
                  caption = 'Gold dashed lines = construct means; descriptive, not causal.') +
    plot_theme()
  write_plot(g, '01_construct_distributions', out_dir, 12, 7)
}

fig02_correlations <- function(correlations, out_dir) {
  z <- correlations$long
  z$Construct_X <- factor(z$Construct_X, levels = names(CONSTRUCTS))
  z$Construct_Y <- factor(z$Construct_Y, levels = rev(names(CONSTRUCTS)))
  g <- ggplot2::ggplot(z, ggplot2::aes(Construct_X, Construct_Y, fill = Correlation)) +
    ggplot2::geom_tile(colour = 'white', linewidth = 1) +
    ggplot2::geom_text(ggplot2::aes(label = sprintf('%.2f', Correlation)),
                       colour = '#102C43', size = 3.2) +
    ggplot2::facet_wrap(~ Method, ncol = 2) +
    ggplot2::scale_fill_gradient2(low = '#C87575', mid = '#FAFAFA',
                                   high = '#168D91', midpoint = 0, limits = c(-1, 1)) +
    ggplot2::coord_equal() +
    ggplot2::labs(title = 'Pearson and Spearman correlations',
                  subtitle = 'Six composite measures; n = selected analytical sample',
                  x = NULL, y = NULL, fill = 'Correlation',
                  caption = 'Associations do not establish causal direction.') +
    plot_theme() +
    ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 45, hjust = 1))
  write_plot(g, '02_correlation_matrices', out_dir, 12, 7)
}

fig03_agency_scatter <- function(scores, out_dir) {
  pairs <- list(c('IA', 'PAC'), c('PAC', 'AC'), c('IA', 'AC'))
  dat <- do.call(rbind, lapply(pairs, function(xy) {
    data.frame(X = scores[[xy[1]]], Y = scores[[xy[2]]],
               Panel = paste(CONSTRUCT_LABELS[[xy[1]]], 'vs',
                             CONSTRUCT_LABELS[[xy[2]]]))
  }))
  g <- ggplot2::ggplot(dat, ggplot2::aes(X, Y)) +
    ggplot2::geom_point(size = 2.5, alpha = .75, colour = '#168D91',
                        position = ggplot2::position_jitter(width = .025, height = .025, seed = 20260929L)) +
    ggplot2::geom_smooth(method = 'lm', formula = y ~ x, se = TRUE,
                         colour = '#102C43', fill = '#B6DEE0', linewidth = 1) +
    ggplot2::facet_wrap(~ Panel, nrow = 1) +
    ggplot2::scale_x_continuous(limits = c(1, 5), breaks = 1:5) +
    ggplot2::scale_y_continuous(limits = c(1, 5), breaks = 1:5) +
    ggplot2::labs(title = 'Agency-problem associations',
                  subtitle = 'Observed scores and conventional OLS fitted lines',
                  x = 'Predictor composite score', y = 'Outcome composite score',
                  caption = 'Points are lightly jittered for visibility; regression lines use unjittered observations.') +
    plot_theme()
  write_plot(g, '03_agency_pathway_scatter', out_dir, 14, 5.3)
}

fig04_governance_scatter <- function(scores, out_dir) {
  pairs <- list(c('IAE', 'IA'), c('IAE', 'MA'),
                c('BI', 'IAE'), c('BI', 'MA'))
  dat <- do.call(rbind, lapply(pairs, function(xy) {
    data.frame(X = scores[[xy[1]]], Y = scores[[xy[2]]],
               Panel = paste(xy[1], 'vs', xy[2]))
  }))
  g <- ggplot2::ggplot(dat, ggplot2::aes(X, Y)) +
    ggplot2::geom_point(size = 2.5, alpha = .7, colour = '#168D91',
                        position = ggplot2::position_jitter(width = .02, height = .02, seed = 20260929L)) +
    ggplot2::geom_smooth(method = 'lm', formula = y ~ x, se = TRUE,
                         colour = '#102C43', fill = '#CDEAEA') +
    ggplot2::facet_wrap(~ Panel, ncol = 2) +
    ggplot2::scale_x_continuous(limits = c(1, 5), breaks = 1:5) +
    ggplot2::scale_y_continuous(limits = c(1, 5), breaks = 1:5) +
    ggplot2::labs(title = 'Governance association models',
                  subtitle = 'EH4-EH7: score relationships and uncertainty bands',
                  x = 'Predictor score', y = 'Outcome score',
                  caption = 'IAE: internal audit effectiveness; BI: board independence; MA: accountability.') +
    plot_theme()
  write_plot(g, '04_governance_scatter', out_dir, 12, 8)
}

fig05_ols_coefficients <- function(coefficients, out_dir) {
  z <- coefficients[coefficients$Model %in% names(MODEL_SPECS) &
                      coefficients$Term != '(Intercept)', , drop = FALSE]
  z$Model <- factor(z$Model, levels = rev(names(MODEL_SPECS)))
  g <- ggplot2::ggplot(z, ggplot2::aes(B, Model)) +
    ggplot2::geom_vline(xintercept = 0, linetype = 'dashed',
                        colour = '#BC5555', linewidth = .7) +
    ggplot2::geom_segment(ggplot2::aes(x = OLS_CI_low, xend = OLS_CI_high,
                                       yend = Model), linewidth = 1.2,
                          colour = '#648EA5') +
    ggplot2::geom_point(size = 3.3, colour = '#168D91') +
    ggplot2::labs(title = 'Primary regression coefficients',
                  subtitle = 'Unstandardized B estimates and conventional 95% confidence intervals',
                  x = 'Coefficient (Likert score units)', y = 'Empirical hypothesis',
                  caption = 'EH3 is evaluated separately using bootstrap mediation.') +
    plot_theme()
  write_plot(g, '05_primary_coefficient_forest', out_dir, 10, 5.6)
}

fig06_bootstrap <- function(boot_results, out_dir) {
  drawn <- do.call(rbind, lapply(names(boot_results), function(name) {
    data.frame(Sample = name, Indirect = boot_results[[name]]$draws)
  }))
  stats <- do.call(rbind, lapply(names(boot_results), function(name) {
    d <- boot_results[[name]]$summary
    data.frame(Sample = name, B = d$Indirect_ab,
               Low = d$CI_low, High = d$CI_high)
  }))
  g <- ggplot2::ggplot(drawn, ggplot2::aes(Indirect)) +
    ggplot2::geom_histogram(bins = 45, colour = 'white', fill = '#A6D7DC') +
    ggplot2::geom_vline(xintercept = 0, colour = '#C05D55',
                        linewidth = 1, linetype = 'dashed') +
    ggplot2::geom_vline(data = stats, ggplot2::aes(xintercept = B),
                        colour = '#168D91', linewidth = 1.1) +
    ggplot2::geom_vline(data = stats, ggplot2::aes(xintercept = Low),
                        colour = '#7C65B6', linewidth = .9, linetype = 'dotdash') +
    ggplot2::geom_vline(data = stats, ggplot2::aes(xintercept = High),
                        colour = '#7C65B6', linewidth = .9, linetype = 'dotdash') +
    ggplot2::facet_wrap(~ Sample, ncol = 1, scales = 'free_y') +
    ggplot2::labs(title = 'Indirect-association bootstrap distributions',
                  subtitle = sprintf('%s respondent-level resamples per sample; percentile 95%% intervals',
                                      format(boot_results[[1]]$summary$B_requested, big.mark = ',')),
                  x = 'Indirect association a × b', y = 'Bootstrap count',
                  caption = 'Green: observed estimate. Purple: 95% endpoints. Red: zero. No causal mediation claim.') +
    plot_theme()
  write_plot(g, '06_bootstrap_distributions', out_dir, 10, 9)
}

fig07_eligibility <- function(eligibility, out_dir) {
  z <- eligibility
  z$Sample <- factor(z$Sample,
                     levels = c('Strictly eligible', 'Current FI', 'All respondents'))
  g <- ggplot2::ggplot(z, ggplot2::aes(x = B, y = Sample)) +
    ggplot2::geom_vline(xintercept = 0, linetype = 'dashed',
                        colour = '#C05D55') +
    ggplot2::geom_segment(ggplot2::aes(x = CI_low, xend = CI_high,
                                       yend = Sample), linewidth = 1.2,
                          colour = '#648EA5') +
    ggplot2::geom_point(size = 2.8, colour = '#168D91') +
    ggplot2::facet_wrap(~ Hypothesis, ncol = 3, scales = 'free_x') +
    ggplot2::labs(title = 'Eligibility sensitivity of regression slopes',
                  subtitle = paste(sprintf('%s: n=%s',
                                       names(tapply(z$N, z$Sample, unique)),
                                       unlist(tapply(z$N, z$Sample, unique))),
                                    collapse = ' / '),
                  x = 'Unstandardized coefficient B and 95% OLS CI', y = NULL,
                  caption = 'Samples are nested, not independent experiments.') +
    plot_theme()
  write_plot(g, '07_eligibility_sensitivity', out_dir, 14, 7.5)
}

fig08_hc3_comparison <- function(models, hc3, out_dir) {
  keys <- c('EH5', 'EH6', 'EH7')
  ols <- do.call(rbind, lapply(keys, function(key) {
    m <- models[[key]]
    term <- names(coef(m))[2]
    ci <- stats::confint(m)[term, ]
    data.frame(Model = key, Method = 'Conventional OLS',
               Estimate = unname(coef(m)[[term]]),
               Low = ci[1], High = ci[2])
  }))
  zz <- hc3[hc3$Model %in% keys & hc3$Term != '(Intercept)', ]
  robust <- data.frame(Model = zz$Model, Method = 'HC3 (normal reference)',
                       Estimate = zz$B, Low = zz$HC3_CI_low,
                       High = zz$HC3_CI_high)
  z <- rbind(ols, robust)
  g <- ggplot2::ggplot(z, ggplot2::aes(x = Estimate, y = Method,
                                       colour = Method)) +
    ggplot2::geom_vline(xintercept = 0, linetype = 'dashed',
                        colour = '#BC5555') +
    ggplot2::geom_segment(ggplot2::aes(x = Low, xend = High, yend = Method),
                          linewidth = 1.2) +
    ggplot2::geom_point(size = 3.2) +
    ggplot2::facet_wrap(~ Model, ncol = 3, scales = 'free_x') +
    ggplot2::scale_colour_manual(values = c('Conventional OLS' = '#168D91',
                                             'HC3 (normal reference)' = '#7C65B6')) +
    ggplot2::labs(title = 'How HC3 changes regression uncertainty',
                  subtitle = 'Same coefficient estimates; different standard errors and intervals',
                  x = 'Coefficient B and 95% confidence interval', y = NULL,
                  caption = 'OLS and HC3 intervals use different variance assumptions; compare whether each interval crosses zero.') +
    plot_theme() + ggplot2::theme(legend.position = 'none')
  write_plot(g, '08_ols_vs_hc3_uncertainty', out_dir, 13, 4.8)
}

fig09_moderation_slopes <- function(scores, model, out_dir) {
  m_iae <- mean(scores$IAE)
  m_bi <- mean(scores$BI)
  s_bi <- stats::sd(scores$BI)
  lev <- c('BI: mean - 1 SD', 'BI: mean', 'BI: mean + 1 SD')
  shifts <- c(-s_bi, 0, s_bi)
  predictions <- do.call(rbind, lapply(seq_along(shifts), function(i) {
    x <- seq(min(scores$IAE), max(scores$IAE), length.out = 80)
    bc <- rep(shifts[i], length(x))
    new <- data.frame(IAE_c = x - m_iae, BI_c = bc,
                      IAE_BI = (x - m_iae) * bc)
    data.frame(IAE = x, Predicted_MA = as.vector(stats::predict(model, new)),
               Condition = lev[i])
  }))
  g <- ggplot2::ggplot(predictions,
                       ggplot2::aes(IAE, Predicted_MA, colour = Condition)) +
    ggplot2::geom_line(linewidth = 1.3) +
    ggplot2::scale_colour_manual(values = c('#7C65B6', '#168D91', '#E09E39')) +
    ggplot2::labs(title = 'EH8: fitted moderation slopes',
                  subtitle = sprintf('Predicted accountability at three BI levels; interaction p = %.3f',
                                      summary(model)$coefficients['IAE_BI', 4]),
                  x = 'Internal Audit Effectiveness',
                  y = 'Predicted Managerial Accountability',
                  colour = 'Board independence',
                  caption = 'Different-looking fitted lines are not evidence of significant moderation.') +
    plot_theme()
  write_plot(g, '09_moderation_slopes', out_dir, 10, 6)
}

fig10_influence <- function(diag, out_dir) {
  n <- nrow(diag)
  cut_c <- 4 / n
  cut_h <- 2 * 2 / n
  g <- ggplot2::ggplot(diag, ggplot2::aes(x = Leverage, y = Cooks_D)) +
    ggplot2::geom_hline(yintercept = cut_c, linetype = 'dashed',
                        colour = '#C05D55') +
    ggplot2::geom_vline(xintercept = cut_h, linetype = 'dashed',
                        colour = '#E09E39') +
    ggplot2::geom_point(colour = '#168D91', size = 3, alpha = .8) +
    ggplot2::geom_text(data = diag[order(-diag$Cooks_D)[1:min(5, n)], ],
                       ggplot2::aes(label = Respondent_row),
                       vjust = -1, check_overlap = TRUE, size = 3) +
    ggplot2::labs(title = 'EH5: leverage and influential observations',
                  subtitle = sprintf('Cook\'s D screen 4/n = %.3f; leverage screen 4/n = %.3f',
                                     cut_c, cut_h),
                  x = 'Leverage', y = "Cook's distance",
                  caption = 'Numbers are input-row indexes for PRIVATE diagnosis only; never identify respondents.') +
    plot_theme()
  write_plot(g, '10_eh5_influence_diagnostics', out_dir, 10, 6)
}

fig11_screening <- function(screen, out_dir) {
  z <- screen$counts
  z <- z[z$Screen != 'All responses', ]
  z$Screen <- factor(z$Screen, levels = rev(z$Screen))
  g <- ggplot2::ggplot(z, ggplot2::aes(Count, Screen)) +
    ggplot2::geom_col(fill = '#168D91', width = .63) +
    ggplot2::geom_text(ggplot2::aes(label = Count), hjust = -.3,
                       colour = '#102C43', fontface = 'bold') +
    ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = c(0, .13))) +
    ggplot2::labs(title = 'Questionnaire consent and screening',
                  subtitle = 'Eligibility is central to interpreting the target population',
                  x = 'Number of respondents', y = NULL,
                  caption = 'Screening totals for A1, A2, A3 need not be mutually exclusive.') +
    plot_theme()
  write_plot(g, '11_screening_flow', out_dir, 11, 5.8)
}

make_all_figures <- function(scores, screen, correlations, coefficients,
                             models, hc3, bootstrap_results,
                             eligibility, diagnostics, out_dir) {
  if (!requireNamespace('ggplot2', quietly = TRUE)) {
    stop('Plots require ggplot2. Install once with install.packages("ggplot2").')
  }
  fig01_construct_distributions(scores, out_dir)
  fig02_correlations(correlations, out_dir)
  fig03_agency_scatter(scores, out_dir)
  fig04_governance_scatter(scores, out_dir)
  fig05_ols_coefficients(coefficients, out_dir)
  fig06_bootstrap(bootstrap_results, out_dir)
  fig07_eligibility(eligibility, out_dir)
  fig08_hc3_comparison(models, hc3, out_dir)
  fig09_moderation_slopes(scores, models$EH8, out_dir)
  fig10_influence(diagnostics, out_dir)
  fig11_screening(screen, out_dir)
}


# 05_validation.R ---------------------------------------------------------
# Automated checks compare key outputs with reported numerical targets.
# Publication targets are approximate (rounding and RNG differences matter).
# Only apply these fixed targets to the original n=33 questionnaire dataset.

validate_original <- function(prep, stats, models, bootstrap_results, hc3,
                              eligibility, out_path) {
  test <- function(label, observed, expected, tol) {
    data.frame(Check = label, Observed = observed, Expected = expected,
               Tolerance = tol,
               Pass = is.finite(observed) && abs(observed - expected) <= tol)
  }
  scores <- prep$samples[['All respondents']]
  checks <- list(
    test('Original N', nrow(scores), 33, 0),
    test('Current FI N', nrow(prep$samples[['Current FI']]), 23, 0),
    test('Strict eligibility N', nrow(prep$samples[['Strictly eligible']]), 20, 0),
    test('Mean IAE', mean(scores$IAE), 4.090909, 1e-4),
    test('Mean PAC', mean(scores$PAC), 2.965368, 1e-4),
    test('Cronbach alpha IA', stats$reliability$Alpha[stats$reliability$Construct == 'IA'],
         .8967101, 1e-4),
    test('EH1 B', coef(models$EH1)[['IA']], .7804535, 1e-4),
    test('EH2 B', coef(models$EH2)[['PAC']], .5923882, 1e-4),
    test('EH4 B', coef(models$EH4)[['IAE']], -.0084537, 1e-4),
    test('EH5 B', coef(models$EH5)[['IAE']], .293460, 1e-4),
    test('EH6 B', coef(models$EH6)[['BI']], .436819, 1e-4),
    test('EH7 B', coef(models$EH7)[['BI']], .492114, 1e-4),
    test('EH8 interaction B', coef(models$EH8)[['IAE_BI']], .072873, 1e-4),
    test('Mediation indirect', bootstrap_results[['All respondents']]$summary$Indirect_ab,
         .310226, 1e-4),
    test('EH5 HC3 SE', hc3$HC3_SE[hc3$Model == 'EH5' & hc3$Term == 'IAE'],
         .2510072, 1e-4),
    test('FI EH5 B', eligibility$B[eligibility$Sample == 'Current FI' &
                                      eligibility$Hypothesis == 'EH5'], .227782, 1e-4),
    test('Strict EH5 B', eligibility$B[eligibility$Sample == 'Strictly eligible' &
                                          eligibility$Hypothesis == 'EH5'], .208008, 1e-4)
  )
  tab <- do.call(rbind, checks)
  utils::write.csv(tab, out_path, row.names = FALSE)
  if (!all(tab$Pass)) {
    failed <- tab$Check[!tab$Pass]
    stop(
      paste0('Original-data numerical validation FAILED: ',
             paste(failed, collapse = '; '),
             '. See ', normalizePath(out_path, winslash = '/', mustWork = FALSE)),
      call. = FALSE
    )
  }
  tab
}


# MAIN SCRIPT AND FILE EXPORTS
#!/usr/bin/env Rscript
# ========================================================================
# AGENCY THEORY STUDY: REPRODUCTION IN R
# Author of published study: Ebuka Emmanuel Ajaegbu (2026)
# DOI: https://doi.org/10.38124/ijisrt/26sep1387
#
# Example (SYNTHETIC data; useful only to test the pipeline):
#   Rscript run_all.R --mode=demo --B=1000
#
# Exact empirical reproduction (requires PRIVATE original questionnaire CSV):
#   Rscript run_all.R --mode=original \
#     --input=data/private/Agency_Theory_33_Responses.csv --B=10000
#
# Required third-party package: ggplot2 (plots only). All core analysis,
# HC3, bootstrap and tests are implemented using base R / recommended stats.
# PUBLICATION WARNING: original row-level data and private outputs excluded.
# ========================================================================

args <- commandArgs(trailingOnly = TRUE)
get_option <- function(key, default) {
  v <- grep(paste0('^', key, '='), args, value = TRUE)
  if (!length(v)) return(default)
  sub(paste0('^', key, '='), '', v[length(v)])
}

mode <- get_option('--mode', 'demo')
if (!mode %in% c('demo', 'original')) {
  stop('--mode must equal demo or original', call. = FALSE)
}

input <- get_option(
  '--input',
  if (mode == 'demo') 'data/demo/synthetic_responses_60.csv'
  else 'data/private/Agency_Theory_33_Responses.csv'
)
B <- as.integer(get_option('--B', if (mode == 'demo') '1000' else '10000'))
if (is.na(B) || B < 100L) stop('--B must be an integer of at least 100.')

# Locate the project from this script's location rather than assuming getwd().
# This supports RStudio's "Source" button, source(file.choose()), and Rscript.
find_agency_project_root <- function() {
  script_files <- unlist(lapply(sys.frames(), function(frame) {
    if (is.null(frame$ofile)) character(0) else as.character(frame$ofile)
  }), use.names = FALSE)
  command_files <- sub('^--file=', '',
                       grep('^--file=', commandArgs(trailingOnly = FALSE), value = TRUE))
  candidates <- unique(c(rev(script_files), command_files))
  for (file in candidates) {
    if (!nzchar(file)) next
    loc <- normalizePath(file, winslash = '/', mustWork = FALSE)
    folder <- dirname(loc)
    if (file.exists(file.path(folder, 'data', 'demo', 'synthetic_responses_60.csv'))) {
      return(folder)
    }
  }
  if (file.exists(file.path(getwd(), 'data', 'demo', 'synthetic_responses_60.csv'))) {
    return(normalizePath(getwd(), winslash = '/', mustWork = TRUE))
  }
  stop(paste0(
    'PROJECT FOLDER NOT FOUND. Extract the entire GitHub-ready ZIP first. ',
    'In RStudio, open START_HERE.R inside the extracted ',
    'agency-theory-r-reproducibility folder and click Source. ',
    'Do not paste the complete script into the Console: the ',
    'demo CSV is a separate file supplied inside the ZIP.'
  ), call. = FALSE)
}

root <- find_agency_project_root()
setwd(root)
# All functions are defined above in this standalone file.
if (mode == 'original' && B != 10000L) {
  warning('Publication used 10,000 bootstrap resamples; output is a sensitivity run.')
}

output <- file.path(root, 'outputs', mode)
table_dir <- file.path(output, 'tables')
figure_dir <- file.path(output, 'figures')
dir.create(table_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(figure_dir, showWarnings = FALSE, recursive = TRUE)
write_table <- function(x, name) {
  utils::write.csv(x, file.path(table_dir, paste0(name, '.csv')), row.names = FALSE)
}

message('=== Agency Theory reproducibility project ===')
message('MODE: ', toupper(mode), ' | input: ', input, ' | bootstrap B: ', B)
if (mode == 'demo') {
  message('WARNING: This is SYNTHETIC DEMONSTRATION data, not published research!')
}

if (!file.exists(input)) {
  stop(paste0('Input CSV does not exist: ', input, '\n',
              'If using demo mode, extract the FULL ZIP and use START_HERE.R.\n',
              'For original mode, place the approved CSV at data/private/ or pass --input.'),
       call. = FALSE)
}
prep <- prepare_analysis(input, mode = mode)
scores <- prep$samples[['All respondents']]
if (!all(names(CONSTRUCTS) %in% names(scores))) stop('Scores missing.')
if (nrow(scores) > 5000) stop('Shapiro-Wilk requires <= 5000 observations.')

message('Preparing descriptions, reliability and correlations ...')
stat <- summarise_constructs(scores,
  prep$items[prep$screen$consenting, , drop = FALSE])
corr <- correlation_tables(scores)
fits <- fit_primary_models(scores)
coefs <- extract_coefficient_table(fits, scores)
moderation <- summarise_moderation(fits)
joint <- summarise_joint(fits)
overlap <- measurement_overlap(
  prep$items[prep$screen$consenting, , drop = FALSE], scores)
vif <- joint_governance_vif(scores)
hc3 <- compute_hc3_models(fits)
diag <- influence_diagnostics(fits$EH5)
bp <- breusch_pagan(fits$EH5)
loo <- leave_one_out_EH5(scores)
elig <- eligibility_regression_table(prep$samples)

message('Running respondent-level mediation bootstrap for each sample ...')
boot <- lapply(prep$samples, bootstrap_mediation, B = B, seed = 20260929L)
boot_summary <- do.call(rbind, lapply(names(boot), function(name) {
  z <- boot[[name]]$summary
  z$Sample <- name
  z
}))
rownames(boot_summary) <- NULL

# Save ONLY within git-ignored outputs/; publishing requires privacy review.
write_table(prep$quality, '01_data_quality')
write_table(prep$screen$counts, '02_screening_counts')
# Aggregate professional-profile frequencies (eight background variables).
profile <- do.call(rbind, lapply(6:13, function(j) {
  tab <- table(prep$source[prep$screen$consenting, j], useNA = 'ifany')
  data.frame(Question = names(prep$source)[j], Category = names(tab),
             Count = as.integer(tab), row.names = NULL)
}))
write_table(profile, '02b_respondent_profile')
write_table(stat$descriptive, '03_descriptive_stats')
write_table(stat$reliability, '04_cronbach_alpha')
write_table(corr$long, '05_correlations_long')
write_table(coefs, '06_regression_coefficients')
write_table(moderation, '07_moderation')
write_table(joint, '08_joint_governance')
write_table(overlap$table, '08a_reduced_BIcore_models')
write_table(data.frame(BIcore_Alpha = overlap$BIcore_alpha),
            '08b_reduced_BIcore_reliability')
write_table(vif, '08c_joint_governance_VIF')
write_table(hc3, '09_hc3_robust_inference')
write_table(bp, '10_breusch_pagan_EH5')
write_table(diag, '11_private_influence_diagnostics')
write_table(loo, '12_leave_one_out_EH5')
write_table(elig, '13_eligibility_regressions')
write_table(boot_summary, '14_mediation_bootstrap')

if (mode == 'original') {
  checks <- validate_original(prep, stat, fits, boot, hc3, elig,
                             file.path(table_dir, '15_validation_checks.csv'))
  message('Deterministic checks passed: ', sum(checks$Pass), '/', nrow(checks))
}

message('Generating publication-quality figures ...')
make_all_figures(scores, prep$screen, corr, coefs, fits, hc3,
                 boot, elig, diag, figure_dir)

# Save a simple text log with versions and execution metadata.
sink(file.path(output, 'SESSION_INFO.txt'))
cat('Agency Theory R reproducibility project\n')
cat('Mode:', mode, '\nInput file:', input, '\nB:', B,
    '\nRNG seed per sample: 20260929\n\n')
print(utils::sessionInfo())
sink()

message('Done. Tables: ', table_dir)
message('Done. 300 dpi PNG and vector PDF figures: ', figure_dir)
message('IMPORTANT: outputs/ and data/private/ are excluded by .gitignore.')
