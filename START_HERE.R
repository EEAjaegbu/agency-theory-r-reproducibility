# ============================================================================
# START HERE -- RSTUDIO ONE-CLICK LAUNCHER
# ============================================================================
# 1. Extract the FULL ZIP; do not copy just the R script out of the project.
# 2. In RStudio: File > Open File > select THIS START_HERE.R.
# 3. Click "Source" at the top right of the code editor (NOT "Run" one line).
# 4. The demonstration uses 60 SYNTHETIC records, NOT the published survey.
# 5. Results are saved to outputs/demo/tables and outputs/demo/figures.
#
# To analyse the original published questionnaire instead, see README.md.
# Never upload the confidential original CSV or outputs/original to GitHub.
# ============================================================================

locate_this_folder <- function() {
  from_source <- unlist(lapply(sys.frames(), function(f) {
    if (is.null(f$ofile)) character(0) else as.character(f$ofile)
  }), use.names = FALSE)
  from_rscript <- sub('^--file=', '',
                      grep('^--file=', commandArgs(trailingOnly = FALSE), value = TRUE))
  candidates <- unique(c(rev(from_source), from_rscript))
  for (f in candidates) {
    path <- normalizePath(f, winslash = '/', mustWork = FALSE)
    if (file.exists(file.path(dirname(path), 'run_all.R'))) return(dirname(path))
  }
  if (file.exists('run_all.R')) return(normalizePath(getwd(), winslash = '/'))
  stop(paste0('Open START_HERE.R from the extracted project folder and ',
              'click Source. The supplied demo CSV must remain alongside it in data/demo/.'),
       call. = FALSE)
}

project_root <- locate_this_folder()
setwd(project_root)
message('Repository found: ', project_root)
message('Demo dataset: ', file.path(project_root, 'data/demo/synthetic_responses_60.csv'))
if (!file.exists(file.path(project_root, 'data/demo/synthetic_responses_60.csv'))) {
  stop('Synthetic demo CSV missing. Re-extract the ZIP, preserving folders.')
}
if (!requireNamespace('ggplot2', quietly = TRUE)) {
  stop(paste('Missing R package ggplot2.',
             'Run install.packages("ggplot2") once in the Console, then click Source again.'),
       call. = FALSE)
}
# Source the complete modular run, with demo mode as the default.
# Do not modify or remove respondent records; this script is for synthetic demos.
source(file.path(project_root, 'run_all.R'), local = FALSE, echo = FALSE)
