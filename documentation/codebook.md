# Codebook

Variables in `data/processed/draft_2009_2019.csv` (2,800 rows, 29 columns; one row per drafted player, 2009–2019).

Definitions come word for word from the publisher's data dictionary, `data/raw/NFL Draft List Glossary.txt`, which matches the header tooltips in the raw files. Where the dictionary gives no definition, the entry says UNDOCUMENTED. Every value is stored as text, exactly as in the raw files, and empty cells stay empty. Ranges will be filled in after the data are inspected.

| Variable | Description | Type | Units | Allowed values / range | Source variable (raw) | Created by script | Notes |
|---|---|---|---|---|---|---|---|
| draft_year | Year of the draft the player was selected in | Whole number | Year | 2009–2019 | File name (`<year> NFL Draft.xls`) | 02_combine_draft_years.R | New. The raw tables have no year column. |
| Rnd | Round selected in draft. Supplemental draft round indicated with 'S' | Whole number | Round | 1–7 in these files (no 'S' found, 2026-12-07) | Rnd | 01 (read), 02 (stacked) | |
| Pick | Overall Selection in Draft | Whole number | Pick number | 1 to the year's last pick (253–256) | Pick | 02 | Unique within each draft year. `draft_year` + `Pick` identifies a row. |
| Tm | UNDOCUMENTED | Text | — | To be filled | Tm | 02 | |
| Pos | Position | Text (category) | — | To be filled | Pos | 02 | |
| Age | Age as of September 1 of the draft year | Whole number | Years | To be filled | Age | 02 | |
| To | Last Year | Whole number | Year | To be filled | To | 02 | Career data run to the download date (2026-11-18), so active players show 2026. |
| AP1 | First-team all-pro selections | Whole number | Count | To be filled | AP1 | 02 | Raw header group: Misc |
| PB | Pro Bowl Selections | Whole number | Count | To be filled | PB | 02 | Raw header group: Misc |
| St | Number of years as primary starter for his team at his position | Whole number | Years | To be filled | St | 02 | The publisher does not define "primary starter" (see data_provenance.md). Basis of the yes/no target. |
| wAV | Weighted Career Approximate Value. The career AV is computed by summing 100 percent of the AV of his best season, 95 percent of the AV of his next-best season, 90 percent of the AV of his third-best season, and so on | Whole number (can be negative) | AV points | To be filled | wAV | 02 | Outcome variable. AV method: data_provenance.md, section 8. |
| DrAV | Weighted AV accumulated for team that drafted this player | Whole number (can be negative) | AV points | To be filled | DrAV | 02 | |
| G | Games played | Whole number | Games | To be filled | G | 02 | |
| Cmp | Passes completed | Whole number | Count | To be filled | Cmp | 02 | Raw header group: Passing |
| Pass_Att | Passes attempted | Whole number | Count | To be filled | Att (Passing) | 02 | Renamed (step 2) |
| Pass_Yds | Yards Gained by Passing. For teams, sack yardage is deducted from this total | Whole number (can be negative) | Yards | To be filled | Yds (Passing) | 02 | Renamed (step 2) |
| Pass_TD | Passing Touchdowns | Whole number | Count | To be filled | TD (Passing) | 02 | Renamed (step 2) |
| Pass_Int | Interceptions thrown | Whole number | Count | To be filled | Int (Passing) | 02 | Renamed (step 2) |
| Rush_Att | Rushing Attempts (sacks not included in NFL) | Whole number | Count | To be filled | Att (Rushing) | 02 | Renamed (step 2) |
| Rush_Yds | Rushing Yards Gained (sack yardage is not included by NFL) | Whole number (can be negative) | Yards | To be filled | Yds (Rushing) | 02 | Renamed (step 2) |
| Rush_TD | Rushing Touchdowns | Whole number | Count | To be filled | TD (Rushing) | 02 | Renamed (step 2) |
| Rec | Receptions | Whole number | Count | To be filled | Rec | 02 | Raw header group: Receiving |
| Rec_Yds | Receiving Yards | Whole number (can be negative) | Yards | To be filled | Yds (Receiving) | 02 | Renamed (step 2) |
| Rec_TD | Receiving Touchdowns | Whole number | Count | To be filled | TD (Receiving) | 02 | Renamed (step 2) |
| Solo | Tackles. Before 1994: unofficial and inconsistently recorded from team to team. 1994-now: unofficial but consistently recorded | Whole number | Count | To be filled | Solo | 02 | |
| Def_Int | Passes intercepted on defense | Whole number | Count | To be filled | Int (second) | 02 | Renamed (step 2) |
| Sk | Sacks (official since 1982, based on play-by-play, game film and other research since 1960) | Number (half sacks occur, e.g. 0.5) | Count | To be filled | Sk | 02 | |
| College/Univ | UNDOCUMENTED | Text | — | — | College/Univ | 02 | |
| College_Stats | UNDOCUMENTED | Text | — | "College Stats" or empty | Unnamed last column | 02 | Renamed (step 2). On the publisher's page this is a link; in the file it holds only the link's text. |

**Removed from the processed table:** `Player` (player's name; UNDOCUMENTED in the data dictionary). Removed by script 02, wrangling log step 3, on 2026-12-09, because it is a personal identifier. It is still in the raw files.
