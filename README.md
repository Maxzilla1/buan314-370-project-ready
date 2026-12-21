# NFL Trading Picks and Draft Value

**Author:** Maxwell Ready
**Course:** BUAN 314-370, Final Project

An exploratory data analysis, written in R, of the career value of NFL draft picks by draft round, position group and side of the ball, with two linear regression models. Every number, table and figure can be rebuilt from the raw data by running one master script, `run_all.R`.

## Deliverables

| Deliverable | Link |
|---|---|
| Static report (PDF, LaTeX in Overleaf) | [ADD LINK: report/ PDF, not compiled yet] |
| Interactive report (GitHub Pages) | https://maxzilla1.github.io/buan314-370-project-ready/ (not published yet) |
| Presentation recording | [ADD LINK] |
| Code repository (GitHub) | https://github.com/Maxzilla1/buan314-370-project-ready |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |

## Problem statements

From [documentation/proposal.md](documentation/proposal.md), in the author's words.

| Type | Problem statement |
|---|---|
| Descriptive | An NFL general manager who has to decide whether to trade up or down needs to know how the weighted career Approximate Value (wAV, in AV points) differs based on draft round, position group, and side of the ball (offense or defense). Each player's wAV is compared with the average points for similar players who were drafted in 2009-2016. The unit is one drafted player. |
| Predictive | For each pick, a GM wants two estimates from what is known on the day of the draft: the player's predicted weighted career AV in AV points, and whether or not the player will be a starter for any team for three or more seasons (yes/no). |
| Prescriptive | Given those predictions, which picks should a GM trade away to maximize the expected total weighted AV of the team's draft class while still drafting at least the minimum number of players? |

## Data

- **Source:** Pro-Football-Reference.com (Sports Reference LLC), the NFL draft page for each year 2009–2019, `https://www.pro-football-reference.com/years/<year>/draft.htm`, plus the site's glossary as the data dictionary. One row is one drafted player: 2,800 players.
- **Files:** `data/raw/<year> NFL Draft.xls` (11 files) and `data/raw/NFL Draft List Glossary.txt`, kept exactly as downloaded. Sizes and SHA-256 checksums are in [documentation/data_provenance.md](documentation/data_provenance.md), section 6.
- **License and terms:** Sports Reference's terms welcome use of data from individual pages if Sports Reference is credited, and forbid automated access (scripts, bots, scrapers) without written permission. Its data-use page says some of its data licenses rule out redistribution, without naming which data. Details and quotes: [documentation/data_provenance.md](documentation/data_provenance.md), section 4.
- **Citation:** Provided by Pro-Football-Reference.com: View Original Table, https://www.pro-football-reference.com/years/2009/draft.htm#drafts (and the same address for each draft year 2009–2019).
- **How to obtain the data:** the raw files are included in `data/raw/`. To download them yourself (by hand; the site's terms do not allow a download script):
  1. Open the draft page for a year in a web browser, e.g. https://www.pro-football-reference.com/years/2009/draft.htm.
  2. Click **Export Data** above the draft table and choose **Get as Excel Workbook**.
  3. Rename the saved file to `<year> NFL Draft.xls` and put it in `data/raw/` unchanged. Repeat for 2009–2019.

  `scripts/01_get_raw_data.R` checks that all 11 files are present and stops with these instructions if any is missing.

## Software

| Software | Version used |
|---|---|
| R | 4.6.1 (2026-06-24) |
| RStudio | any recent version (used only to open the project and run `run_all.R`) |
| ggplot2 | 4.0.3 |
| patchwork | 1.3.2 |
| rvest | 1.0.5 |
| digest | 0.6.39 |
| farver | 2.1.2 |
| scales | 1.4.0 |

Packages that come with R (`stats`, `utils`, `grDevices`) are also used.

The exact versions of these six packages, the 28 packages they need, and renv 1.3.1 (the tool that reinstalls them) are recorded in `renv.lock` and, in plain text, in [documentation/software_versions.txt](documentation/software_versions.txt). Steps 3 and 4 below install exactly those versions. They come from Posit Public Package Manager's copy of CRAN as it was on 2026-10-11, a date on which every recorded version was CRAN's current one; on that date it has ready-made copies for R 4.6 on Mac (Apple silicon), so nothing has to be compiled. On other computers renv may need to build some packages from source code, which needs the developer tools for that system.

## How to run everything

You need only R and RStudio installed.

1. On the repository's GitHub page, click **Code → Download ZIP**, and unzip it.
2. Double-click `buan314-370-project-ready.Rproj`. RStudio opens with the project folder as its working folder.
3. In the RStudio Console, run `install.packages("renv")` and then `renv::activate()`. R restarts, and the project now keeps its packages in its own library inside the project folder.
4. In the Console, run `renv::restore()` and type `y` when it asks whether to proceed; it installs the exact package versions in `renv.lock` (once). Then run `source("run_all.R")`.
5. Wait for the line **"All 15 scripts finished"**. The rebuilt files are in `data/processed/`, `output/tables/`, `output/figures/`, `documentation/` and `report/static/`; the console lists every file each script wrote.

**If step 4 fails** (a package will not install): run `renv::deactivate()`; after R restarts, run `install.packages(c("ggplot2", "patchwork", "rvest", "digest", "farver", "scales"))` and then `source("run_all.R")`. This installs CRAN's newest versions instead of the recorded ones, and `run_all.R` lists every package whose version differs from `renv.lock` before it starts.

**Expected run time:** about 9 seconds for the first 14 scripts (measured on 2026-12-20 on the author's computer, from a clean session), plus the one-time package install in steps 3 and 4.

## Folder map

```
├── README.md                          this file
├── run_all.R                          master script: runs every numbered script in order
├── buan314-370-project-ready.Rproj    opens the project in RStudio
├── renv.lock                          exact package versions, for renv::restore()
├── CLAUDE.md                          standing rules for the AI assistant (Claude Code)
├── data/raw/                          the 11 draft tables and the glossary, exactly as downloaded; never edited
├── data/processed/                    files written by scripts 02 and 04
├── scripts/                           the numbered R scripts (table below)
├── output/tables/                     summary tables, model estimates and predictions (CSV, TXT)
├── output/figures/                    figures for the reports and slides (PNG and PDF)
├── output/figure_colors.css           the project colors for the HTML report
├── documentation/                     proposal, provenance, audit, codebook, plans, logs, postmortem
├── report/static/                     LaTeX source for Overleaf: main.tex, sections/, and the numbers,
│                                      tables, figure copies and bibliography written by script 14
├── presentation/                      slides and the link to the recording
└── docs/index.html                    the interactive report (served by GitHub Pages)
```

`scratch/` holds quick trials and is not part of the repository.

## Scripts

Run in this order by `run_all.R`, each in its own fresh R session. Built from each script's header and code on 2026-12-20.

| Order | Script | What it does | Reads | Writes | Packages |
|---|---|---|---|---|---|
| 0 | `scripts/00_figure_style.R` | Defines the project's figure theme, fixed colors and `save_figure()`; when run on its own also writes the color sheet for the HTML report and a color-vision check | `data/processed/draft_clean.csv` (counts for the sample figure) | `output/figure_colors.css`, `output/figures/style_sample.png/.pdf`, `output/figures/style_palette_cvd_check.png`, `output/tables/style_palette_cvd_check.csv` | ggplot2, scales, farver |
| 1 | `scripts/01_get_raw_data.R` | Checks that the 11 raw files are in `data/raw` (stops with download instructions if not) and records each file's size, checksum, rows and columns; never downloads | `data/raw/` | `documentation/data_provenance.md` (file-facts block only), `documentation/raw_file_manifest.csv` | digest, rvest |
| 2 | `scripts/02_combine_draft_years.R` | Stacks the 11 yearly tables into one, adds `draft_year`, removes player names, gives repeated column labels unique names; values unchanged | `data/raw/<year> NFL Draft.xls` | `data/processed/draft_2009_2019.csv` | rvest |
| 3 | `scripts/03_audit_raw_data.R` | Profiles every raw column and lists problems before cleaning | `data/raw/<year> NFL Draft.xls` | `documentation/data_audit.md` | rvest |
| 4 | `scripts/04_clean_draft_data.R` | Applies the approved cleaning steps (cleaning plan steps 1–20), each checked against its predicted count | `data/raw/` (row counts), `data/processed/draft_2009_2019.csv` | `data/processed/draft_clean.csv` | rvest |
| 5 | `scripts/05_write_codebook.R` | Writes the codebook, one row per column, with definitions quoted from the dictionary and every value checked against its rule | `data/processed/draft_clean.csv`, `data/raw/NFL Draft List Glossary.txt` | `documentation/codebook.md` | — |
| 6 | `scripts/06_validate.R` | Five tests: unique identifier, row count, numeric ranges, category values, row accounting in the wrangling log; stops if any fails | `data/processed/` (both files), `documentation/codebook.md`, `documentation/wrangling_log.md`, `data/raw/` (row counts) | nothing | rvest |
| 7 | `scripts/07_explore.R` | Summary tables for sub-questions 2, 3, 6, 9, 10, 11 and 12, and the correlation matrix with its heat map | `data/processed/` (both files), `documentation/codebook.md` | `output/tables/qNN_*.csv`, `output/tables/correlation_*.csv`, `output/figures/correlation_heatmap.png/.pdf` | via script 00 |
| 8 | `scripts/08_check_q02.R` | Three checks on sub-question 2 (players per round, position group and side, by year and by publisher label) | `data/processed/draft_clean.csv`, `documentation/codebook.md` | `output/tables/q02_check*.csv` (5 files) | — |
| 9 | `scripts/09_check_q06.R` | Four checks on sub-question 6 (halves of the period, missing as 0, medians, without active players) | `data/processed/draft_clean.csv`, `documentation/codebook.md` | `output/tables/q06_check*.csv` (4 files) | — |
| 10 | `scripts/10_check_q09.R` | Four checks on sub-question 9 (relative spread, missing as 0, without extremes, by position group) | `data/processed/draft_clean.csv`, `documentation/codebook.md` | `output/tables/q09_check*.csv` (4 files) | — |
| 11 | `scripts/11_figures.R` | The finished report figures 2, 3, 6, 9 and 10, each with the table behind it | `data/processed/draft_clean.csv`, `documentation/codebook.md` | `output/figures/figNN_*.png/.pdf`, `output/tables/figNN_*.csv` | patchwork, via script 00 |
| 12 | `scripts/12_model_candidates.R` | Evidence for candidate predictors of both targets (correlations, group averages, flags); fits nothing | `data/processed/draft_clean.csv` | `output/tables/model_candidates_*.csv` (5 files) | — |
| 13 | `scripts/13_models.R` | The two linear regressions: wAV on position group and age, and the linear probability model of `starter_3plus` on the same; estimates, equations, fit, classification table, figures and the three scenario predictions | `data/processed/draft_clean.csv`, `documentation/codebook.md` | `output/tables/model_*.csv/.txt`, `output/figures/model_*.png/.pdf` | via script 00 |
| 14 | `scripts/14_report_inputs.R` | Builds the inputs for the LaTeX report: one command per number in the text (each traced to its source file and cell, and compared with the draft), the report's tables, copies of the figures it uses, the bibliography, and the codebook and wrangling log as appendix tables | `data/processed/draft_clean.csv`, `output/tables/*.csv/.txt`, `output/figures/*.pdf`, `documentation/codebook.md`, `documentation/wrangling_log.md`, `documentation/raw_file_manifest.csv`, `renv.lock` | `report/static/numbers.tex`, `report/static/tables/*.tex`, `report/static/figures/*.pdf`, `report/static/references.bib`, `output/tables/report_numbers.csv`, `output/tables/report_key_variables.csv`, `output/tables/report_claim_checks.csv` | base R only |

"Via script 00" means the script loads `scripts/00_figure_style.R` and so needs ggplot2, scales and farver.

## Documentation

| File | What it holds |
|---|---|
| [Proposal](documentation/proposal.md) | Three problem statements and the viability scorecard |
| [Data provenance](documentation/data_provenance.md) | Where the data came from, license, citation, file checksums |
| [Data audit](documentation/data_audit.md) | What the raw data looked like before cleaning |
| [Cleaning plan](documentation/cleaning_plan.md) | Proposed cleaning steps, options and the author's decisions |
| [Wrangling log](documentation/wrangling_log.md) | One row per cleaning step, with row counts |
| [Codebook](documentation/codebook.md) | One row per variable |
| [EDA plan](documentation/eda_plan.md) | Sub-questions, expectations and findings |
| [Figure review](documentation/figure_review_7_3.md) | Review of the report figures against the course's figure standards |
| [Interactive plan](documentation/interactive_plan.md) | Plan for the figures and explorer in the HTML report |
| [Model interpretation](documentation/model_interpretation.md) | The slope interpretations for both models |
| [Software versions](documentation/software_versions.txt) | R and package versions used, and how to restore them |
| [Prompt log](documentation/prompt_log.md) | Every prompt given to the AI assistant and what came back |
| [Postmortem](documentation/postmortem.md) | Assessment of the AI assistant as a partner |

## AI-use statement

[YOURS: write your AI-use statement here, in your own words.]
