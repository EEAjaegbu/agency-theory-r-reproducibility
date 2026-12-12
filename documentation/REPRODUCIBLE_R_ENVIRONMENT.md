# Reproducing the R software environment

This document describes the **v1.0.1** maintenance code already merged into `main`, not yet published as a tagged release. The latest tagged public release remains [v1.0.0](https://github.com/EEAjaegbu/agency-theory-r-reproducibility/releases/tag/v1.0.0). It describes a genuine `renv.lock` generated inside a clean GitHub Actions R environment, not an estimated or manually fabricated lockfile.

## Recorded software

- R: **4.6.2**
- `ggplot2`: **4.0.5**
- `renv`: **1.3.1**
- The dependency snapshot contains **33 package records** from the CI R environment.

The full list of versions, sources and dependencies is in [`renv.lock`](../renv.lock). The lockfile is generated from the open, synthetic-code environment and **contains no questionnaire data**.

## How to restore

1. Download or clone the **entire repository** into a new folder.
2. Install a suitable R installation (R 4.6.2 was used for the snapshot).
3. Open the folder in RStudio, or start R from the repository root.
4. If `renv` does not automatically bootstrap, install it using `install.packages("renv")`.
5. Restore the recorded package set:

   ```r
   renv::restore(prompt = FALSE)
   renv::status()
   ```

6. Run the public demonstration:

   ```r
   source("START_HERE.R")
   ```

   Or use the terminal: `Rscript run_all.R --mode=demo --B=1000`.

A dependency lockfile helps reproduce package versions; it does **not** install or pin the R interpreter itself, and availability of historical packages can vary by operating system.

## Verify the exact original-data analysis privately

Researchers with a lawfully authorised copy of the source questionnaire should store it **off GitHub** at `data/private/Agency_Theory_33_Responses.csv` and, from the repository root, run:

```bash
Rscript run_all.R --mode=original --input=data/private/Agency_Theory_33_Responses.csv --B=10000
```

Review `outputs/original/tables/15_validation_checks.csv`; all 17 checks should pass. Verify the expected 33/23/20 samples and 10,000 bootstrap draws in each sample. The published sample is not available in this repository.

**Never commit the original data, private results ZIP, individual-level outputs, R workspace files or personal filesystem paths.** The repository `.gitignore` is a preventive measure, not a substitute for a data disclosure-risk review.

## CI testing and maintenance

The GitHub Actions workflow uses [`setup-renv@v2`](https://github.com/r-lib/actions/tree/v2-branch/setup-renv) when a lockfile is available. For every dependency change, regenerate and review the lockfile in a clean environment, rerun the synthetic CI tests, and document any numerical differences. Keep historic release tags immutable.
