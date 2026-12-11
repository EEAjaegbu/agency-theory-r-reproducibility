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
