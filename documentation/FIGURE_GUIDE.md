# Figure catalogue and scientific interpretation

All generated figures are created by `R/04_publication_figures.R` as 300-dpi PNG (for convenient sharing) and editable vector PDF (for publications). They are stored under `outputs/<mode>/figures/`, which is excluded from Git by default. The archive also includes **aggregate-only preview charts** in `figures/public-preview/`.

| Figure file prefix | Content | Primary purpose | Important warning |
|---|---|---|---|
| 01 | Six response histograms | Distribution / skewness | Composite scale is 1–5; mean is not a causal benchmark |
| 02 | Pearson/Spearman heatmap | Compare strengths and directions | Correlation is not causal |
| 03 | Agency scatterplot (IA–PAC, PAC–AC, IA–AC) | Visualise empirical fits | Scatter shows individual composite scores; review disclosure risk |
| 04 | Governance scatterplot (EH4–EH7) | Assess linear patterns and unusual scores | Jitter is visual only; models fit to original coordinates |
| 05 | OLS slope forest plot | Unstandardized slopes and 95% intervals | Do not compare different-outcome coefficients as intrinsically commensurate effects |
| 06 | Bootstrap distributions in each eligibility sample | Indirect estimate, interval and zero | Near-zero endpoint with n=23 is fragile; no causal mediation |
| 07 | Eligibility coefficients and 95% intervals | Sample-definition robustness | Samples overlap and are not independent |
| 08 | OLS versus HC3 uncertainty | Inference-method sensitivity | HC3 does not alter OLS slope estimates |
| 09 | Moderation conditional lines | What an interaction parameter represents | EH8 interaction is NOT statistically significant |
| 10 | Cook's D versus leverage | Inspect influential observations | Row index should stay private; never identify respondent |
| 11 | Screening counts | Sample definition transparency | A1–A3 marginal screening counts are not disjoint |

## Public preview figures

The files under `figures/public-preview/` are redrawn using only aggregated numeric findings from the research reproduction. They contain no row-level questionnaire answers. They show the intended design system: deep navy headings, teal effects, restrained amber highlights, clearly marked zero lines, and explanatory captions. The R plotting code will create separate participant-level charts **only locally** when run with authorized data.

## Visual quality checklist

- Check all figure numbers and labels match actual hypotheses.
- Keep 300-dpi raster and vector export if inserting into manuscripts.
- Confirm confidence intervals use the same method in the table and chart.
- Do not label conventional OLS intervals as HC3.
- Show the zero reference line on regression coefficients and bootstrap intervals.
- Do not imply a statistically significant interaction from apparently different fitted lines.
- Exclude personal, organisational or respondent-level identifiers from public images.
- Check captions disclose sample n and method.
