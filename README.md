# Agency Theory in Nigerian Financial Institutions — R Reproducibility

[![R synthetic reproducibility check](https://github.com/EEAjaegbu/agency-theory-r-reproducibility/actions/workflows/r-reproducibility-check.yml/badge.svg?branch=main)](https://github.com/EEAjaegbu/agency-theory-r-reproducibility/actions/workflows/r-reproducibility-check.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

**Open, documented R code for reproducing and critically examining the statistical analyses in a published study of Agency Theory, internal audit and governance in Nigerian financial institutions.**

**Author:** Ebuka Emmanuel Ajaegbu  
**Published study:** *From Information Asymmetry to Agency Costs: Preliminary Evidence on Internal Audit, Board Independence and Managerial Accountability in Nigerian Financial Institutions*  
**Journal:** *International Journal of Innovative Science and Research Technology*, **11**(9), 2981–3002 (2026)  
**Article DOI:** https://doi.org/10.38124/ijisrt/26sep1387  
**Repository:** https://github.com/EEAjaegbu/agency-theory-r-reproducibility  
**License:** [MIT — original software code](LICENSE)

> [!IMPORTANT]
> **Data privacy and scope:** The original 33-response questionnaire CSV is **not public** because participant-level responses were collected under a confidentiality commitment. This repository provides **synthetic demonstration data**, documented analysis code and aggregate reference outputs. Anyone can execute the synthetic demo; reproducing the article's exact empirical estimates requires *authorised access to the original data*. Observed associations must **not** be interpreted as established causal effects. See [Data availability and privacy](#data-availability-privacy-and-ethical-use).

## Research visualisations

![Contact sheet of aggregate-only Agency Theory R reproducibility figure previews](figures/public-preview/00_preview_contact_sheet.png)

*The preview above presents aggregate-only research graphics and workflow illustrations. When the R pipeline is run, it generates 11 figure sets as 300-dpi PNG and vector PDF. Graphs made from confidential respondent-level data must remain private unless disclosure has been expressly authorised and assessed.*

## Contents

- [What this repository provides](#what-this-repository-provides)
- [Research design and constructs](#research-design-and-constructs)
- [Empirical hypotheses and models](#empirical-hypotheses-and-models)
- [Reproducibility and validation status](#reproducibility-and-validation-status)
- [Reproducible R environment](#reproducible-r-environment)
- [Quick start: synthetic demonstration](#quick-start-synthetic-demonstration)
- [Reproduce with authorised original data](#reproduce-with-authorised-original-data)
- [Analytical procedures](#analytical-procedures)
- [Figures and outputs](#figures-and-outputs)
- [Selected original-study results](#selected-original-study-results)
- [Interpretation and limitations](#interpretation-and-limitations)
- [Repository structure](#repository-structure)
- [Testing and troubleshooting](#testing-and-troubleshooting)
- [Data availability, privacy and ethical use](#data-availability-privacy-and-ethical-use)
- [Citation, licensing and contributions](#citation-licensing-and-contributions)

## What this repository provides

The pipeline starts with the original questionnaire's **51-column layout**, checks consent and screening criteria, recodes **38 five-point Likert items**, calculates six respondent-level mean-composite scores, and reproduces eight empirical hypotheses (**EH1–EH8**). It then performs additional diagnostics and robustness analyses, including subsample comparisons.

Two supported formats are provided:

- **Modular workflow:** [`run_all.R`](run_all.R) plus the five scripts in [`R/`](R/), recommended for researchers who want to examine or adapt individual steps.
- **Single-file workflow:** [`Agency_Theory_Complete_Standalone.R`](Agency_Theory_Complete_Standalone.R), recommended for users who want the complete calculation pipeline in one source file.

Both use the **same substantive sample rules and model definitions**. The repository also supplies a [step-by-step statistical walkthrough](documentation/REPRODUCTION_WALKTHROUGH.md), [questionnaire item codebook](data/metadata/questionnaire_item_codebook.csv), [figure guide](documentation/FIGURE_GUIDE.md), and [methods and limitations](documentation/METHODS_AND_LIMITATIONS.md).

## Research design and constructs

The published research is a **cross-sectional, observational questionnaire study**. Its published analytical sample contains **33 consenting respondents**. The original screening questions allow two nested sensitivity samples:

| Analytical sample | Inclusion criteria | N |
|---|---|---:|
| Published/full sample | Consented responses | **33** |
| Financial-institution sample | Consented **and** currently working in a Nigerian financial institution (A1 = Yes) | **23** |
| Strictly eligible sample | Consented **and** A1, A2 (at least one year of service), and A3 (sufficient governance knowledge) all = Yes | **20** |

These are **nested subsets, not three independent samples**. The difference between the published sample and the strictly eligible subsample is a substantive limitation when interpreting population-specific claims; the full sample is retained as the original primary analysis to preserve reproducibility.

| Construct | Code | Questionnaire items | Composite definition |
|---|---|---:|---|
| Internal Audit Effectiveness | `IAE` | 9 | Mean of `IAE1`–`IAE9` |
| Information Asymmetry | `IA` | 5 | Mean of `IA1`–`IA5` |
| Agency Costs (perceived) | `AC` | 5 | Mean of `AC1`–`AC5` |
| Managerial Accountability | `MA` | 6 | Mean of `MA1`–`MA6` |
| Board Independence | `BI` | 6 | Mean of `BI1`–`BI6` |
| Principal–Agent Conflict | `PAC` | 7 | Mean of `PAC1`–`PAC7` |

Response mapping is `Strongly disagree = 1`, `Disagree = 2`, `Neither agree nor disagree = 3`, `Agree = 4`, `Strongly agree = 5`. The code preserves the original item order, creates unweighted mean composites, does not reverse-score items, and stops if an unexpected or missing Likert value would invalidate complete-case scoring.

## Empirical hypotheses and models

| Hypothesis | R model / estimator | Question examined |
|---|---|---|
| **EH1** | `lm(PAC ~ IA)` | Is information asymmetry associated with principal–agent conflict? |
| **EH2** | `lm(AC ~ PAC)` | Is conflict associated with perceived agency costs? |
| **EH3** | `lm(PAC ~ IA)`, `lm(AC ~ IA + PAC)`, `lm(AC ~ IA)`; indirect association `a × b` | Is there a statistical indirect association via PAC? |
| **EH4** | `lm(IA ~ IAE)` | Is internal audit effectiveness associated with information asymmetry? |
| **EH5** | `lm(MA ~ IAE)` | Is internal audit effectiveness associated with accountability? |
| **EH6** | `lm(IAE ~ BI)` | Is board independence associated with internal audit effectiveness? |
| **EH7** | `lm(MA ~ BI)` | Is board independence associated with accountability? |
| **EH8** | `lm(MA ~ IAE_c + BI_c + IAE_BI)` | Does the fitted IAE–MA slope vary with BI? |

`IAE_c` and `BI_c` are mean-centred scores; `IAE_BI` is their product. EH3 and EH8 address **different** concepts: statistical mediation/indirect association and statistical interaction/moderation, respectively. Neither identifies a causal effect in this design.

## Reproducibility and validation status

| Verification layer | Evidence as of **11 December 2026** | What it establishes |
|---|---|---|
| **Public synthetic-data pipeline** | GitHub Actions completed successfully on the `main` branch ([workflow history](https://github.com/EEAjaegbu/agency-theory-r-reproducibility/actions/workflows/r-reproducibility-check.yml)) | The smoke tests, demo pipeline and graph export execute in GitHub's R environment |
| **Original-data numerical validation** | Author's separate local R reproduction passed **17 of 17** fixed numerical checks | Selected original sample counts, means, model coefficients and robustness quantities match reference values within the stated tolerances |
| **Bootstrap sensitivity** | **10,000 valid draws per sample** in the local original-data run | Original-data percentile intervals were computed for n = 33, 23 and 20 |
| **Local figure export** | **11 figure sets**, each in PNG and PDF, produced by the local R run | Figures were generated; public distribution of original respondent-level graphics remains restricted |
| **Software environment reported by local run** | **R 4.6.2** on Windows 11; **ggplot2 4.0.5** | Records the author's local environment for this verification exercise |

**Important distinction:** GitHub Actions runs a **synthetic smoke test** with **100** bootstrap draws; it does **not** run the original participant data or validate the published bootstrap interval endpoints. The original-data checks were completed separately on the author's computer. Exact independent verification is constrained by the confidential-data access policy, and no claim of independent external replication is made.

## Reproducible R environment

**Version status:** `main` contains the unreleased v1.0.1 maintenance code. The latest tagged public release remains [v1.0.0](https://github.com/EEAjaegbu/agency-theory-r-reproducibility/releases/tag/v1.0.0). Cite the exact tag or commit used; the article DOI is unchanged.

The unreleased v1.0.1 maintenance code already merged into `main` includes a real [`renv.lock`](renv.lock) created on an R 4.6.2 GitHub Actions runner, with `ggplot2` 4.0.5 and recorded dependency versions. To restore the recorded software packages in an R session started from this repository:

```r
install.packages("renv")  # only if the package is not already available
renv::restore(prompt = FALSE)
renv::status()
```

The lockfile pins R **packages**, not the R executable or operating system. The accompanying [software environment guide](documentation/REPRODUCIBLE_R_ENVIRONMENT.md) describes limitations, synthetic testing and private original-data verification.

## Quick start: synthetic demonstration

### Requirements

- [R](https://cran.r-project.org/) (R 4.x); [RStudio Desktop](https://posit.co/download/rstudio-desktop/) is optional.
- `ggplot2` for the figures. Core statistical calculations use base/recommended R packages.
- The **complete repository directory**, not only an individual `.R` file.

### Option A — RStudio: beginner-friendly

1. On GitHub, select **Code → Download ZIP** (or clone the repository) and **extract all folders**.
2. Open [`START_HERE.R`](START_HERE.R) in RStudio from the extracted project directory.
3. Install the plotting dependency once in the R Console:

   ```r
   install.packages("ggplot2")
   ```

4. Click **Source** in RStudio for `START_HERE.R` (rather than pasting the entire script into the Console).
5. Examine generated tables at `outputs/demo/tables/` and figures at `outputs/demo/figures/`.

### Option B — Command line

From a terminal with the repository directory as the working directory:

```bash
git clone https://github.com/EEAjaegbu/agency-theory-r-reproducibility.git
cd agency-theory-r-reproducibility
Rscript -e 'install.packages("ggplot2")'
Rscript run_all.R --mode=demo --B=1000
```

Or run the entire pipeline from a single file:

```bash
Rscript Agency_Theory_Complete_Standalone.R --mode=demo --B=1000
```

The included [`data/demo/synthetic_responses_60.csv`](data/demo/synthetic_responses_60.csv) contains **60 fabricated examples**, not actual participants. Demo outputs show that the code works; **they must not be reported as findings from the published study**.

## Reproduce with authorised original data

Only run this mode if you are the data custodian or have approved access to the original questionnaire responses.

1. Keep the dataset **on your own computer**. Create `data/private/` locally if it does not already exist.
2. Place the original 51-column questionnaire there under the filename `Agency_Theory_33_Responses.csv`. Retain the original column order.
3. From a terminal opened in the repository directory, run:

   ```bash
   Rscript run_all.R --mode=original --input=data/private/Agency_Theory_33_Responses.csv --B=10000
   ```

4. Inspect the results in `outputs/original/tables/`, especially **`15_validation_checks.csv`**. All deterministic checks should pass if the dataset and analysis definitions match the reference.
5. Review `outputs/original/figures/` and `outputs/original/SESSION_INFO.txt` privately.

**RStudio one-click option for authorised original data:** Open [`RUN_PRIVATE_VALIDATION.R`](RUN_PRIVATE_VALIDATION.R) and click **Source**. The helper runs the exact public modular pipeline with 10,000 bootstrap draws and verifies the local 17-check report. If the default private CSV is missing, it opens a file chooser. This launcher must be run only on a computer authorised to hold the original data; no data are uploaded.

> **RStudio note:** `source("run_all.R")` launches **demo mode by default**. For original mode, use the terminal command above (e.g., RStudio's Terminal tab). Do not switch the public source to original mode or commit a locally edited copy containing private paths.

The standalone script offers the same research calculations, but its file-path/run instructions should be followed as documented in that script. The public repository cannot reproduce the paper's exact original empirical values without the approved source dataset.

## Analytical procedures

The code implements the following sequence:

1. **Import and data integrity:** Verify 51 source columns; assess consent, blank/missing values, duplicate rows and duplicate timestamps.
2. **Eligibility:** Preserve the published n = 33 analysis and construct n = 23 and n = 20 nested subsamples without silently deleting observations.
3. **Item scoring:** Encode 38 Likert items and compute six mean-composite variables.
4. **Measurement and distributions:** Calculate Cronbach's alpha, means, standard deviations, skewness and Shapiro–Wilk tests.
5. **Associations:** Compute Pearson and Spearman correlation matrices and fit EH1–EH2 and EH4–EH7 using OLS.
6. **Indirect association (EH3):** Estimate paths `a`, `b`, `c` and `c'`; compute `a*b`; bootstrap complete respondent rows with replacement using 10,000 draws in original mode and percentile 95% confidence intervals.
7. **Governance models:** Fit EH8 with mean-centred interaction terms; compare nested models; estimate `MA ~ BI + IAE` and the reduced four-item `BIcore` check (BI1, BI2, BI5, BI6).
8. **Robustness:** Compute HC3 sandwich standard errors using **normal-reference** tests, a heteroscedasticity diagnostic, Cook's distance, leverage and illustrative leave-one-out analyses.
9. **Sample sensitivity:** Repeat five key relationships and EH3's bootstrap for the n = 33, 23 and 20 subsamples.
10. **Reporting:** Export summary CSVs, validation checks, software session information and 11 figure sets.

**Reproducibility note:** The bootstrap uses a fixed R seed (`20260929`), but the R and Python implementations do not necessarily generate identical draws or confidence-limit endpoints. Statistical significance near zero should not be inferred to be stable merely because one bootstrap run excludes zero.

For formulas, rationale and worked interpretations, read [REPRODUCTION_WALKTHROUGH.md](documentation/REPRODUCTION_WALKTHROUGH.md).

## Figures and outputs

The plotting code in [`R/04_publication_figures.R`](R/04_publication_figures.R) saves **11 figure sets**, each as a 300-dpi `.png` and editable vector `.pdf`:

| Figure | Content |
|---|---|
| 01 | Distributions of six construct scores |
| 02 | Pearson and Spearman correlation heatmaps |
| 03 | Agency-pathway scatterplots with fitted OLS lines |
| 04 | Governance association scatterplots |
| 05 | Primary OLS coefficient forest plot with 95% intervals |
| 06 | Indirect-association bootstrap distributions across samples |
| 07 | Eligibility sensitivity comparisons |
| 08 | Conventional OLS versus HC3 uncertainty intervals |
| 09 | Fitted moderation slopes (interaction not statistically significant) |
| 10 | EH5 influence diagnostics — **private when using original data** |
| 11 | Consent and eligibility screening counts |

The script saves files inside `outputs/demo/` or `outputs/original/` according to the selected mode. These directories are excluded from version control by [`.gitignore`](.gitignore).

The public [`figures/public-preview/`](figures/public-preview/) gallery contains only aggregate-style reference visualisations; it is **not** a distribution of the 33 individual survey responses. Do not upload original-data scatterplots, original row-level influence diagnostics, private logs or identifiable outputs without a separate ethical and disclosure-risk review.

The generated CSV tables include descriptive and reliability statistics, correlations, model coefficients, moderation and joint-model comparisons, reduced `BIcore` analyses, HC3 inference, diagnostics, eligibility sensitivity and bootstrap summaries. Original mode additionally writes deterministic numerical validation checks.

## Selected original-study results

The following values are from the **original 33-response analysis**, independently checked in the author's local R reproduction. They are **not synthetic demo estimates**.

| Hypothesis | Estimated full-sample quantity | Estimate | Interpretation |
|---|---|---:|---|
| EH1 | `IA → PAC` slope | **0.780454** | Positive association |
| EH2 | `PAC → AC` slope | **0.592388** | Positive association |
| EH3 | Statistical indirect association, `a × b` | **0.310226** | Positive full-sample indirect estimate; interpret cautiously |
| EH4 | `IAE → IA` slope | **−0.008454** | No detectable conventional linear association |
| EH5 | `IAE → MA` slope | **0.293460** | Conventional OLS result is sensitive to robust inference and sample selection |
| EH6 | `BI → IAE` slope | **0.436819** | Positive association |
| EH7 | `BI → MA` slope | **0.492114** | Positive association |
| EH8 | `IAE × BI` interaction slope | **0.072873** | No significant interaction detected |

### Important sensitivity findings

**EH5 uncertainty:** The conventional full-sample OLS p-value for `MA ~ IAE` was **0.022292**. With HC3 normal-reference robust inference, the coefficient remained **0.293460**, but its p-value rose to **0.242351**. An unchanged estimate can become substantially less conclusive when the estimated uncertainty changes.

**EH3 bootstrap sensitivity (10,000 draws per nested sample):**

| Sample | N | Indirect `a × b` | R percentile 95% CI | Does CI exclude zero? |
|---|---:|---:|---|---|
| Full sample | 33 | 0.310226 | [0.013168, 0.780650] | Yes |
| Current Nigerian FI | 23 | 0.405028 | [0.001382, 1.019076] | Yes, narrowly |
| Strictly eligible | 20 | 0.318003 | [−0.092214, 0.844006] | **No** |

The strictly eligible sample's indirect estimate remains positive but the confidence interval includes zero. This indicates less conclusive evidence for a nonzero *statistical indirect association* within that restricted sample, **not** proof of no association. The n = 23 interval's lower endpoint is extremely close to zero; conclusions based only on whether a percentile interval crosses zero require caution.

## Interpretation and limitations

The research can show **relationships between respondents' perceptions** of information asymmetry, governance and agency-related constructs. It **cannot by itself establish causal mediation, causal moderation or changes in actual institutional agency costs**.

Key limitations include the small sample (especially n = 20 under all eligibility screens), nonprobability recruitment, differences between the published and strictly eligible samples, cross-sectional timing, shared questionnaire method, possible confounding and measurement overlap. Cronbach's alpha measures aspects of internal consistency; it does not prove a construct is valid or distinct from other constructs. Statistical significance is not the same as robustness, practical importance or causality.

The code presents exclusions of influential observations as **diagnostic comparisons only**. Observations must not be dropped simply because removal improves significance. The empirical interpretation in this repository is exploratory and appropriately qualified. See [METHODS_AND_LIMITATIONS.md](documentation/METHODS_AND_LIMITATIONS.md) for details.

## Repository structure

```text
agency-theory-r-reproducibility/
├── .github/workflows/
│   └── r-reproducibility-check.yml       # Automated synthetic smoke test
├── .gitignore                            # Excludes private data and generated results
├── LICENSE                               # MIT license for original software
├── CITATION.cff                          # GitHub citation metadata
├── README.md                             # This guide
├── START_HERE.R                          # RStudio demonstration launcher
├── run_all.R                             # Modular pipeline entry point
├── Agency_Theory_Complete_Standalone.R   # Complete code in one file
├── R/
│   ├── 01_data_preparation.R
│   ├── 02_descriptives_models.R
│   ├── 03_bootstrap_robustness.R
│   ├── 04_publication_figures.R
│   └── 05_validation.R
├── data/
│   ├── README.md                         # Data policy
│   ├── demo/synthetic_responses_60.csv   # Entirely fabricated example responses
│   ├── metadata/                         # Codebooks and aggregate references
│   └── private/                          # Local only; NEVER commit
├── documentation/                        # Research methodology and guides
├── figures/public-preview/               # Aggregate-only public examples
├── tests/
│   ├── smoke_test.R                      # R mathematical/integration smoke checks
│   └── check_public_package.py           # Basic public-file check
├── archive/original_worked_session.R     # Historical learning script (no source CSV)
└── outputs/                              # Generated locally; NEVER commit
```

*`data/private/` and `outputs/` are created or populated locally; they are not required to be present in the public repository tree.*

## Testing and troubleshooting

To run the R smoke test locally from the repository root:

```bash
Rscript tests/smoke_test.R
```

To run the synthetic integration pipeline:

```bash
Rscript run_all.R --mode=demo --B=100
```

The GitHub Actions [workflow](.github/workflows/r-reproducibility-check.yml) runs these checks on pushes to `main` and on pull requests, then uploads **synthetic demonstration** figures and tables as a workflow artifact. A green workflow badge shows that the latest eligible public-code run passed; it does **not** certify original-data replication.

**Common issues:**

- `Questionnaire CSV not found: data/demo/synthetic_responses_60.csv`: extract or clone the *whole* repository and run `START_HERE.R` or the entry point from its project folder, not an isolated `.R` file pasted into the Console.
- `there is no package called 'ggplot2'`: run `install.packages("ggplot2")` once.
- All outputs look different from published results: confirm that you did not run **demo mode** (60 synthetic records) when intending to run authorised **original mode** (33 respondents).
- A numeric validation check fails: confirm the correct **51-column original CSV**, exact column order, coding and screening responses; inspect `15_validation_checks.csv` before drawing substantive conclusions.
- Bootstrap confidence limits differ modestly between programs: compare data, sample definitions, resampling count, R environment, seed and resampling implementation; R and Python do not share an identical RNG stream.

## Data availability, privacy and ethical use

The original 33-row survey file contains confidential respondent-level information, including collection timestamps, professional background fields and item-level answers. It is **not licensed for public redistribution** through this repository. A small professional sample can be susceptible to re-identification even after direct names are removed.

Public materials comprise original R code, instructional documentation, questionnaire metadata, aggregate reference results and a conspicuously labelled synthetic dataset. Researchers with appropriate authorisation may use the scripts against a privately obtained copy of the original questionnaire file.

Do **not** commit any original participant-level CSV, cached R data, original-data outputs, respondent-indexed diagnostics, raw logs or identifying private file paths. The `.gitignore` file helps avoid accidental staging but is not a legal authorisation, an anonymity guarantee or protection for files already committed.

See [PRIVACY_AND_DATA_AVAILABILITY.md](documentation/PRIVACY_AND_DATA_AVAILABILITY.md) and [data/README.md](data/README.md) for the full data policy. No open-access availability of the original questionnaire dataset is promised here.

## Citation, licensing and contributions

### Cite the article

> Ajaegbu, E. E. (2026). *From Information Asymmetry to Agency Costs: Preliminary Evidence on Internal Audit, Board Independence and Managerial Accountability in Nigerian Financial Institutions*. **International Journal of Innovative Science and Research Technology, 11**(9), 2981–3002. https://doi.org/10.38124/ijisrt/26sep1387

Use [`CITATION.cff`](CITATION.cff) for the GitHub citation metadata. When referring specifically to software calculations, cite the repository and its **exact release/tag or commit**. Do not describe the article DOI as a DOI for the repository; a separate software DOI has **not** been asserted.

### License

The original R source code and software documentation are distributed under the [MIT License](LICENSE), subject to applicable rights. **The MIT license does not grant permission to distribute the confidential original data** or override rights applicable to the published journal article or third-party materials.

### Feedback and contributions

Researchers are welcome to review the source, reproduce the **synthetic** example, report bugs or suggest improvements using [GitHub Issues](https://github.com/EEAjaegbu/agency-theory-r-reproducibility/issues). Please do not attach confidential respondent records to issues or pull requests. Changes that affect statistical conclusions should document revised assumptions, explain discrepancies and preserve the published primary analysis as a reference point.

---

**Status (11 December 2026):** Public code and documentation; MIT licensed; synthetic GitHub Actions workflow passing; author's local original-data analysis completed with **17/17** selected numeric checks passing. **No public participant-level dataset and no claim of causal identification or independent external replication.**
