# Statistical methods and boundaries of interpretation

## Data design

Cross-sectional, single-source, non-probability professional survey; 33 complete and consenting responses. Of these, 23 answered yes to current employment in a Nigerian financial institution and 20 passed the original A1–A3 eligibility screens. These are nested subsets, so comparing their p-values is a sensitivity check, **not a test of between-population differences**.

## Scores and measurement

38 five-point Likert items, coded 1 = Strongly disagree to 5 = Strongly agree. Six respondent-level scale scores are **arithmetic means** over their designated items: IAE (9), IA (5), AC (5), MA (6), BI (6), PAC (7). No item was deleted to inflate reliability. Original data have no missing substantive item responses; the pipeline **does not impute** missing items.

Cronbach's alpha measures internal consistency, not proof of construct validity. With 38 indicators and 33 observations, reliable factor validation is not established. All constructs measure respondent perceptions, including "Agency Costs", not audited financial expenditures.

## Correlation and regression

Pearson correlations describe linear association; Spearman correlations add rank-based sensitivity. Six bivariate OLS models test EH1, EH2 and EH4–EH7. R-squared measures sample fit, not the proportion *caused* by a predictor. The EH5/BI joint model adjusts for another measured predictor, but adjustment does not establish causal control.

## Statistical mediation (EH3)

- `a`: `PAC ~ IA`, IA coefficient.
- `b`: `AC ~ IA + PAC`, conditional PAC coefficient.
- `c`: `AC ~ IA`, total IA coefficient.
- `c'`: `AC ~ IA + PAC`, conditional IA coefficient.
- Identity: `c = c' + a*b` for these same-sample linear models with intercepts.
- The reported indirect association is `a*b`, evaluated with a respondent-level (rows, not answers) bootstrap of 10,000 resamples and percentile 95% confidence interval.

The bootstrap confidence interval is sampling uncertainty under the observed sample and procedure; it does **not** identify causal mediation. Results are sensitive to strict eligibility and to resampling for the borderline 23-person case.

## Moderation (EH8)

Center IAE and BI by their sample means. Estimate `MA ~ IAE_c + BI_c + IAE_c*BI_c` and test the interaction coefficient and nested-model change in R-squared. A significant BI main effect does not imply a significant interaction. Centering changes coefficient interpretation but **does not eliminate all collinearity**.

## Robust inference and influence

HC3 adjusts OLS coefficient variance using leverage-sensitive residual weights and leaves coefficient estimates unchanged. The code uses normal-reference z-tests to match the original Python analysis, not finite-sample t reference; alternative reference distributions may change p-values.

EH5 has at least one highly influential observation (maximum Cook's distance approximately 1.98). Respondent-row identifiers and individual scores are withheld from public documentation; the complete diagnostic outputs stay private. Influence is not an error criterion and **is never** an automatic exclusion rule. Temporary leave-one-out regressions are diagnostic only. The Breusch–Pagan test for EH5 was nonsignificant (p ~0.5907), which does not establish homoscedasticity.

## Multiple tests, selective inference and design limitations

Eight exploratory hypotheses and multiple supplementary checks were examined without a pre-registered multiplicity correction. Exact p-values and CIs should be treated descriptively; isolated thresholds are not definitive evidence. The study also has potential common-method bias, selection and nonresponse bias, unmeasured confounding, limited generalizability, observational simultaneity and post hoc model development. No causal claims are warranted.

## Published finding versus reproducibility check

Reproducing numerical estimates verifies **computational consistency** (conditional on source data and implementation), not design validity, construct validity, preregistration, external replication, or causal identification.


## Reproduction status (11 December 2026)

The author's original-data R analysis completed successfully using R 4.6.2 and ggplot2 4.0.5. All **17/17 predefined computational numerical comparison checks** included in that local validation report passed; the three bootstrap analyses each returned **10,000 valid resamples**. The public GitHub Actions smoke test and full **synthetic-data** pipeline also passed. These execution outcomes demonstrate computational consistency and functioning software; they do not remove the selection, measurement, confidentiality or causal-identification limitations described above.
