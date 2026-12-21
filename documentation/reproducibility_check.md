# Reproducibility check: fresh copy from GitHub

**Date:** 2026-12-20. **Copy tested:** the ZIP of branch `main` at commit `0be161b`, downloaded from GitHub into a new temporary folder outside the project. Nothing was copied from the working folder into it.

## What was done

1. Downloaded `main.zip` from GitHub and unzipped it (copy 1).
2. Restored packages as the README's Software section says: `renv::restore()`, answering Yes to activate the project. **This failed** (problem 1).
3. Unzipped a second, untouched copy (copy 2) from the same ZIP and followed the README's five run steps. Step 3 (`install.packages(...)`) was not run, because the six packages were already installed on this computer at exactly the recorded versions (checked); running it would have installed newer versions (problem 2). Step 4 (`source("run_all.R")`) was run from the project folder in a clean R session.
4. The run finished: "All 14 scripts finished in 9.2 seconds. 78 distinct files written." (9.51 s wall clock.)
5. Compared all 78 files the run writes with the same files in the project: 66 match byte for byte, all 10 PDFs match except for the creation date stamped inside them, and 2 documentation files differ.

Summary by group (78 files):

| Group | Files | Identical | Same except PDF date | Different |
|---|---|---|---|---|
| Processed data | 2 | 2 | 0 | 0 |
| Tables | 50 | 50 | 0 | 0 |
| Figures | 21 | 11 | 10 | 0 |
| Other files the run writes | 5 | 3 | 0 | 2 |
| **Total** | **78** | **66** | **10** | **2** |

## Problems found (nothing has been fixed)

1. **`renv::restore()` fails on this computer.** Ten packages did not install: S7, curl, openssl and vctrs failed to build, and ggplot2, httr, patchwork, pillar, rvest and tibble failed because they need those four. renv then rolled back all 24 it had installed. Two causes together:
   - The recorded versions of those four packages (S7 0.2.2, curl 8.0.0, openssl 2.4.2, vctrs 0.7.3) are no longer CRAN's current versions, so CRAN has no ready-made Mac copies of them and renv has to build them from source code.
   - Building from source fails on this Mac because its developer tools do not match: the Command Line Tools are version 26.6 and the macOS SDK they use is version 27.0, and the linker stops with "unknown architecture". A reader whose computer can build R packages from source might succeed; that was not tested.
2. **The README gives two routes that install different versions.** The five run steps use `install.packages(...)`, which installs CRAN's newest versions; the Software section uses `renv::restore()`, which installs the recorded ones. On 2026-12-20, 7 of the 34 recorded packages already have newer versions on CRAN: ggplot2 4.0.3 → 4.0.5, rvest 1.0.5 → 1.1.0, S7 0.2.2 → 1.0.1, curl 8.0.0 → 8.3.0, openssl 2.4.2 → 3.0.0, vctrs 0.7.3 → 0.7.4, selectr 0.8-0 → 0.8-1. Whether the newer versions change any output was not tested.
3. **After a failed restore, the master script cannot run in that copy.** Answering Yes to activate the project makes every R session in the folder use the project's own package library. With the restore failed, that library is empty, so `source("run_all.R")` stops at its package check with "Install these packages first" and writes nothing.
4. **Two documentation files differ: the raw files' download dates are lost.** `documentation/data_provenance.md` and `documentation/raw_file_manifest.csv` show the download date of each raw file as "not recorded" (NA in the CSV) instead of the 2026-11-18 dates in the project. Script 01 reads those dates from macOS file information that a browser attaches when it saves a file, and a ZIP from GitHub does not carry it. Running the scripts in a fresh copy therefore overwrites the committed dates. The file names, sizes, checksums (SHA-256) and row counts all match.
5. **"Last checked" in `data_provenance.md` changes on every run.** It records when script 01 ran, so it can never match (fresh copy 20:16:58 PST, project 20:08:26 PST). This is the design, but it makes that file differ after every run.
6. **The failed restore left files outside the temporary folder.** renv saved the packages it downloaded in its cache, `~/Library/Caches/org.R-project.R/R/renv` (28 MB). Nothing was installed into the R library the project normally uses.

## Every output file

| # | Output file | Group | Fresh copy matches? |
|---|---|---|---|
| 1 | `data/processed/draft_2009_2019.csv` | Processed data | Yes, byte for byte |
| 2 | `data/processed/draft_clean.csv` | Processed data | Yes, byte for byte |
| 3 | `output/tables/correlation_before_vs_after_cleaning.csv` | Tables | Yes, byte for byte |
| 4 | `output/tables/correlation_matrix.csv` | Tables | Yes, byte for byte |
| 5 | `output/tables/correlation_pairs_0.2_or_more.csv` | Tables | Yes, byte for byte |
| 6 | `output/tables/correlation_rows_used.csv` | Tables | Yes, byte for byte |
| 7 | `output/tables/fig02_players_by_round_and_group.csv` | Tables | Yes, byte for byte |
| 8 | `output/tables/fig03_wav_by_round.csv` | Tables | Yes, byte for byte |
| 9 | `output/tables/fig06_group_avg_wav_heatmap.csv` | Tables | Yes, byte for byte |
| 10 | `output/tables/fig09_spread_and_cv_by_round.csv` | Tables | Yes, byte for byte |
| 11 | `output/tables/fig10_round_to_round_change_by_group.csv` | Tables | Yes, byte for byte |
| 12 | `output/tables/model_candidates_categorical_summary.csv` | Tables | Yes, byte for byte |
| 13 | `output/tables/model_candidates_categorical.csv` | Tables | Yes, byte for byte |
| 14 | `output/tables/model_candidates_columns_flagged.csv` | Tables | Yes, byte for byte |
| 15 | `output/tables/model_candidates_numeric.csv` | Tables | Yes, byte for byte |
| 16 | `output/tables/model_candidates_pairs.csv` | Tables | Yes, byte for byte |
| 17 | `output/tables/model_scenario_predictions.csv` | Tables | Yes, byte for byte |
| 18 | `output/tables/model_scenario_worked.csv` | Tables | Yes, byte for byte |
| 19 | `output/tables/model_starter_classification.csv` | Tables | Yes, byte for byte |
| 20 | `output/tables/model_starter_equation.txt` | Tables | Yes, byte for byte |
| 21 | `output/tables/model_starter_estimates.csv` | Tables | Yes, byte for byte |
| 22 | `output/tables/model_starter_fit.csv` | Tables | Yes, byte for byte |
| 23 | `output/tables/model_starter_rows_left_out.csv` | Tables | Yes, byte for byte |
| 24 | `output/tables/model_wav_equation.txt` | Tables | Yes, byte for byte |
| 25 | `output/tables/model_wav_estimates.csv` | Tables | Yes, byte for byte |
| 26 | `output/tables/model_wav_fit.csv` | Tables | Yes, byte for byte |
| 27 | `output/tables/model_wav_rows_left_out.csv` | Tables | Yes, byte for byte |
| 28 | `output/tables/model_wav_worked_rows.csv` | Tables | Yes, byte for byte |
| 29 | `output/tables/q02_check1_round_by_year.csv` | Tables | Yes, byte for byte |
| 30 | `output/tables/q02_check2_db_labels_by_year.csv` | Tables | Yes, byte for byte |
| 31 | `output/tables/q02_check2_publisher_labels.csv` | Tables | Yes, byte for byte |
| 32 | `output/tables/q02_check3_group_by_year.csv` | Tables | Yes, byte for byte |
| 33 | `output/tables/q02_check3_side_by_year.csv` | Tables | Yes, byte for byte |
| 34 | `output/tables/q02_players_by_round_group_side.csv` | Tables | Yes, byte for byte |
| 35 | `output/tables/q03_round1_vs_round7.csv` | Tables | Yes, byte for byte |
| 36 | `output/tables/q03_wav_by_round.csv` | Tables | Yes, byte for byte |
| 37 | `output/tables/q06_check1_halves.csv` | Tables | Yes, byte for byte |
| 38 | `output/tables/q06_check2_missing_as_zero.csv` | Tables | Yes, byte for byte |
| 39 | `output/tables/q06_check3_medians.csv` | Tables | Yes, byte for byte |
| 40 | `output/tables/q06_check4_without_active_2026.csv` | Tables | Yes, byte for byte |
| 41 | `output/tables/q06_wav_by_round_and_group.csv` | Tables | Yes, byte for byte |
| 42 | `output/tables/q09_check1_relative_spread.csv` | Tables | Yes, byte for byte |
| 43 | `output/tables/q09_check2_missing_as_zero.csv` | Tables | Yes, byte for byte |
| 44 | `output/tables/q09_check3_without_5_extremes.csv` | Tables | Yes, byte for byte |
| 45 | `output/tables/q09_check4_sd_by_round_and_group.csv` | Tables | Yes, byte for byte |
| 46 | `output/tables/q09_spread_vs_group_by_round.csv` | Tables | Yes, byte for byte |
| 47 | `output/tables/q10_round_to_round_change_by_group.csv` | Tables | Yes, byte for byte |
| 48 | `output/tables/q11_left_out_of_averages.csv` | Tables | Yes, byte for byte |
| 49 | `output/tables/q11_not_played_by_group.csv` | Tables | Yes, byte for byte |
| 50 | `output/tables/q11_not_played_by_round.csv` | Tables | Yes, byte for byte |
| 51 | `output/tables/q12_wav_by_draft_year.csv` | Tables | Yes, byte for byte |
| 52 | `output/tables/style_palette_cvd_check.csv` | Tables | Yes, byte for byte |
| 53 | `output/figures/correlation_heatmap.pdf` | Figures | Yes, except the creation date stamped inside the PDF |
| 54 | `output/figures/correlation_heatmap.png` | Figures | Yes, byte for byte |
| 55 | `output/figures/fig02_players_by_round_and_group.pdf` | Figures | Yes, except the creation date stamped inside the PDF |
| 56 | `output/figures/fig02_players_by_round_and_group.png` | Figures | Yes, byte for byte |
| 57 | `output/figures/fig03_wav_by_round.pdf` | Figures | Yes, except the creation date stamped inside the PDF |
| 58 | `output/figures/fig03_wav_by_round.png` | Figures | Yes, byte for byte |
| 59 | `output/figures/fig06_group_avg_wav_heatmap.pdf` | Figures | Yes, except the creation date stamped inside the PDF |
| 60 | `output/figures/fig06_group_avg_wav_heatmap.png` | Figures | Yes, byte for byte |
| 61 | `output/figures/fig09_spread_and_cv_by_round.pdf` | Figures | Yes, except the creation date stamped inside the PDF |
| 62 | `output/figures/fig09_spread_and_cv_by_round.png` | Figures | Yes, byte for byte |
| 63 | `output/figures/fig10_round_to_round_change_by_group.pdf` | Figures | Yes, except the creation date stamped inside the PDF |
| 64 | `output/figures/fig10_round_to_round_change_by_group.png` | Figures | Yes, byte for byte |
| 65 | `output/figures/model_starter_predicted_probability.pdf` | Figures | Yes, except the creation date stamped inside the PDF |
| 66 | `output/figures/model_starter_predicted_probability.png` | Figures | Yes, byte for byte |
| 67 | `output/figures/model_wav_errors_vs_predicted.pdf` | Figures | Yes, except the creation date stamped inside the PDF |
| 68 | `output/figures/model_wav_errors_vs_predicted.png` | Figures | Yes, byte for byte |
| 69 | `output/figures/model_wav_predicted_vs_actual.pdf` | Figures | Yes, except the creation date stamped inside the PDF |
| 70 | `output/figures/model_wav_predicted_vs_actual.png` | Figures | Yes, byte for byte |
| 71 | `output/figures/style_palette_cvd_check.png` | Figures | Yes, byte for byte |
| 72 | `output/figures/style_sample.pdf` | Figures | Yes, except the creation date stamped inside the PDF |
| 73 | `output/figures/style_sample.png` | Figures | Yes, byte for byte |
| 74 | `documentation/codebook.md` | Other files the run writes | Yes, byte for byte |
| 75 | `documentation/data_audit.md` | Other files the run writes | Yes, byte for byte |
| 76 | `documentation/data_provenance.md` | Other files the run writes | **No**, see problems 4 and 5 |
| 77 | `documentation/raw_file_manifest.csv` | Other files the run writes | **No**, see problem 4 |
| 78 | `output/figure_colors.css` | Other files the run writes | Yes, byte for byte |
