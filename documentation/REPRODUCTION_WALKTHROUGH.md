# Comprehensive R walkthrough: from questionnaire to empirical inference

This guide explains each operation in the repository so that a researcher with introductory R/statistics can reproduce the computational analysis.

## 0. The distinction between verification and causal inference

**Reproduce** means recompute the published numerical claims from the same source records. **Sensitivity** means check how those estimates behave when defensible modelling choices change. **Causality** is a different question, requiring a suitable design and identification assumptions. This study cannot establish causal directions from the observational cross-sectional responses.

## 1. Import the 51-column questionnaire

Entry point: `run_all.R`. Preparation source: `R/01_data_preparation.R`.

The survey has 51 columns in a fixed order:

1. Column 1: collection timestamp (PRIVATE; used only for duplicate counts).
2. Column 2: voluntary participation / consent.
3. Columns 3–5: screening questions A1, A2, A3.
4. Columns 6–13: eight professional-background questions.
5. Columns 14–51: 38 substantive Likert-response items.

The script preserves input headers with `check.names=FALSE`, verifies exactly 51 columns and reports incomplete responses, blanks, row duplicates and duplicate collection timestamps. No missing items are imputed.

**Expected original sample sizes:** 33 consent; 23 consent + A1; 20 consent + A1 + A2 + A3. The pipeline stops original mode if these counts differ.

## 2. Likert encoding and composite scores

Responses are encoded:

| Response | Code |
|---|---:|
| Strongly disagree | 1 |
| Disagree | 2 |
| Neither agree nor disagree | 3 |
| Agree | 4 |
| Strongly agree | 5 |

The 38 item columns appear in six contiguous blocks: IAE 9, IA 5, AC 5, MA 6, BI 6, PAC 7. Item IDs `IAE1`–`IAE9` etc are assigned in this order. The code constructs each respondent's **mean** for each block, e.g. `IA = rowMeans(IA1:IA5)` (conceptually; the actual R code selects columns by names).

The mean composite score stays on the 1–5 scale. There is no reverse scoring in the primary published definition. Unexpected text responses cause a descriptive error instead of becoming silently miscoded.

**Original reference construct means:** IAE 4.090909, IA 2.963636, AC 3.175758, MA 3.853535, BI 3.873737, PAC 2.965368.

## 3. Descriptive distributions and Cronbach alpha

The script calculates mean, sample standard deviation, range, adjusted skewness, Shapiro–Wilk W and p-value. Figure 01 plots the distributions; the skewed IAE variable is important for interpreting sensitivity analyses.

For a `k`-item instrument, Cronbach alpha is

`alpha = k/(k-1) * [1 - (sum of individual-item variances / variance of respondent total scores)]`.

Use `R/02_descriptives_models.R::cronbach_alpha()` to inspect the implementation. Reliability is not proof of measurement validity.

Expected original alphas: IAE .9321113, IA .8967101, AC .8576651, MA .7751825, BI .8740203, PAC .9340613.

## 4. Correlation

Pearson's `r` describes linear association; Spearman's `rho` is based on ranks. The matrix includes all six constructs. For IA–PAC, expected original Pearson r = .8180624 and Spearman rho = .8203567. Statistical correlation does not prove which variable preceded the other or whether another variable influences both.

The 2-panel correlation heatmap is Figure 02. The agency scatterplots are Figure 03.

## 5. EH1–EH8 models

`R/02_descriptives_models.R::MODEL_SPECS` gives all six direct-association regressions.

| Hypothesis | Regression equation | Full-sample B | Full-sample conventional p |
|---|---|---:|---:|
| EH1 | PAC = intercept + B × IA | .780454 | 6.11525e−09 |
| EH2 | AC = intercept + B × PAC | .592388 | 5.80173e−05 |
| EH4 | IA = intercept + B × IAE | −.008454 | .973569 |
| EH5 | MA = intercept + B × IAE | .293460 | .022292 |
| EH6 | IAE = intercept + B × BI | .436819 | .007336 |
| EH7 | MA = intercept + B × BI | .492114 | 6.41502e−06 |

The `B` shown above is an **unstandardized** coefficient. For a simple linear regression, standardized beta equals `B × sd(predictor)/sd(outcome)` and equals Pearson r. `R_squared` expresses variation accounted for by the fitted in-sample linear model, not the fraction of an outcome caused by the predictor.

The code calculates 95% conventional confidence intervals and adjusted R-squared, and produces a forest plot (Figure 05).

## 6. EH3: statistical mediation and bootstrap

Three regressions fit the hypothesised IA–PAC–AC pathway:

- `PAC ~ IA` gives path `a`.
- `AC ~ IA + PAC` gives path `b` (PAC coefficient) and direct path `c'` (IA coefficient).
- `AC ~ IA` gives total path `c`.

The indirect statistical association is `a*b`. On the same observations, linear OLS with intercept satisfies `c = c' + a*b` (up to floating-point rounding).

Expected original `a=.780454`, `b=.397495`, `a*b=.310226`, `c=.537511`, `c'=.227285`.

For `B=10000`, bootstrap iteration `i` samples `n` **entire respondent rows** with replacement and refits the two paths. The code collects the products, computes their mean, standard deviation, **bootstrap bias = mean(bootstrap estimates) − observed indirect estimate**, proportion positive and percentile quantiles at 2.5%/97.5%. It uses `set.seed(20260929)` at the start of **each** sample's bootstrap to reproduce the R procedure used during the validation exercise. Python's original resampling sequence differs.

R verification experience:

| Sample | Indirect `a*b` | R percentile CI (2.5%, 97.5%) |
|---|---:|---|
| 33 consenting | .310226 | [.013168, .780650] |
| 23 current FI | .405028 | [.001382, 1.019076] |
| 20 strict | .318003 | [−.092214, .844006] |

These interval endpoints are **conditional on R version, random generator, seed, input order, bootstrap implementation and the sample**. The first two intervals exclude zero in that run; the third includes zero. The 23-sample lower endpoint is extremely close to zero, so interpretation is fragile. The point estimate remains positive in all three samples.

Figure 06 shows three bootstrap distributions. If the joint regression path `b` is nonsignificant on a conventional t test, the *product* `a*b` may still produce a percentile interval excluding zero; these are different inferential quantities.

## 7. EH8: moderation, not mediation

Mean-centre IAE and BI using their full-sample means. Fit the main-effect model `MA ~ IAE_c + BI_c` and then add the interaction term `IAE_c × BI_c`. The interaction tests whether the fitted IAE–MA **slope** varies with BI; it does not test whether BI itself has a main association with MA.

Original interaction `B=.072873`, `p=.545162`, added R-squared ≈.006454. No statistically significant moderation was detected. Figure 09 draws conditional slopes as illustrations, not as significance claims.

## 8. Joint governance regression and reduced Board Independence scale

Fit `MA ~ BI + IAE` to ask what incremental information IAE contributes after accounting for BI. Original estimates: BI `B=.460605`, IAE `B=.072133`, IAE conditional p `=.509608`. The additional R-squared from IAE above BI is only ~.00751.

The paper also examines a **reduced BIcore** measure excluding BI3 and BI4 because those indicators explicitly describe internal-audit relationships, creating possible content overlap. The script uses BI1, BI2, BI5 and BI6 only and reproduces `IAE ~ BIcore` and `MA ~ BIcore`, with the 4-item alpha.

## 9. HC3 robustness, model diagnostics, respondent influence

HC3 estimates robust coefficient **variance**, not a different slope. The code implements the HC3 sandwich covariance using a base-R matrix calculation. Test p-values use normal-reference z inference for parity with the published Python analysis.

Original EH5 slope remains B=.293460, but standard error changes from .121982 to .251007 and p changes from .022292 to .242351. EH6 and EH7 retain normal-reference HC3 significance (p≈.017387 and p≈.0000191).

Diagnostics include fitted values, residuals, externally studentized residuals, leverage, Cook's distance and a Koenker studentized Breusch–Pagan auxiliary test. Screening rules Cook D>4/n and leverage>2p/n (where p includes the intercept) are **review triggers**, not exclusion instructions.

The original EH5 fit has at least one highly influential observation (maximum Cook's D approximately 1.98). Respondent-row identifiers and individual scores are intentionally **not reproduced in this public document**; they remain available to the authorised analyst in private local outputs. The script's leave-one-out results are diagnostic and do not edit the primary dataset or remove legitimate participants. **Never choose a deletion to improve significance.**

## 10. Eligibility sensitivity

Repeat five direct associations in the 33/23/20 nested samples: IA→PAC; PAC→AC; IAE→MA; BI→IAE; BI→MA. Table `13_eligibility_regressions.csv` contains N, B, 95% CI, conventional p and R-squared for all 15 regressions. Figure 07 displays estimates and interval widths.

IAE→MA loses nominal statistical significance in both restricted subsamples, with B remaining positive. This is sample-sensitivity, not proof that the association has disappeared.

## 11. Inspect, verify, document

Review locally generated `tables/` and `figures/`, run `tests/smoke_test.R` in R, inspect original-mode validation checks, and retain `SESSION_INFO.txt` (or the standalone pipeline's `R_SESSION_INFO.txt`) as the software environment record. Inspect all figures visually and perform a disclosure-risk assessment before sharing any original-data outputs.

**Verified execution as of 11 December 2026:** The author completed the original-data analysis on Windows 11 using **R 4.6.2** and **ggplot2 4.0.5**, with **17/17 selected numerical verification checks passing**, **10,000 valid bootstrap draws in each of the three samples**, and **11 figure sets** generated in PNG and PDF formats. Separately, the public GitHub Actions synthetic workflow passed. The author's successful run establishes that the workflow is operational with the author's original dataset; it does **not** establish independent reproduction by a researcher who lacks access to the confidential data. The original private results ZIP, respondent-level diagnostics and identifying file paths should not be publicly attached to GitHub releases.
