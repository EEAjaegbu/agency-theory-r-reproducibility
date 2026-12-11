#!/usr/bin/env Rscript
# PRIVATE AUTHORISED REPRODUCTION HELPER
# This is a local-only launcher: no survey data or results are uploaded.
# In RStudio, open this file and click Source. If no default file exists,
# choose your original questionnaire CSV when prompted.
#
# Terminal alternative:
#   Rscript RUN_PRIVATE_VALIDATION.R "C:/private/path/original.csv"
#
# This executes the PUBLIC run_all.R implementation rather than the
# author's separate personal standalone script.

verify_private_original <- function() {
source_candidates <- unlist(lapply(sys.frames(), function(frame) {
  if (is.null(frame$ofile)) character(0) else as.character(frame$ofile)
}), use.names = FALSE)
arg_file <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
if (length(arg_file)) source_candidates <- c(source_candidates, sub("^--file=", "", arg_file))
root <- NULL
for (p in rev(unique(source_candidates))) {
  d <- dirname(normalizePath(p, winslash = "/", mustWork = FALSE))
  if (file.exists(file.path(d, "run_all.R"))) { root <- d; break }
}
if (is.null(root) && file.exists("run_all.R")) root <- normalizePath(getwd(), winslash = "/")
if (is.null(root)) stop("Open RUN_PRIVATE_VALIDATION.R from the complete repository folder.", call. = FALSE)

args <- commandArgs(trailingOnly = TRUE)
default_csv <- file.path(root, "data", "private", "Agency_Theory_33_Responses.csv")
csv <- if (length(args) && nzchar(args[[1]])) {
  args[[1]]
} else if (file.exists(default_csv)) {
  default_csv
} else if (interactive()) {
  file.choose()
} else {
  stop("Original questionnaire not found. Supply its approved private CSV path.", call. = FALSE)
}
if (!file.exists(csv)) stop("Selected original CSV does not exist.", call. = FALSE)
csv <- normalizePath(csv, winslash = "/", mustWork = TRUE)

rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
if (!file.exists(rscript)) rscript <- Sys.which("Rscript")
if (!nzchar(rscript)) stop("Rscript executable not available.", call. = FALSE)

oldwd <- getwd()
on.exit(setwd(oldwd), add = TRUE)
setwd(root)

cat("Running exact public run_all.R in ORIGINAL mode (10,000 bootstrap draws).\n")
cat("Private questionnaire will remain on this computer.\n")
code <- system2(rscript, args = c(
  shQuote(file.path(root, "run_all.R")),
  "--mode=original",
  shQuote(paste0("--input=", csv)),
  "--B=10000"
), stdout = "", stderr = "")
if (!identical(as.integer(code), 0L)) stop("Original-data pipeline FAILED; review the private local R console output.", call. = FALSE)

p <- file.path(root, "outputs", "original", "tables", "15_validation_checks.csv")
if (!file.exists(p)) stop("The numerical validation CSV was not created.", call. = FALSE)
checks <- utils::read.csv(p, stringsAsFactors = FALSE)
if (!all(c("Check", "Pass") %in% names(checks))) stop("Unexpected validation CSV structure.", call. = FALSE)
if (!nrow(checks) || anyNA(checks$Pass) || !all(checks$Pass)) {
  stop("Private original-data numeric validation did not pass all checks.", call. = FALSE)
}
cat("SUCCESS: ", nrow(checks), "/", nrow(checks), " original numerical validation checks passed.\n", sep = "")
cat("Private results stored in outputs/original/ (excluded from Git).\n")
cat("DO NOT upload original-data outputs, CSV, or diagnostics to GitHub.\n")
}

verify_private_original()
