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
needed <- c('R/01_data_preparation.R', 'R/02_descriptives_models.R',
            'R/03_bootstrap_robustness.R', 'R/04_publication_figures.R',
            'R/05_validation.R')
if (!all(file.exists(needed))) {
  stop('Run this script from the repository root directory.')
}
for (f in needed) source(f, local = FALSE)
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
