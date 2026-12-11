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
