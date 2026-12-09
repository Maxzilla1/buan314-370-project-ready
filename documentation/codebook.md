# Codebook

## Analysis file: `data/processed/draft_clean.csv`

2,800 rows × 37 columns, one row per drafted player, 2009–2019. Written by `scripts/04_clean_draft_data.R` (wrangling log steps 4–21).

- **Definitions:** taken word for word from the publisher's data dictionary, `data/raw/NFL Draft List Glossary.txt`, which matches the header tooltips in the raw files. Where the dictionary gives no definition, the entry says UNDOCUMENTED. Variables created in this project are defined by how the script builds them.
- **Missing values:** a blank cell in the CSV means missing (NA). In R, read the file with `read.csv(..., na.strings = "")` so that blank text cells also become NA.
- **Ranges:** taken from the file as written on 2026-12-09.

| Variable | Description | Type | Units | Allowed values / range | Source variable (raw) | Created by script | Notes |
|---|---|---|---|---|---|---|---|
| player_id | Row identifier: draft year and pick, e.g. `2009-001` | Text | — | 2,800 unique values | draft year + Pick | 04 (plan step 1) | New. Player names do not identify a row (17 names on 35 rows). |
| draft_year | Year of the draft the player was selected in | Whole number | Year | 2009–2019 | File name (`<year> NFL Draft.xls`) | 02, 04 | |
| round | Round selected in draft. Supplemental draft round indicated with 'S' | Whole number | Round | 1–7 (no 'S' in these files) | Rnd | 04 (renamed, plan step 2; whole number, step 4) | |
| pick | Overall Selection in Draft | Whole number | Pick number | 1–256 | Pick | 04 (renamed) | Unique within each draft year. |
| team | UNDOCUMENTED | Text | — | 34 codes | Tm | 04 (renamed) | Kept as published (plan step 15): `SDG` (54 rows) and `LAC` (21), `STL` (63) and `LAR` (33) are separate codes. |
| position | Position | Text (category) | — | 22 labels | Pos | 04 (renamed) | Labels vary in detail across years (see `position_group`). |
| position_group | Position group built from `position` | Text (category) | — | QB 128; RB 256 (RB, FB); WR 348; TE 164; OL 447 (T, G, C, OL); DL 486 (DE, DT, NT, DL); LB 358 (LB, OLB, ILB); DB 567 (CB, S, DB); Special teams 46 (K, P, LS) | Pos | 04 (plan step 16) | New. The grouping was proposed in the cleaning plan and approved by the student; it is not the publisher's. |
| side | Side of the ball, built from `position_group` | Text (category) | — | Offense 1,343 (QB, RB, WR, TE, OL); Defense 1,411 (DL, LB, DB); Special teams 46 | Pos | 04 (plan step 17) | New. |
| age | Age as of September 1 of the draft year | Whole number | Years | 20–28; 23 NA | Age | 04 (renamed) | All 23 NA are players with no games recorded. |
| last_year | Last Year | Whole number | Year | 2009–2026; 242 NA | To | 04 (renamed) | Data downloaded 2026-11-18, so 2026 means still playing at download. |
| all_pro_first_team | First-team all-pro selections | Whole number | Count | 0–8 | AP1 | 04 (renamed) | |
| pro_bowls | Pro Bowl Selections | Whole number | Count | 0–12 | PB | 04 (renamed) | |
| starter_years | Number of years as primary starter for his team at his position | Whole number | Years | 0–16 | St | 04 (renamed) | The publisher does not define "primary starter" (data_provenance.md). |
| wav | Weighted Career Approximate Value. The career AV is computed by summing 100 percent of the AV of his best season, 95 percent of the AV of his next-best season, 90 percent of the AV of his third-best season, and so on | Whole number (can be negative) | AV points | −4 to 140; 242 NA | wAV | 04 (renamed) | Outcome variable. NA = no games recorded (plan step 7: kept as NA, not set to 0). 2 values are negative (plan step 9: kept). AV method: data_provenance.md, section 8. |
| drav | Weighted AV accumulated for team that drafted this player | Whole number (can be negative) | AV points | −4 to 125; 422 NA | DrAV | 04 (renamed) | 422 NA: 242 with no games, 180 with games (plan step 8). 2 rows have `drav` > `wav` (plan step 10: kept). |
| games | Games played | Whole number | Games | 0–274; 242 NA | G | 04 (renamed) | One player (2011-243) has 0 games recorded rather than blank; he is FALSE on `played_nfl_game`. |
| pass_cmp | Passes completed | Whole number | Count | 0–5,810; 242 NA | Cmp | 04 (renamed) | |
| pass_att | Passes attempted | Whole number | Count | 0–9,135; 242 NA | Att (Passing) | 04 (renamed) | |
| pass_yds | Yards Gained by Passing. For teams, sack yardage is deducted from this total | Whole number (can be negative) | Yards | −8 to 67,139; 242 NA | Yds (Passing) | 04 (renamed) | |
| pass_td | Passing Touchdowns | Whole number | Count | 0–442; 242 NA | TD (Passing) | 04 (renamed) | |
| pass_int | Interceptions thrown | Whole number | Count | 0–206; 242 NA | Int (Passing) | 04 (renamed) | |
| rush_att | Rushing Attempts (sacks not included in NFL) | Whole number | Count | 0–2,847; 242 NA | Att (Rushing) | 04 (renamed) | |
| rush_yds | Rushing Yards Gained (sack yardage is not included by NFL) | Whole number (can be negative) | Yards | −19 to 13,717; 242 NA | Yds (Rushing) | 04 (renamed) | |
| rush_td | Rushing Touchdowns | Whole number | Count | 0–132; 242 NA | TD (Rushing) | 04 (renamed) | |
| receptions | Receptions | Whole number | Count | 0–1,115; 242 NA | Rec | 04 (renamed) | |
| rec_yds | Receiving Yards | Whole number (can be negative) | Yards | −16 to 13,703; 242 NA | Yds (Receiving) | 04 (renamed) | |
| rec_td | Receiving Touchdowns | Whole number | Count | 0–121; 242 NA | TD (Receiving) | 04 (renamed) | |
| solo_tackles | Tackles. Before 1994: unofficial and inconsistently recorded from team to team. 1994-now: unofficial but consistently recorded | Whole number | Count | 1–1,172; 960 NA | Solo | 04 (renamed) | No zeros are recorded; NA probably means none, but the dictionary does not say (plan step 13: kept as NA). |
| def_int | Passes intercepted on defense | Whole number | Count | 1–41; 2,169 NA | Int (second) | 04 (renamed) | Same as `solo_tackles`. |
| sacks | Sacks (official since 1982, based on play-by-play, game film and other research since 1960) | Number (half sacks occur) | Count | 0.5–139.5; 1,954 NA | Sk | 04 (renamed) | Same as `solo_tackles`. |
| college | UNDOCUMENTED | Text | — | 256 names; 2 NA | College/Univ | 04 (renamed; 2 blanks marked NA, plan step 12) | |
| comparison_period | TRUE if drafted 2009–2016 | TRUE/FALSE | — | TRUE 2,037; FALSE 763 | draft_year | 04 (plan step 5) | New. The players used to build `group_avg_wav`. |
| played_in_2026 | TRUE if `last_year` is 2026 | TRUE/FALSE | — | TRUE 315; FALSE 2,485 | To | 04 (plan step 6) | New. Careers still going at download, so their `wav` is not final. |
| played_nfl_game | TRUE if the publisher records more than 0 games for the player | TRUE/FALSE | — | TRUE 2,557; FALSE 243 | G | 04 (plan step 7) | New. FALSE = the 242 with blank `games` and `wav`, plus player 2011-243 (0 games, `wav` 0), counted FALSE by the student's decision on 2026-12-09. |
| group_n | Number of 2009–2016 players with a `wav` in the same round and position group | Whole number | Players | 1–62 | — | 04 (plan step 18) | New. The count behind `group_avg_wav`. 11 of the 63 round × group combinations have fewer than 10 players; 1 (round 1 special teams) has none and no player falls in it. |
| group_avg_wav | Average `wav` of 2009–2016 players in the same round and position group | Number | AV points | 0 to 48.67 | wAV | 04 (plan step 18) | New. Players with NA `wav` are not in the average. |
| wav_vs_group | `wav` minus `group_avg_wav` | Number | AV points | −45.67 to 108.63; 242 NA | wAV | 04 (plan step 18) | New. NA where `wav` is NA. |

**Removed:**
- `Player` (player's name; UNDOCUMENTED). Removed by script 02 (wrangling log step 3) because it is a personal identifier.
- `College_Stats` (unnamed raw column holding the text "College Stats"; UNDOCUMENTED). Removed by script 04 (wrangling log step 17, plan step 14).

Both are still in the raw files.

## Intermediate file: `data/processed/draft_2009_2019.csv`

The 11 raw tables stacked by `scripts/02_combine_draft_years.R` (wrangling log steps 1–3): 2,800 rows × 29 columns, every value stored as text exactly as in the raw files. It uses the publisher's labels, with repeated labels made unique (`Pass_Att`, `Rush_Yds`, `Def_Int`, …, `College_Stats`). Script 04 reads it; analysis should use `draft_clean.csv`.
