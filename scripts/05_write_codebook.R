# 05_write_codebook.R
# Writes documentation/codebook.md: one row per column of data/processed/draft_clean.csv.
#
# Read only for data: reads data/processed/draft_clean.csv and the publisher's data
# dictionary (data/raw/NFL Draft List Glossary.txt); changes no data file.
# - Definitions are quoted from the dictionary, with the line they come from. Publisher
#   columns the dictionary does not define say UNDOCUMENTED, and their label is left blank
#   for the student. Columns created in this project say so.
# - Type, observed values and share missing are computed from the processed file.
# - "Allowed" is the stated rule for each column; the script tests every value against it
#   and lists any that fall outside.
# Run from the project folder:  Rscript scripts/05_write_codebook.R

if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")
data_path <- "data/processed/draft_clean.csv"
dict_path <- "data/raw/NFL Draft List Glossary.txt"
out_path  <- "documentation/codebook.md"

d <- read.csv(data_path, check.names = FALSE, na.strings = "")
n <- nrow(d)
dict <- sub("^﻿", "", readLines(dict_path, warn = FALSE, encoding = "UTF-8"))

# Quote dictionary lines a..b and say where they are.
q <- function(a, b = a, section = NULL) {
  txt <- paste(trimws(dict[a:b]), collapse = " ")
  txt <- sub("^[^ ]+ -- ", "", txt)                       # drop the "Label -- " prefix
  where <- if (a == b) sprintf("line %d", a) else sprintf("lines %d–%d", a, b)
  if (!is.null(section)) where <- paste0(where, ", section \"", section, "\"")
  sprintf("\"%s\" (dictionary %s)", txt, where)
}
UNDOC   <- "UNDOCUMENTED (not in the publisher's dictionary)"
CREATED <- "Not in the publisher's dictionary: created in this project (see How transformed)"

seasons <- d$last_year - d$draft_year + 1
whole   <- function(x) x == round(x)
picks_in_year <- ave(d$pick, d$draft_year, FUN = length)
group_of <- c(QB = "QB", RB = "RB", FB = "RB", WR = "WR", TE = "TE", T = "OL", G = "OL", C = "OL", OL = "OL",
              DE = "DL", DT = "DL", NT = "DL", DL = "DL", LB = "LB", OLB = "LB", ILB = "LB",
              CB = "DB", S = "DB", DB = "DB", K = "Special teams", P = "Special teams", LS = "Special teams")
side_of <- c(QB = "Offense", RB = "Offense", WR = "Offense", TE = "Offense", OL = "Offense",
             DL = "Defense", LB = "Defense", DB = "Defense", `Special teams` = "Special teams")
s04 <- "script 04"

# One entry per column: label, definition, units, allowed (text), ok (TRUE where a value
# meets the rule; missing values are not tested), raw column(s), transformation, notes.
V <- list(
  player_id = list("Player ID (draft year and pick)", CREATED, "—", "Text `YYYY-NNN` = draft year and 3-digit pick; unique",
    function(x) grepl("^20[0-9]{2}-[0-9]{3}$", x) & x == sprintf("%d-%03d", d$draft_year, d$pick) & !duplicated(x),
    "File name (year) + Pick (raw column 2)", paste(s04, "plan step 1: built from draft year and pick"),
    "Player names do not identify a row (17 names on 35 rows), so this ID replaces them."),
  draft_year = list("Draft year", "Not in the publisher's dictionary: taken from each file name (`<year> NFL Draft.xls`)", "Year",
    "2009–2019", function(x) x %in% 2009:2019, "File name", "Script 02: added from the file name; script 04 step 3: text → number", ""),
  round = list("Draft round", q(1, 2), "Round", "Whole number 1–7 (the dictionary also allows 'S' for a supplemental round)",
    function(x) x %in% 1:7, "Rnd (raw column 1)", paste(s04, "steps 2–4: renamed; text → whole number"), "No 'S' rounds occur in these files."),
  pick = list("Overall pick number", q(3), "Pick number", "Whole number from 1 to the number of picks in that draft year; unique within a year",
    function(x) whole(x) & x >= 1 & x <= picks_in_year & !duplicated(paste(d$draft_year, x)),
    "Pick (raw column 2)", paste(s04, "steps 2–3: renamed; text → whole number"), ""),
  team = list("", UNDOC, "—", "Three capital letters (publisher's team code)", function(x) grepl("^[A-Z]{3}$", x),
    "Tm (raw column 3)", paste(s04, "step 2: renamed; step 15: codes kept as published"),
    "Relocated teams keep separate codes: SDG (2009–2016) and LAC (2017–2019); STL (2009–2015) and LAR (2016–2019)."),
  position = list("Position (publisher's label)", q(4), "—", "One of the publisher's 22 labels listed in Observed",
    function(x) x %in% names(group_of), "Pos (raw column 5)", paste(s04, "step 2: renamed; values unchanged"),
    "Labels change detail across years (e.g. DB 2009–2017; CB and S from 2015). Use `position_group` to compare."),
  position_group = list("Position group", CREATED, "—", "QB, RB, WR, TE, OL, DL, LB, DB, Special teams; must match the mapping from `position`",
    function(x) x == unname(group_of[d$position]), "Pos (raw column 5)",
    paste(s04, "plan step 16: RB = RB, FB; OL = T, G, C, OL; DL = DE, DT, NT, DL; LB = LB, OLB, ILB; DB = CB, S, DB; Special teams = K, P, LS; QB, WR, TE unchanged"),
    "The grouping was proposed in the cleaning plan and approved by the student; it is not the publisher's."),
  side = list("Side of the ball", CREATED, "—", "Offense, Defense, Special teams; must match `position_group`",
    function(x) x == unname(side_of[d$position_group]), "Pos (raw column 5)",
    paste(s04, "plan step 17: Offense = QB, RB, WR, TE, OL; Defense = DL, LB, DB; Special teams = Special teams"), ""),
  age = list("Age on September 1 of the draft year", q(5), "Years", "Whole number 20–30 (plausibility range set in the data audit; the dictionary gives none)",
    function(x) whole(x) & x >= 20 & x <= 30, "Age (raw column 6)", paste(s04, "steps 2–3: renamed; text → whole number; blank → NA (step 11)"),
    "Every missing age belongs to a player with no games recorded."),
  last_year = list("Last season played", q(6), "Year", "Whole number from the draft year to 2026 (download year)",
    function(x) whole(x) & x >= d$draft_year & x <= 2026, "To (raw column 7)", paste(s04, "steps 2–3: renamed; text → whole number; blank → NA"),
    "Data downloaded 2026-11-18, so 2026 means the player was still playing (see `played_in_2026`)."),
  all_pro_first_team = list("First-team All-Pro selections", q(8, 8, "Misc"), "Selections", "Whole number from 0 to the seasons since the draft",
    function(x) whole(x) & x >= 0 & (is.na(seasons) | x <= seasons), "AP1 (raw column 8)", paste(s04, "steps 2–3: renamed; text → whole number"), ""),
  pro_bowls = list("Pro Bowl selections", q(9, 9, "Misc"), "Selections", "Whole number from 0 to the seasons since the draft",
    function(x) whole(x) & x >= 0 & (is.na(seasons) | x <= seasons), "PB (raw column 9)", paste(s04, "steps 2–3: renamed; text → whole number"), ""),
  starter_years = list("Seasons as primary starter", q(10), "Seasons", "Whole number from 0 to the seasons since the draft",
    function(x) whole(x) & x >= 0 & (is.na(seasons) | x <= seasons), "St (raw column 10)", paste(s04, "steps 2–3: renamed; text → whole number"),
    "The publisher does not define \"primary starter\" (data_provenance.md)."),
  wav = list("Weighted career Approximate Value", q(12, 18, "Approx Val"), "AV points", "Whole number (the dictionary states no range)",
    whole, "wAV (raw column 11)", paste(s04, "steps 2–3: renamed; text → whole number; blank kept as NA (step 7)"),
    "Outcome variable. Missing = no games recorded. 2 values are below 0 (2012-185 QB, 2014-229 K); the AV methodology page says kicker and punter AV is adjusted up or down from league average but does not say whether AV can fall below 0. Line 13 refers to the site glossary for the AV method (data_provenance.md, section 8)."),
  drav = list("Approximate Value for the team that drafted him", q(19, 19, "Approx Val"), "AV points", "Whole number (the dictionary states no range)",
    whole, "DrAV (raw column 12)", paste(s04, "steps 2–3: renamed; text → whole number; blank kept as NA (step 8)"),
    "3 values are below 0 (2012-185, 2014-229, 2018-167); see `wav`. 2 rows have `drav` above `wav` (2011-120, 2013-073), kept as published (plan step 10)."),
  games = list("Games played", q(21, 21, "Games"), "Games", "Whole number ≥ 0", function(x) whole(x) & x >= 0,
    "G (raw column 13)", paste(s04, "steps 2–3: renamed; text → whole number; blank → NA"), "One player (2011-243) has 0 games recorded rather than blank."),
  pass_cmp = list("Passes completed", q(23, 23, "Passing"), "Passes", "Whole number from 0 to `pass_att`",
    function(x) whole(x) & x >= 0 & (is.na(d$pass_att) | x <= d$pass_att), "Cmp (raw column 14)", paste(s04, "steps 2–3: renamed; text → whole number; blank → NA"), ""),
  pass_att = list("Passes attempted", q(24, 24, "Passing"), "Passes", "Whole number ≥ 0", function(x) whole(x) & x >= 0,
    "Att, first of two (raw column 15, under \"Passing\")", paste("Script 02: named Pass_Att;", s04, "steps 2–3: renamed; text → whole number"), ""),
  pass_yds = list("Passing yards", q(25, 26, "Passing"), "Yards", "Whole number (the dictionary states no range)", whole,
    "Yds, first of three (raw column 16, under \"Passing\")", paste("Script 02: named Pass_Yds;", s04, "steps 2–3"), ""),
  pass_td = list("Passing touchdowns", q(27, 27, "Passing"), "Touchdowns", "Whole number ≥ 0", function(x) whole(x) & x >= 0,
    "TD, first of three (raw column 17, under \"Passing\")", paste("Script 02: named Pass_TD;", s04, "steps 2–3"), ""),
  pass_int = list("Interceptions thrown", q(28, 28, "Passing"), "Interceptions", "Whole number ≥ 0", function(x) whole(x) & x >= 0,
    "Int, first of two (raw column 18, under \"Passing\")", paste("Script 02: named Pass_Int;", s04, "steps 2–3"), ""),
  rush_att = list("Rushing attempts", q(30, 30, "Rushing"), "Attempts", "Whole number ≥ 0", function(x) whole(x) & x >= 0,
    "Att, second of two (raw column 19, under \"Rushing\")", paste("Script 02: named Rush_Att;", s04, "steps 2–3"), ""),
  rush_yds = list("Rushing yards", q(31, 31, "Rushing"), "Yards", "Whole number (the dictionary states no range)", whole,
    "Yds, second of three (raw column 20, under \"Rushing\")", paste("Script 02: named Rush_Yds;", s04, "steps 2–3"), ""),
  rush_td = list("Rushing touchdowns", q(32, 32, "Rushing"), "Touchdowns", "Whole number ≥ 0", function(x) whole(x) & x >= 0,
    "TD, second of three (raw column 21, under \"Rushing\")", paste("Script 02: named Rush_TD;", s04, "steps 2–3"), ""),
  receptions = list("Receptions", q(34, 34, "Receiving"), "Catches", "Whole number ≥ 0", function(x) whole(x) & x >= 0,
    "Rec (raw column 22)", paste(s04, "steps 2–3: renamed; text → whole number; blank → NA"), ""),
  rec_yds = list("Receiving yards", q(35, 35, "Receiving"), "Yards", "Whole number (the dictionary states no range)", whole,
    "Yds, third of three (raw column 23, under \"Receiving\")", paste("Script 02: named Rec_Yds;", s04, "steps 2–3"), ""),
  rec_td = list("Receiving touchdowns", q(36, 36, "Receiving"), "Touchdowns", "Whole number from 0 to `receptions`",
    function(x) whole(x) & x >= 0 & (is.na(d$receptions) | x <= d$receptions),
    "TD, third of three (raw column 24, under \"Receiving\")", paste("Script 02: named Rec_TD;", s04, "steps 2–3"), ""),
  solo_tackles = list("Solo tackles", q(38, 40, "Tackles"), "Tackles", "Whole number ≥ 0", function(x) whole(x) & x >= 0,
    "Solo (raw column 25)", paste(s04, "steps 2–3: renamed; text → whole number; blank kept as NA (step 13)"),
    "No zeros are recorded. Missing probably means none, but the dictionary does not say."),
  def_int = list("Interceptions made on defense", q(42, 42, "Def Interceptions"), "Interceptions", "Whole number ≥ 0", function(x) whole(x) & x >= 0,
    "Int, second of two (raw column 26)", paste("Script 02: named Def_Int;", s04, "steps 2–3; blank kept as NA (step 13)"), "As for `solo_tackles`."),
  sacks = list("Sacks", q(43, 45, "Def Interceptions"), "Sacks", "Number ≥ 0 in steps of 0.5 (half sacks appear in the data; the dictionary does not explain them)",
    function(x) x >= 0 & whole(2 * x), "Sk (raw column 27)", paste(s04, "steps 2–3: renamed; text → number; blank kept as NA (step 13)"),
    "As for `solo_tackles`. The dictionary lists Sk under \"Def Interceptions\"."),
  college = list("", UNDOC, "—", "Text (publisher's school name)", function(x) nchar(x) > 0,
    "College/Univ (raw column 28)", paste(s04, "step 2: renamed; step 12: 2 blanks → NA"), "Names abbreviate \"St.\" in most cases; no school appears under two spellings (data audit)."),
  comparison_period = list("Drafted 2009–2016 (comparison group)", CREATED, "—", "TRUE when `draft_year` ≤ 2016, otherwise FALSE",
    function(x) x == (d$draft_year <= 2016), "File name (year)", paste(s04, "plan step 5"), "The players used to build `group_avg_wav`. Coded 1 = TRUE, 0 = FALSE in the correlation matrix (script 07)."),
  played_in_2026 = list("Still playing in 2026", CREATED, "—", "TRUE when `last_year` = 2026, otherwise FALSE",
    function(x) x == (!is.na(d$last_year) & d$last_year == 2026), "To (raw column 7)", paste(s04, "plan step 6"), "Their `wav` is not final. Coded 1 = TRUE, 0 = FALSE in the correlation matrix (script 07)."),
  played_nfl_game = list("Played at least one NFL game", CREATED, "—", "TRUE when `games` > 0, otherwise FALSE",
    function(x) x == (!is.na(d$games) & d$games > 0), "G (raw column 13)", paste(s04, "plan step 7"),
    "FALSE = 242 players with no games recorded, plus 2011-243 (0 games), by the student's decision of 2026-12-09. Coded 1 = TRUE, 0 = FALSE in the correlation matrix (script 07)."),
  group_n = list("Number of players behind the group average", CREATED, "Players", "Whole number ≥ 0; must equal the count of 2009–2016 players with a `wav` in the same round and position group",
    function(x) x == ave(as.numeric(d$comparison_period & !is.na(d$wav)), d$round, d$position_group, FUN = sum),
    "Rnd, Pos, wAV", paste(s04, "plan step 18"), "11 of the 63 round × position-group combinations have fewer than 10 players."),
  group_avg_wav = list("Average wAV of similar players (same round and position group, drafted 2009–2016)", CREATED, "AV points",
    "Number; must equal the average `wav` of the players counted in `group_n`",
    function(x) abs(x - ave(ifelse(d$comparison_period, d$wav, NA), d$round, d$position_group, FUN = function(v) mean(v, na.rm = TRUE))) < 1e-9,
    "Rnd, Pos, wAV", paste(s04, "plan step 18"), "Players with missing `wav` are left out of the average."),
  wav_vs_group = list("wAV minus the similar-player average", CREATED, "AV points", "Number; must equal `wav` − `group_avg_wav`",
    function(x) abs(x - (d$wav - d$group_avg_wav)) < 1e-9, "wAV, Rnd, Pos", paste(s04, "plan step 18"), "Missing where `wav` is missing."),
  starter_3plus = list("Primary starter in 3 or more seasons (1 = yes, 0 = no)", CREATED, "—",
    "Whole number 0–1; 1 when `starter_years` ≥ 3, otherwise 0",
    function(x) x == as.integer(d$starter_years >= 3), "St (raw column 10)",
    paste(s04, "plan step 19: 1 when `starter_years` is 3 or more, otherwise 0"),
    "Yes-or-no target, defined by the student on 2026-12-20 (first as more than 3 seasons, changed the same day to 3 or more). Coded 1 = yes (3 or more seasons as primary starter), 0 = no (0–2 seasons). Used as 1/0 in the correlation matrix (script 07).")
)

# ---- Verify: one codebook row per column, in the same order ----------------------------
if (!identical(names(V), names(d)))
  stop("Codebook entries do not match the file's columns: ",
       paste(setdiff(union(names(V), names(d)), intersect(names(V), names(d))), collapse = ", "))

# ---- Computed parts ----------------------------------------------------------------------
type_of <- function(x) switch(class(x)[1], integer = "Whole number", numeric = "Number",
                              logical = "TRUE/FALSE", character = "Text", class(x)[1])
big <- function(z) format(z, big.mark = ",", scientific = FALSE, trim = TRUE)
observed <- function(v, x) {
  if (is.logical(x)) return(sprintf("TRUE %s; FALSE %s", big(sum(x, na.rm = TRUE)), big(sum(!x, na.rm = TRUE))))
  if (is.numeric(x)) {
    r <- range(x, na.rm = TRUE)
    f <- if (v %in% c("draft_year", "last_year")) as.character else if (is.integer(x)) big else function(z) formatC(z, format = "f", digits = 2, big.mark = ",")
    return(sprintf("%s to %s", f(r[1]), f(r[2])))
  }
  u <- table(x)
  if (v == "player_id") return(sprintf("%s distinct, %s to %s", big(length(u)), min(x), max(x)))
  if (length(u) <= 25) { u <- sort(u, decreasing = TRUE); return(paste(sprintf("%s %s", names(u), big(as.integer(u))), collapse = "; ")) }
  sprintf("%s distinct values", big(length(u)))
}
cell <- function(s) gsub("\\|", "\\\\|", s)

rows <- character(0); outside <- list()
for (v in names(d)) {
  e <- V[[v]]; x <- d[[v]]; miss <- sum(is.na(x))
  ok <- e[[5]](x); bad <- which(!is.na(x) & !(ok %in% TRUE))
  if (length(bad)) outside[[v]] <- bad
  rows <- c(rows, paste0("| ", paste(cell(c(
    paste0("`", v, "`"), e[[1]], e[[2]], type_of(x), e[[3]], e[[4]], observed(v, x),
    sprintf("%s (%.1f%%)", big(miss), 100 * miss / n), e[[6]], e[[7]], e[[8]])), collapse = " | "), " |"))
}

check_lines <- if (length(outside) == 0) "No variable has an observed value outside its stated allowed values." else
  unlist(lapply(names(outside), function(v) sprintf("- `%s`: %d value(s) outside, e.g. rows %s",
    v, length(outside[[v]]), paste(d$player_id[head(outside[[v]], 3)], collapse = ", "))))

out <- c("# Codebook", "",
  sprintf("*Written by `scripts/05_write_codebook.R` on %s. To change an entry, change the script and rerun it; edits made here by hand are overwritten.*", format(Sys.Date())), "",
  sprintf("**File:** `%s`: %s rows × %d columns, one row per drafted player (2009–2019). This codebook has one row per column.", data_path, big(n), ncol(d)), "",
  "- **Definition:** quoted from the publisher's data dictionary, `data/raw/NFL Draft List Glossary.txt`, with its line number and section heading. The same text appears as header tooltips in the raw files.",
  "  - UNDOCUMENTED marks a publisher column the dictionary does not define; its label is left blank for the student.",
  "  - Columns created in this project say so; their meaning is given under *How transformed*.",
  "- **Type, Observed and Missing:** computed from the processed file each time the script runs.",
  "- **0/1 coding:** `starter_3plus` is stored as 1 = yes, 0 = no. The three TRUE/FALSE columns (`comparison_period`, `played_in_2026`, `played_nfl_game`) are stored as TRUE/FALSE and coded 1 = TRUE, 0 = FALSE in the correlation matrix (script 07).",
  "- **Missing:** a blank cell in the CSV. In R, read the file with `read.csv(..., na.strings = \"\")`.",
  "- **Allowed:** the rule each column should meet. The script tests every non-missing value against it; the results are under *Range check* below.",
  "- **Raw column(s):** the column number is its position in the raw `.xls` tables (1 = Rnd … 29 = unnamed last column). Scripts are in `scripts/`; plan steps refer to `documentation/cleaning_plan.md`.", "",
  "| Variable | Label | Definition (source) | Type | Units | Allowed | Observed | Missing (n, % of 2,800) | Raw column(s) | How transformed | Notes |",
  "|---|---|---|---|---|---|---|---|---|---|---|",
  rows, "",
  "## Range check", "", check_lines, "",
  "## Raw columns not in the processed file", "",
  "- `Player` (raw column 4; UNDOCUMENTED): player names. Removed by script 02 (wrangling log step 3) because they are personal identifiers.",
  "- Unnamed last column (raw column 29; UNDOCUMENTED): holds the text \"College Stats\". Named `College_Stats` by script 02, removed by script 04 (plan step 14).",
  "",
  "Both are still in the raw files. The intermediate file `data/processed/draft_2009_2019.csv` (script 02) holds the 29 raw columns as text with the publisher's labels; it is the input to script 04, not an analysis file.")
writeLines(out, out_path)

cat(sprintf("Codebook rows: %d | columns in %s: %d | match: %s\n", length(rows), data_path, ncol(d), length(rows) == ncol(d)))
cat("Variables with values outside the stated allowed values:", if (length(outside)) "" else "none", "\n")
for (v in names(outside)) cat(sprintf("  %s: %d\n", v, length(outside[[v]])))
cat("UNDOCUMENTED (label left blank):", paste(names(V)[vapply(V, function(e) startsWith(e[[2]], "UNDOCUMENTED"), logical(1))], collapse = ", "), "\n")
cat("Wrote", out_path, "\n")
