# Agency Theory in Nigerian Financial Institutions — R Reproducibility Repository

[![R synthetic reproducibility check](https://github.com/EEAjaegbu/agency-theory-r-reproducibility/actions/workflows/r-reproducibility-check.yml/badge.svg?branch=main)](https://github.com/EEAjaegbu/agency-theory-r-reproducibility/actions/workflows/r-reproducibility-check.yml)

**A transparent, documented reproduction and sensitivity analysis of a published cross-sectional governance study.**

**Author:** Ebuka Emmanuel Ajaegbu  
**Published article:** *From Information Asymmetry to Agency Costs: Preliminary Evidence on Internal Audit, Board Independence and Managerial Accountability in Nigerian Financial Institutions* (2026)  
**Journal:** *International Journal of Innovative Science and Research Technology*, 11(9), 2981–3002  
**DOI:** <https://doi.org/10.38124/ijisrt/26sep1387>  
**Scope:** Reproduction and methodological sensitivity analysis, **not** causal identification.
## Research visualisations

![Agency Theory reproduction figures](figures/public-preview/00_preview_contact_sheet.png)
> [!IMPORTANT]
> **Participant privacy:** The original 33-row questionnaire dataset is deliberately **not included** in this GitHub-ready archive. The published ethics section states that individual responses were confidential and results were reported in aggregate. Do not upload the source CSV, row-level diagnostics, or respondent-level figures without specific authorization and a disclosure-risk review. See [`documentation/PRIVACY_AND_DATA_AVAILABILITY.md`](documentation/PRIVACY_AND_DATA_AVAILABILITY.md).

## What this repository does

The project imports the original 51-column survey CSV, validates consent and eligibility, maps 38 Likert questionnaire items into six mean-composite scores, reproduces all eight published empirical hypotheses (EH1–EH8), and calculates additional robustness analyses. All operations run from a **single entry point**. There are no manual interactive file-selection steps or spreadsheet edits. **Prefer one script?** The full, commented `Agency_Theory_Complete_Standalone.R` contains the same pipeline in a single source file, in addition to the modular `R/` code.

The six constructs are:

| Abbreviation | Construct | Number of questions |
|---|---|---:|
| IAE | Internal Audit Effectiveness | 9 |
| IA | Information Asymmetry | 5 |
| AC | Agency Costs | 5 |
| MA | Managerial Accountability | 6 |
| BI | Board Independence | 6 |
| PAC | Principal–Agent Conflict | 7 |

The primary sample includes **33 consenting respondents**. Two nested sensitivity samples include **23 current Nigerian financial-institution respondents** and **20 respondents satisfying consent and all three eligibility screens**. These subsamples are **not independent samples**.

### Reproduced hypotheses

| Hypothesis | Model / estimand | Interpretation |
|---|---|---|
| EH1 | `PAC ~ IA` | Information asymmetry and conflict |
| EH2 | `AC ~ PAC` | Conflict and perceived agency costs |
| EH3 | `AC ~ IA` plus `PAC ~ IA` plus `AC ~ IA + PAC` | Statistical indirect association `a × b`; 10,000-resample percentile bootstrap |
| EH4 | `IA ~ IAE` | Internal audit and information asymmetry |
| EH5 | `MA ~ IAE` | Internal audit and managerial accountability |
| EH6 | `IAE ~ BI` | Board independence and internal audit |
| EH7 | `MA ~ BI` | Board independence and accountability |
| EH8 | `MA ~ IAE_c + BI_c + (IAE_c × BI_c)` | Interaction / moderation test |

Additional work: Pearson/Spearman matrices; Cronbach alpha; Shapiro-Wilk and skewness; HC3 heteroscedasticity-robust *normal-reference* tests; governance joint model; reduced four-item BI scale excluding BI3/BI4; Breusch–Pagan test; Cook's distance, leverage and leave-one-out diagnostics; and the 33/23/20-person sample comparisons.

## One-click RStudio start (recommended for beginners)

**If you saw `Error: Questionnaire CSV not found: data/demo/synthetic_responses_60.csv`, this does NOT mean the sample data are missing from the ZIP.** It means you ran the script from a different working directory, or pasted the full R script into the Console without extracting the project. The demo CSV is included at `data/demo/synthetic_responses_60.csv`.

1. **Extract the whole GitHub-ready ZIP**, including its folders. Do not open the `.R` file from inside the ZIP viewer.
2. In RStudio, select **File → Open File...**, and open `START_HERE.R` in the extracted `agency-theory-r-reproducibility` folder.
3. Run `install.packages("ggplot2")` in the Console **once** if the package is not installed.
4. Click the **Source** button at the top of the `START_HERE.R` editor. **Do not paste all the code into the Console.**
5. Find tables in `outputs/demo/tables/` and charts in `outputs/demo/figures/` (both PNG and vector PDF).

Alternatively, from any folder you can execute the main script by its full path with `Rscript`, because it now detects its project location automatically.

> **Demo warning:** Charts generated from `data/demo/synthetic_responses_60.csv` are illustrations of the software, *not* the empirical results of the published study.

## Quick start (demo; no confidential dataset required)

1. Install [R](https://cran.r-project.org/) (R 4.x recommended) and [RStudio](https://posit.co/download/rstudio-desktop/) if preferred.
2. Download and unzip this repository (or clone it once published).
3. In R/RStudio set your working directory to the repository root. For example: `setwd("path/to/agency-theory-r-reproducibility")`.
4. Install the single plot dependency **once**:
   ```r
   install.packages("ggplot2")
   ```
5. Run the **synthetic demo**, which tests the code but does **not** reproduce the paper:
   ```r
   source("run_all.R")
   ```
   Or from a terminal:
   ```bash
   Rscript run_all.R --mode=demo --B=1000
   ```
6. Inspect `outputs/demo/tables/` for CSV tables and `outputs/demo/figures/` for 300-dpi PNG and vector PDF charts.

Alternatively, run `Rscript Agency_Theory_Complete_Standalone.R --mode=demo --B=1000` from the repository root.

The demo file contains **60 completely fabricated records** with the original questionnaire schema. Any numerical outputs from demo mode must be described as **synthetic**, never as the published study findings.

## Reproduce the actual article (restricted local data)

1. Obtain the original 33-response questionnaire CSV through a **lawfully authorized private data-access arrangement**. It must have the exact **51-column structure and original column order** used in the study.
2. Keep the file **off public GitHub**. Place it locally at:
   `data/private/Agency_Theory_33_Responses.csv`
3. Run:
   ```bash
   Rscript run_all.R --mode=original --input=data/private/Agency_Theory_33_Responses.csv --B=10000
   ```
   Or, from an RStudio session:
   ```r
   source("run_all.R")  # demo by default
   ```
   To run original mode from RStudio without command-line arguments, edit a **local untracked copy** of `run_all.R` to set `mode <- "original"` and `input <- "data/private/Agency_Theory_33_Responses.csv"` before sourcing, or use `system2("Rscript", c("run_all.R", "--mode=original", "--B=10000"))`.
4. Inspect `outputs/original/tables/15_validation_checks.csv`. Its fixed numerical checks should pass. Importantly, bootstrap **interval endpoints may differ** from the published Python results because R and Python generate different sequences even with the same numeric seed.
5. Review `outputs/original/SESSION_INFO.txt` and retain the R and package versions to document your computing environment.

**Exact empirical reproduction is impossible using the synthetic dataset alone.** For true independent reproducibility, the study needs ethically appropriate access to the original or an analytically suitable disclosure-controlled dataset. A synthetic dataset cannot substantiate the paper's p-values.

## Figures produced automatically

The R plotting code creates **11 figure sets**, each as a **300 dpi PNG** and **vector PDF**:

1. Six-construct response distributions with mean markers.
2. Pearson and Spearman correlation heatmaps with coefficients.
3. Agency-problem scatterplots with linear fits and 95% bands.
4. Governance relationship scatterplots (EH4–EH7).
5. Forest plot of unstandardized regression coefficients and 95% CIs.
6. Three bootstrap indirect-association distributions with original estimate, interval endpoints and zero.
7. Eligibility sensitivity forest plots for five relationships.
8. Conventional OLS versus HC3 confidence-interval comparisons.
9. Fitted IAE-by-BI moderation slopes with clearly identified *nonsignificant* interaction.
10. EH5 leverage and Cook's-distance diagnostics.
11. Consent and screening counts.

`figures/public-preview/` contains **aggregate-only previews** of the visual design. They are *not substitutes* for the R-generated figures produced from the original questionnaire. More details are in [`documentation/FIGURE_GUIDE.md`](documentation/FIGURE_GUIDE.md).

## Understanding the output

All analysis-generated files go under **`outputs/` and are excluded from Git**. The pipeline writes the following categories:

- `01`–`05`: data quality, eligibility, respondent profile, composite descriptives, reliability, correlation matrices.
- `06`–`08`: regression coefficients, moderation, joint governance analysis, four-item BIcore sensitivity, VIF.
- `09`–`12`: HC3 results, heteroscedasticity diagnostic, **private** respondent-index influence diagnostics and leave-one-out comparisons.
- `13`–`15`: eligibility regression comparison, bootstrap mediation for all three samples and original-data numeric validation checks.
- `SESSION_INFO.txt`: software-version record and run configuration.

Read [`documentation/REPRODUCTION_WALKTHROUGH.md`](documentation/REPRODUCTION_WALKTHROUGH.md) for the complete sequence, formulas, expected numerical results and interpretation.

## Key numerical results from the published original sample

| Result | Published/reproduced value |
|---|---:|
| EH1: IA → PAC, unstandardized B | 0.780454 |
| EH2: PAC → AC, unstandardized B | 0.592388 |
| EH3: indirect association, a × b | 0.310226 |
| EH4: IAE → IA, unstandardized B | −0.008454 |
| EH5: IAE → MA, unstandardized B | 0.293460 |
| EH5: HC3 normal-reference p-value | 0.242351 |
| EH6: BI → IAE, unstandardized B | 0.436819 |
| EH7: BI → MA, unstandardized B | 0.492114 |
| EH8: IAE × BI, unstandardized B | 0.072873 |

The study's main interpretation is **exploratory and associational**. Neither mediation nor moderation regressions remove the limitations of cross-sectional, same-source, non-probability survey data. See [`documentation/METHODS_AND_LIMITATIONS.md`](documentation/METHODS_AND_LIMITATIONS.md).

## Repository contents

```text
agency-theory-r-reproducibility/
├── README.md                         ← Start here
├── run_all.R                         ← One-command entry point
├── Agency_Theory_Complete_Standalone.R  ← All code in one file
├── R/
│   ├── 01_data_preparation.R          ← Import, consent, screening and scoring
│   ├── 02_descriptives_models.R       ← Reliability, correlations, EH1–EH8
│   ├── 03_bootstrap_robustness.R      ← Bootstrap, HC3, influence and eligibility
│   ├── 04_publication_figures.R       ← Eleven publication figure sets
│   └── 05_validation.R               ← Numerical checks against study
├── data/
│   ├── demo/synthetic_responses_60.csv  ← Fabricated examples ONLY
│   ├── metadata/                     ← Questionnaire codebook, no responses
│   └── private/                      ← Original source stays here, untracked
├── figures/public-preview/           ← Aggregate-only preview charts
├── documentation/                    ← Methods, guide, privacy and figure key
├── .github/workflows/               ← Demo-only automated R test
├── tests/                            ← Smoke-test / mathematical identities
├── archive/original_worked_session.R ← Author's original learning script
└── outputs/                          ← Locally generated; ignored by Git
```

## Academic and technical integrity

- **Study and manuscript:** Ajaegbu (2026), DOI above. Cite the paper when using these results.
- **Code:** This archive is a draft for author review. Choose a code license before public publication; see `documentation/LICENSING_DECISION.md`.
- **Data:** No license to publicly redistribute participant-level data is presumed.
- **No analytic suppression:** Primary estimates always use the full permitted sample. Excluding influential cases is diagnostic only, never a covert change to reported results.
- **R code execution:** This package was assembled and its numerical expectations independently checked against the original questionnaire in Python. The generated R source was not executed in R in this preparation environment; **run the included smoke test and original-data validation in R before claiming end-to-end R execution verification**.

## Suggested citation

> Ajaegbu, E. E. (2026). From Information Asymmetry to Agency Costs: Preliminary Evidence on Internal Audit, Board Independence and Managerial Accountability in Nigerian Financial Institutions. *International Journal of Innovative Science and Research Technology, 11*(9), 2981–3002. https://doi.org/10.38124/ijisrt/26sep1387

See [`CITATION.cff`](CITATION.cff) for GitHub's citation panel.
