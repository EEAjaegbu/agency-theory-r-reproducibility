# Before publishing on GitHub: ethical and confidentiality review

## Why the original CSV is excluded

The article's ethics statement says participation was voluntary, individual responses were confidential, and results were reported in aggregate so that respondents and institutions could not be identified. The 33-row original CSV contains collection timestamps, detailed professional categories, institutional descriptors and 38 item-level answers. Removing a name is not necessarily enough to prevent re-identification in a small professional sample.

The reproducibility archive therefore includes **no participant-level original data**, **no personal timestamps**, and **no original respondent-identified diagnostics**. The `data/private/` and `outputs/` folders are ignored by Git.

## What may be published from the draft package

- Fully documented R analysis code and explanatory methodology.
- Synthetic demonstration data clearly labelled **SYNTHETIC / NOT STUDY DATA**.
- Original questionnaire item labels (authored survey instrument; check applicable permission and publisher obligations).
- Aggregated correlation coefficients, regression results and summary figures that do not identify respondents or institutions.
- A citation to the publication and a statement of study limitations.

## Additional decisions required before a public repository

1. Confirm the intended GitHub account and repository name.
2. Approve the exact code license, contributor license and repository description.
3. Review all included figures and publication rights.
4. Verify that no private responses or timestamps enter any tracked CSV, RData, log or image.
5. Decide whether a controlled-access dataset can be offered under a documented ethical authorization process.
6. Run the R scripts on an actual R installation and inspect output charts to rule out rendering errors.
7. Confirm the author wants to publish the code as a public repository.

## Recommended GitHub description

"Reproducible R analysis of Agency Theory, internal audit and governance in Nigerian financial institutions (Ajaegbu, 2026): EH1–EH8, mediation, moderation, HC3 and sensitivity checks."

**No upload to GitHub is performed by this document.**
