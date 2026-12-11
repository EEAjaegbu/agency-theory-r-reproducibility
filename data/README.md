# Data policy

`demo/synthetic_responses_60.csv` contains **fabricated data**, not the published study.
The source 33-response data are intentionally absent from this repository.
Keep the original CSV locally in `data/private/` and never commit it.

The original study's ethics section says individual responses were confidential and only aggregate findings were reported. Neither the presence of a dataset in an author's possession nor consent to participate automatically establishes permission to release participant-level responses publicly.

`metadata/` includes item and background-field dictionaries copied from the original questionnaire column headers (no actual answers). The synthetic demo retains the same 51-column format so the code paths can be exercised without the original respondents.

**Data access statement for public repository:**
"The underlying participant-level questionnaire dataset is not included because the study was collected under a confidentiality commitment. The repository provides complete R code, transparent variable definitions, a fully labelled synthetic demonstration dataset, aggregated reference results, and a workflow for authorized researchers to run the analysis locally using an approved copy of the source dataset."
