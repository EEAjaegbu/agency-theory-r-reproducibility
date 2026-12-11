# Maintaining and releasing the public Agency Theory R repository

**Current repository:** https://github.com/EEAjaegbu/agency-theory-r-reproducibility  
**Status (11 December 2026):** Public GitHub repository with an MIT license, `.gitignore`, a successful synthetic GitHub Actions pipeline, and author-reported 17/17 local original-data numerical validation checks.  
**Purpose:** Maintain the already-public, versioned project, and prepare subsequent maintenance releases; these instructions do **not** create a new repository.

## 1. Update code and documentation on `main`

- Keep the main `README.md`, methods, privacy, license and reproducing-the-analysis instructions consistent.
- Describe code changes and any differences from the published primary models. Do not silently change published results.
- Review source and generated material before committing. In particular, **do not** add `data/private/`, `outputs/original/`, original respondent-level figures, session caches or any private local results ZIP.
- Use an appropriate commit message, for example `Update reproducibility documentation for v1.0.0`.

## 2. Verify before tagging a release

The public GitHub workflow is stored in [`.github/workflows/r-reproducibility-check.yml`](../.github/workflows/r-reproducibility-check.yml). After a commit, confirm that the **latest** run succeeds at [GitHub Actions](https://github.com/EEAjaegbu/agency-theory-r-reproducibility/actions). It installs R and `ggplot2`, executes mathematical smoke tests, runs the 60-record synthetic pipeline and uploads synthetic outputs as a workflow artifact.

For an authorised local empirical check, run the original-data analysis privately with **10,000 bootstrap draws per sample**, verify expected screening counts of **33/23/20**, inspect `15_validation_checks.csv` (or the corresponding numbered table in the standalone local pipeline), and review exported charts. The author ran the original analysis on 11 December 2026 using **R 4.6.2**, and **17/17 selected numerical checks passed**. This is reproducibility evidence from the author's data, not independent public-data replication.

## 3. Review the release contents for privacy

Only release material already approved for public sharing: source code, synthetic demonstration data, codebooks, methodological documentation and disclosure-reviewed aggregate previews. Verify all staged and tracked files and, where applicable, relevant Git history. Check that no private original data, per-response diagnostics, identifiable output images or local file paths are included.

**Do not upload** the author's complete private R results ZIP or original questionnaire CSV as a release asset. GitHub automatically provides source snapshots for a tagged release.

## 4. Create a subsequent GitHub release

1. Go to [New release](https://github.com/EEAjaegbu/agency-theory-r-reproducibility/releases/new).
2. Create the **next unused tag** (for example, `v1.0.1`) from an up-to-date, tested `main` commit. Never move the existing `v1.0.0` tag.
3. Suggested title for maintenance updates: **`v1.0.1 — Reproducibility Hardening and CI Expansion`**.
4. Explain the eight hypotheses, bootstrap, HC3, eligibility sensitivity, the tested synthetic workflow, author-reported original-data validation and the confidential-data restriction.
5. Leave pre-release unchecked if this is the intended stable first version; publish the release.
6. Recheck [Releases](https://github.com/EEAjaegbu/agency-theory-r-reproducibility/releases) and the Actions badge afterward.

Do **not** claim that this tagged software version has its own DOI unless a DOI is actually assigned by an archiving service. The [journal article DOI](https://doi.org/10.38124/ijisrt/26sep1387) is separate.

## 5. Ongoing maintenance

For each substantive update, record any changes to statistical models, resampling schemes, dependencies or interpretation; re-run synthetic automated tests; re-check confidential data exclusions; and preserve access to earlier tagged versions. Consider storing an appropriately reviewed code release on Zenodo if a software DOI is desired, but verify the archive contents before deposit.

## 6. Quick start for readers

In RStudio, beginners can open `START_HERE.R` and click **Source** to run the synthetic demo. A terminal user can execute `Rscript run_all.R --mode=demo --B=1000`. Exact empirical reproduction requires authorised access to the original 51-column questionnaire file. See the main [README](../README.md) for the complete instructions.
