# 04_clean_draft_data.R
# Applies the cleaning steps the student approved in documentation/cleaning_plan.md
# (decisions typed in chat on 2026-12-09: option A on all 18 steps, plus the
# played_nfl_game flag on step 7; step 19, the yes-or-no target, defined by the student
# on 2026-12-20; step 20, removing team and college, decided by the student on 2026-12-20).
# Steps run in plan order. Nothing else is changed.
#
# Reads:  data/raw/<year> NFL Draft.xls  (only to count the raw rows; never written to)
#         data/processed/draft_2009_2019.csv  (the raw tables stacked by script 02,
#         with player names removed; values unchanged from the raw files)
# Writes: data/processed/draft_clean.csv
#
# Every step checks its result against the count the plan predicted. If a count
# differs, the script stops with a message and writes nothing.
# Run from the project folder:  Rscript scripts/04_clean_draft_data.R

suppressPackageStartupMessages(library(rvest))
if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")

in_path  <- "data/processed/draft_2009_2019.csv"
out_path <- "data/processed/draft_clean.csv"

# ---- Rows in the raw files ---------------------------------------------------------
raw_rows <- sum(vapply(2009:2019, function(y) {
  tab <- html_table(html_element(read_html(sprintf("data/raw/%d NFL Draft.xls", y)), "table"),
                    header = FALSE, convert = FALSE)
  sum(grepl("^[0-9]+$", tab[[2]]))                         # player rows: Pick is a whole number
}, integer(1)))

d <- read.csv(in_path, colClasses = "character", check.names = FALSE, na.strings = character(0))
if (nrow(d) != raw_rows) stop(sprintf("Script 02's file has %d rows but the raw files have %d. Rerun script 02.", nrow(d), raw_rows))

# ---- Helpers -----------------------------------------------------------------------
log <- data.frame(step = integer(0), what = character(0), before = integer(0),
                  after = integer(0), removed = integer(0))
rows_before <- NA_integer_
start <- function() rows_before <<- nrow(d)
finish <- function(step, what) {
  log[nrow(log) + 1, ] <<- list(step, what, rows_before, nrow(d), rows_before - nrow(d))
  cat(sprintf("Step %2d  %-58s rows before %d, after %d\n", step, what, rows_before, nrow(d)))
}
expect <- function(step, label, got, predicted) {
  same <- if (is.character(predicted)) identical(as.character(got), predicted) else identical(as.numeric(got), as.numeric(predicted))
  if (!same)
    stop(sprintf("STOPPED at plan step %d: %s is %s, but the plan predicted %s. Nothing was written.",
                 step, label, paste(got, collapse = "/"), paste(predicted, collapse = "/")), call. = FALSE)
}

# ---- Step 1: player_id from draft year and pick -------------------------------------
start()
d <- cbind(player_id = sprintf("%s-%03d", d$draft_year, as.integer(d$Pick)), d, stringsAsFactors = FALSE)
expect(1, "number of player_id values", sum(!is.na(d$player_id)), 2800)
expect(1, "number of duplicated player_id values", sum(duplicated(d$player_id)), 0)
finish(1, "Create player_id (e.g. 2009-001)")

# ---- Step 2: clear column names -----------------------------------------------------
start()
new_names <- c(Rnd = "round", Pick = "pick", Tm = "team", Pos = "position", Age = "age",
               To = "last_year", AP1 = "all_pro_first_team", PB = "pro_bowls", St = "starter_years",
               wAV = "wav", DrAV = "drav", G = "games", Cmp = "pass_cmp", Pass_Att = "pass_att",
               Pass_Yds = "pass_yds", Pass_TD = "pass_td", Pass_Int = "pass_int",
               Rush_Att = "rush_att", Rush_Yds = "rush_yds", Rush_TD = "rush_td",
               Rec = "receptions", Rec_Yds = "rec_yds", Rec_TD = "rec_td", Solo = "solo_tackles",
               Def_Int = "def_int", Sk = "sacks", `College/Univ` = "college", College_Stats = "college_stats")
expect(2, "number of columns to rename found", sum(names(new_names) %in% names(d)), 28)
names(d)[match(names(new_names), names(d))] <- unname(new_names)
finish(2, "Rename 28 columns")

# ---- Step 3: numbers stored as text -> numbers ---------------------------------------
start()
num_cols <- c("draft_year", "round", "pick", "age", "last_year", "all_pro_first_team", "pro_bowls",
              "starter_years", "wav", "drav", "games", "pass_cmp", "pass_att", "pass_yds", "pass_td",
              "pass_int", "rush_att", "rush_yds", "rush_td", "receptions", "rec_yds", "rec_td",
              "solo_tackles", "def_int", "sacks")
expect(3, "number of columns to convert", length(num_cols), 25)
blank_before <- vapply(num_cols, function(v) sum(d[[v]] == ""), numeric(1))
for (v in num_cols) d[[v]] <- suppressWarnings(as.numeric(ifelse(d[[v]] == "", NA, d[[v]])))
na_after <- vapply(num_cols, function(v) sum(is.na(d[[v]])), numeric(1))
expect(3, "number of values that failed to convert (new blanks)", sum(na_after - blank_before), 0)
finish(3, "Convert 25 columns to numbers (blanks -> NA)")

# ---- Step 4: round as a whole number --------------------------------------------------
start()
d$round <- as.integer(d$round)
expect(4, "round values outside 1-7 or missing", sum(is.na(d$round) | !d$round %in% 1:7), 0)
finish(4, "Store round as a whole number 1-7")

# ---- Step 5: comparison period flag (2009-2016) --------------------------------------
start()
d$comparison_period <- d$draft_year <= 2016
expect(5, "comparison_period TRUE/FALSE", c(sum(d$comparison_period), sum(!d$comparison_period)), c(2037, 763))
finish(5, "Create comparison_period (drafted 2009-2016)")

# ---- Step 6: careers still going --------------------------------------------------------
start()
d$played_in_2026 <- !is.na(d$last_year) & d$last_year == 2026
expect(6, "played_in_2026 TRUE", sum(d$played_in_2026), 315)
finish(6, "Create played_in_2026 (last_year = 2026)")

# ---- Step 7: wAV blank -> kept, marked missing; played_nfl_game flag -----------------
start()
expect(7, "wav missing", sum(is.na(d$wav)), 242)
# TRUE when the publisher records more than 0 games. The student decided on 2026-12-09 that
# the one player with 0 games recorded (2011-243) counts as FALSE, like the 242 blanks.
d$played_nfl_game <- !is.na(d$games) & d$games > 0
expect(7, "played_nfl_game TRUE/FALSE", c(sum(d$played_nfl_game), sum(!d$played_nfl_game)), c(2557, 243))
expect(7, "player with FALSE but a wav (should be only 2011-243, wav 0)",
       d$player_id[!d$played_nfl_game & !is.na(d$wav)], "2011-243")
finish(7, "Keep blank wav as NA (242); create played_nfl_game")

# ---- Step 8: DrAV blank -> kept, marked missing ---------------------------------------
start()
expect(8, "drav missing", sum(is.na(d$drav)), 422)
finish(8, "Keep blank drav as NA (422)")

# ---- Step 9: negative AV -> kept as published ------------------------------------------
start()
expect(9, "rows with negative wav or drav", sum(d$wav < 0 | d$drav < 0, na.rm = TRUE), 3)
finish(9, "Keep 3 negative AV rows as published")

# ---- Step 10: DrAV > wAV -> kept as published --------------------------------------------
start()
expect(10, "rows with drav > wav", sum(d$drav > d$wav, na.rm = TRUE), 2)
finish(10, "Keep 2 rows with drav > wav as published")

# ---- Step 11: Age blank -> kept, marked missing -----------------------------------------
start()
expect(11, "age missing", sum(is.na(d$age)), 23)
finish(11, "Keep blank age as NA (23)")

# ---- Step 12: college blank -> kept, marked missing ---------------------------------------
start()
expect(12, "college blank", sum(d$college == ""), 2)
d$college[d$college == ""] <- NA
finish(12, "Mark blank college as NA (2)")

# ---- Step 13: tackles, defensive interceptions, sacks blank -> kept, marked missing -----
start()
with_games <- !is.na(d$games)
expect(13, "solo_tackles/def_int/sacks missing among players with games",
       c(sum(is.na(d$solo_tackles) & with_games), sum(is.na(d$def_int) & with_games), sum(is.na(d$sacks) & with_games)),
       c(718, 1927, 1712))
finish(13, "Keep blank tackles, def_int, sacks as NA (4,357)")

# ---- Step 14: remove college_stats ----------------------------------------------------------
start()
expect(14, "college_stats values", c(sum(d$college_stats == "College Stats"), sum(d$college_stats == "")), c(2475, 325))
d$college_stats <- NULL
finish(14, "Remove college_stats (link text only)")

# ---- Step 15: team codes kept as published ----------------------------------------------------
start()
expect(15, "rows for SDG/LAC/STL/LAR", as.numeric(table(factor(d$team, c("SDG", "LAC", "STL", "LAR")))), c(54, 21, 63, 33))
finish(15, "Keep team codes as published")

# ---- Step 16: position_group (9 groups) --------------------------------------------------------
start()
group_of <- c(QB = "QB", RB = "RB", FB = "RB", WR = "WR", TE = "TE",
              T = "OL", G = "OL", C = "OL", OL = "OL",
              DE = "DL", DT = "DL", NT = "DL", DL = "DL",
              LB = "LB", OLB = "LB", ILB = "LB",
              CB = "DB", S = "DB", DB = "DB",
              K = "Special teams", P = "Special teams", LS = "Special teams")
expect(16, "positions with no group", sum(!d$position %in% names(group_of)), 0)
d$position_group <- unname(group_of[d$position])
grp_levels <- c("QB", "RB", "WR", "TE", "OL", "DL", "LB", "DB", "Special teams")
expect(16, "rows per group (QB, RB, WR, TE, OL, DL, LB, DB, Special teams)",
       as.numeric(table(factor(d$position_group, grp_levels))), c(128, 256, 348, 164, 447, 486, 358, 567, 46))
finish(16, "Create position_group (9 groups)")

# ---- Step 17: side of the ball ------------------------------------------------------------------
start()
side_of <- c(QB = "Offense", RB = "Offense", WR = "Offense", TE = "Offense", OL = "Offense",
             DL = "Defense", LB = "Defense", DB = "Defense", `Special teams` = "Special teams")
d$side <- unname(side_of[d$position_group])
expect(17, "rows per side (Offense, Defense, Special teams)",
       as.numeric(table(factor(d$side, c("Offense", "Defense", "Special teams")))), c(1343, 1411, 46))
finish(17, "Create side (Offense / Defense / Special teams)")

# ---- Step 18: comparison with similar players (same round and position group) -----------------
start()
base <- d[d$comparison_period & !is.na(d$wav), ]                       # 2009-2016 players with a wav
cells <- expand.grid(round = 1:7, position_group = grp_levels, stringsAsFactors = FALSE)
cells$group_n <- mapply(function(r, g) sum(base$round == r & base$position_group == g), cells$round, cells$position_group)
cells$group_avg_wav <- mapply(function(r, g) { x <- base$wav[base$round == r & base$position_group == g]
                                                if (length(x)) mean(x) else NA_real_ }, cells$round, cells$position_group)
expect(18, "groups / groups under 10 players / empty groups",
       c(nrow(cells), sum(cells$group_n < 10), sum(cells$group_n == 0)), c(63, 11, 1))
key <- match(paste(d$round, d$position_group), paste(cells$round, cells$position_group))
d$group_n       <- cells$group_n[key]
d$group_avg_wav <- cells$group_avg_wav[key]
d$wav_vs_group  <- d$wav - d$group_avg_wav
expect(18, "rows in an empty group", sum(d$group_n == 0), 0)
expect(18, "rows with wav_vs_group missing", sum(is.na(d$wav_vs_group)), 242)
finish(18, "Create group_n, group_avg_wav, wav_vs_group")

# ---- Step 19: yes-or-no target (starter for 3 or more seasons) ----------------------------------
# Defined by the student on 2026-12-20 as starter_years greater than 3, then changed the same day
# to "3 or more seasons" (starter_years >= 3), coded 1 for yes and 0 for no.
# starter_years has no missing values, so nothing is filled in.
start()
expect(19, "starter_years missing", sum(is.na(d$starter_years)), 0)
d$starter_3plus <- as.integer(d$starter_years >= 3)
expect(19, "starter_3plus = 1 / = 0", c(sum(d$starter_3plus == 1), sum(d$starter_3plus == 0)), c(904, 1896))
finish(19, "Create starter_3plus (1 = starter_years >= 3, else 0)")

# ---- Step 20: remove team and college ---------------------------------------------------------
# Decided by the student on 2026-12-20: neither column is used in the analysis, and the publisher's
# dictionary does not define either one. The raw files keep both.
start()
expect(20, "team / college distinct values", c(length(unique(d$team)), length(unique(na.omit(d$college)))), c(34, 256))
d$team <- NULL
d$college <- NULL
finish(20, "Remove team and college (not used; undocumented)")

# ---- Column order and write ------------------------------------------------------------------
front <- c("player_id", "draft_year", "round", "pick", "position", "position_group", "side")
d <- d[, c(front, setdiff(names(d), front))]
write.csv(d, out_path, row.names = FALSE, na = "", fileEncoding = "UTF-8")

# ---- Accounting --------------------------------------------------------------------------------
cat("\nAccounting\n")
cat(sprintf("  Rows in the raw files (11 tables)        %5d\n", raw_rows))
for (i in seq_len(nrow(log)))
  cat(sprintf("  - rows removed at step %2d                  %5d\n", log$step[i], log$removed[i]))
cat(sprintf("  = rows expected in the processed file    %5d\n", raw_rows - sum(log$removed)))
check <- read.csv(out_path, check.names = FALSE)
cat(sprintf("  Rows in %s   %5d   (columns: %d)\n", out_path, nrow(check), ncol(check)))
stopifnot(nrow(check) == raw_rows - sum(log$removed))
cat("  Accounting balances.\n")
