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
