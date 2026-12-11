For a first RStudio run, use the one-click `START_HERE.R` launcher. It locates the extracted repository automatically.

# How to publish the project on GitHub (after author approval)

## Step 1 — review and run

- Download the ZIP and unzip it locally.
- Install R plus `ggplot2`.
- Run the demo with `Rscript run_all.R --mode=demo --B=1000`.
- Privately place the real questionnaire CSV inside `data/private/` and run original mode with `--B=10000`.
- Confirm `outputs/original/tables/15_validation_checks.csv` has all checks passing.
- Open at least the correlation, forest, mediation, governance and diagnostic figures; verify labels and panels.
- Decide whether to share any additional **aggregate-only** result tables/figures.

## Step 2 — authorize publication decisions

Agree on GitHub account, repository name, visibility, license, code copyright owner, and data-access statement. The archive does not contain an active code license until this choice is made.

## Step 3 — create a public repository (example)

Suggested repository name: `agency-theory-r-reproducibility`

Suggested description: `R reproduction of Ajaegbu (2026): agency theory, internal audit, governance, mediation, HC3 and eligibility sensitivity.`

Create an empty repository on GitHub. Do **not** initialize it with a second README or .gitignore, since both are already present in this archive.

## Step 4 — upload with Git

From the unzipped folder, after checking that `data/private/` and `outputs/` are ignored:

```bash
git init
git add .
git status
git commit -m "Initial R reproducibility release"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/agency-theory-r-reproducibility.git
git push -u origin main
```

Replace `YOUR-USERNAME` with your actual GitHub username. **This URL is illustrative and is not an existing repository link.**

Before `git commit`, review `git status` and `git diff --cached --stat` for unexpected tracked files. Never use `git add -f` on participant-level responses.

## Step 5 — after publishing

- Confirm README instructions work by cloning the public repo into a new folder.
- Add a GitHub release such as `v1.0.0` only after R code execution and license approval.
- Use the article DOI for academic citation. A repository DOI, if desired, would require an additional archival service such as Zenodo and should not be invented.
- Update dependency versions and reproducibility notes when changes occur.
- Disclose the paper's exploratory, non-causal design and the confidential-data restriction.
