# Research ethics, participant confidentiality and data availability

**Repository:** [agency-theory-r-reproducibility](https://github.com/EEAjaegbu/agency-theory-r-reproducibility)  
**Study:** Ajaegbu (2026), [DOI: 10.38124/ijisrt/26sep1387](https://doi.org/10.38124/ijisrt/26sep1387)  
**Status:** Public code and documentation; restricted original questionnaire data.  
**Last reviewed:** 11 December 2026.

## Why the original questionnaire is not public

The published study describes voluntary participation and a confidentiality commitment under which findings were reported in aggregate. The original 33-response CSV contains timestamps, professional and institutional characteristics, and 38 item-level questionnaire answers. In a small professional sample, removing names alone does not ensure anonymity. Therefore, the repository does **not** distribute the original CSV, individual responses or respondent-indexed analytic outputs.

The full analysis includes 33 consenting respondents, of whom 23 meet the current-financial-institution screen and 20 satisfy all three screening criteria. These screening counts are aggregate information, not public respondent records.

## What the repository publicly provides

- Documented R source code for the published statistical models and subsequent sensitivity analyses.
- A **synthetic** 60-record questionnaire file for demonstrating that the code runs; synthetic results are not empirical findings.
- Questionnaire field dictionaries, statistical methods, limitations and aggregate numerical reference results.
- Aggregate-only preview figures; the complete graphics pipeline can produce private participant-level figures when run locally with authorised data.
- GitHub Actions checks of the **synthetic** workflow, plus author-reported original-data validation of 17 out of 17 selected numerical checks on 11 December 2026.

## What must remain private

Do **not** publish or commit the original questionnaire CSV; original respondent-level scatterplots; influence-diagnostic files, indexed rows or raw model records; R session caches containing original data; identifying local paths or logs; or any other material from which respondents or institutions might reasonably be identified. The author's local results ZIP may contain private row-level diagnostics and local filesystem paths and **must not** be attached to a public GitHub release.

The repository's `.gitignore` excludes `data/private/` and `outputs/`, but ignore rules are only an accidental-staging safeguard. They do not apply to files already tracked, protect material copied elsewhere, or establish permission to disclose the data. Review `git status`, staged files, Git history and any release artifacts before publication.

## Access to the original data

The original individual-level questionnaire dataset is **not openly available through this repository**. An interested researcher can inspect the public source code and request information about any appropriately authorised data-access arrangements through the project's [GitHub Issues](https://github.com/EEAjaegbu/agency-theory-r-reproducibility/issues) **without posting sensitive data**. No access is promised; disclosure requires separate approval and a suitable confidentiality and re-identification assessment.

Running the public synthetic dataset tests the reproducible *workflow*, not independent reproduction of the original published p-values. Exact empirical reproduction requires an authorised copy of the original data with the prescribed 51-column order.

## Continuing safeguards

Before each release or substantive change, review the tracked files and generated figures, inspect logs and artifacts for sensitive information, check consent and data-use permissions, and ensure public claims distinguish demonstrated statistical association from causal identification.

**Software licensing is separate from data permission.** The MIT License covers the author's original software and associated original documentation subject to applicable rights; it does not grant rights to redistribute confidential questionnaire records, a journal PDF or third-party materials.
