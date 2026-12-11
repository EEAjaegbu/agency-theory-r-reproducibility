#!/usr/bin/env Rscript
# Run from project root: Rscript tests/smoke_test.R
# Tests the synthetic schema and key mathematical identities, no private data.
source('R/01_data_preparation.R')
source('R/02_descriptives_models.R')
source('R/03_bootstrap_robustness.R')

p <- prepare_analysis('data/demo/synthetic_responses_60.csv', mode = 'demo')
stopifnot(ncol(p$source) == 51L, nrow(p$source) == 60L)
stopifnot(ncol(p$items) == 38L)
stopifnot(ncol(p$full_scores) == 6L)
stopifnot(all(as.matrix(p$items) >= 1 & as.matrix(p$items) <= 5))
stopifnot(all(as.matrix(p$full_scores) >= 1 & as.matrix(p$full_scores) <= 5))

sc <- p$samples[['All respondents']]
fit <- fit_primary_models(sc)
indirect <- coef(fit$EH1)[['IA']] * coef(fit$Mediation_Joint)[['PAC']]
stopifnot(abs(coef(fit$Total_IA_AC)[['IA']] -
              coef(fit$Mediation_Joint)[['IA']] - indirect) < 1e-9)

hc3 <- hc3_table(fit$EH5)
stopifnot(abs(hc3$B[hc3$Term == 'IAE'] - coef(fit$EH5)[['IAE']]) < 1e-12)
stopifnot(all(is.finite(hc3$HC3_SE)), all(hc3$HC3_SE > 0))

bt <- bootstrap_mediation(sc, B = 100L, seed = 20260929L)
stopifnot(bt$summary$B_valid > 95L)
stopifnot(bt$summary$CI_low <= bt$summary$CI_high)

elig <- eligibility_regression_table(p$samples)
stopifnot(nrow(elig) == 15L)
cat('PASS: synthetic dataset, coding, scale scores, OLS, mediation identity, HC3,\n')
cat('      respondent-level bootstrap, and 15 eligibility regressions.\n')
cat('IMPORTANT: THIS TEST DOES NOT REPRODUCE THE PUBLISHED NUMERICAL RESULTS.\n')
