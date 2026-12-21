# 14_report_inputs.R
# Builds everything the LaTeX report in report/static takes from the analysis, so that no number
# in the report is typed by hand:
#   report/static/numbers.tex              one LaTeX command per number used in the report text
#                                          (e.g. \numMeanROne = mean wAV in round 1), each taken
#                                          from a file in output/tables or from the processed data
#   report/static/tables/*.tex             the bodies of the report's tables, built from
#                                          output/tables and the documentation files
#   report/static/figures/*.pdf            copies of the figures the report uses
#   report/static/references.bib           the bibliography (data citation, glossary, AV, R)
#   output/tables/report_numbers.csv       every number: command, value shown, source, the value
#                                          typed in the student's draft, and whether they match
#   output/tables/report_key_variables.csv the values behind Table 1
#   output/tables/report_claim_checks.csv  checks of statements in the draft that rest on the data
#                                          without quoting a number
#
# Thresholds and definitions the student chose (cutoff 0.5, the 5% level, "fewer than 30"),
# round and section numbers, course numbers and dates stay as words in the report text.
# Reads only; changes nothing in data/. Run from the project folder:
#   Rscript scripts/14_report_inputs.R

if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")

out <- "report/static"
dir.create(file.path(out, "tables"),  recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out, "figures"), recursive = TRUE, showWarnings = FALSE)

rd <- function(f) read.csv(file.path("output/tables", f), check.names = FALSE,
                           stringsAsFactors = FALSE, na.strings = c("NA", ""))
d  <- read.csv("data/processed/draft_clean.csv", na.strings = "", stringsAsFactors = FALSE)

# ---- 1. Formatting ---------------------------------------------------------------------------
words <- c("zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten",
           "eleven", "twelve")
W <- c("One", "Two", "Three", "Four", "Five", "Six", "Seven")   # round numbers in command names

fmt <- function(x, digits = 0, big = TRUE, drop0 = FALSE) {
  s <- formatC(round(abs(x), digits), format = "f", digits = digits, big.mark = if (big) "," else "")
  if (drop0 && digits > 0) s <- sub("\\.$", "", sub("0+$", "", s))
  ifelse(round(x, digits) < 0, paste0("$-$", s), s)
}
plain <- function(s) gsub("$-$", "-", s, fixed = TRUE)          # as typed in a word processor

esc <- function(s) {                                            # escape LaTeX special characters
  s <- gsub("\\", "\\textbackslash{}", s, fixed = TRUE)
  s <- gsub("([&%$#_{}])", "\\\\\\1", s)
  s <- gsub("~", "\\textasciitilde{}", s, fixed = TRUE)
  gsub("^", "\\textasciicircum{}", s, fixed = TRUE)
}
unic <- function(s) {                                           # characters pdfLaTeX needs spelled out
  map <- c("\u00d7" = "$\\times$", "\u2013" = "--", "\u2014" = "---", "\u2026" = "\\ldots{}",
           "\u2192" = "$\\rightarrow$", "\u2212" = "$-$", "\u2264" = "$\\le$", "\u2265" = "$\\ge$",
           "\u00f7" = "$\\div$")
  for (k in names(map)) s <- gsub(k, map[[k]], s, fixed = TRUE)
  s
}
neg <- function(s) gsub("(^|[ (])-([0-9])", "\\1$-$\\2", s)     # minus signs in table text

# ---- 2. The register of numbers --------------------------------------------------------------
nums <- data.frame(command = character(), shown = character(), source = character(),
                   draft = character(), stringsAsFactors = FALSE)
add <- function(name, value, digits = 0, source, draft = NA, word = FALSE, big = TRUE,
                drop0 = FALSE, absval = FALSE) {
  cmd <- paste0("num", name)
  stopifnot(grepl("^[A-Za-z]+$", cmd), !cmd %in% nums$command, length(value) == 1, !is.na(value))
  v <- if (absval) abs(value) else value
  shown <- if (word) words[v + 1] else fmt(v, digits, big, drop0)
  nums[nrow(nums) + 1, ] <<- list(cmd, shown, source, as.character(draft))
  invisible(shown)
}
claims <- data.frame(claim = character(), holds = logical(), source = character(),
                     stringsAsFactors = FALSE)
claim <- function(text, holds, source) claims[nrow(claims) + 1, ] <<- list(text, isTRUE(holds), source)

DATA <- "data/processed/draft_clean.csv"

# ---- 3. Data and years -----------------------------------------------------------------------
yrs <- range(d$draft_year)
add("YearFirst", yrs[1], big = FALSE, source = paste(DATA, "min(draft_year)"), draft = "2009")
add("YearLast",  yrs[2], big = FALSE, source = paste(DATA, "max(draft_year)"), draft = "2019")
comp_years <- range(d$draft_year[d$comparison_period])
hold_years <- range(d$draft_year[!d$comparison_period])
add("YearCompLast", comp_years[2], big = FALSE, source = paste(DATA, "comparison_period, last year"), draft = "2016")
add("YearHoldFirst", hold_years[1], big = FALSE, source = paste(DATA, "not comparison_period, first year"), draft = "2017")
add("YearLastSeason", max(d$last_year, na.rm = TRUE), big = FALSE,
    source = paste(DATA, "max(last_year)"), draft = "2026")
add("Players", nrow(d), source = paste(DATA, "rows"), draft = "2,800")
add("FilesWord", length(unique(d$draft_year)), word = TRUE,
    source = paste(DATA, "distinct draft_year (one file per year)"), draft = "eleven")
add("RoundsWord", max(d$round), word = TRUE, source = paste(DATA, "max(round)"), draft = "seven")
per_year <- table(d$draft_year)
add("PerYearMin", min(per_year), source = paste(DATA, "players per draft_year, fewest"), draft = "253")
add("PerYearMax", max(per_year), source = paste(DATA, "players per draft_year, most"), draft = "256")
add("Comp", sum(d$comparison_period), source = paste(DATA, "comparison_period TRUE"), draft = "2,037")
add("Hold", sum(!d$comparison_period), source = paste(DATA, "comparison_period FALSE"), draft = "763")
add("WithWav", sum(!is.na(d$wav)), source = paste(DATA, "wav not missing"), draft = "2,558")
add("NoWav", sum(is.na(d$wav)), source = paste(DATA, "wav missing"), draft = "242")
add("NoAge", sum(is.na(d$age)), source = paste(DATA, "age missing"), draft = "23")
add("Labels", length(unique(d$position)), source = paste(DATA, "distinct position"), draft = "22")
add("Groups", length(unique(d$position_group)), source = paste(DATA, "distinct position_group"), draft = "9")
add("Sides", length(unique(d$side)), source = paste(DATA, "distinct side"), draft = "3")
add("Active", sum(d$played_in_2026), source = paste(DATA, "played_in_2026 TRUE"), draft = "315")
c19 <- d[d$draft_year == yrs[2], ]
add("ActiveLastClassPct", 100 * mean(c19$played_in_2026), 1,
    source = paste(DATA, "played_in_2026 among the", yrs[2], "class (%)"), draft = "34.3")
add("Vars", ncol(d), source = paste(DATA, "columns"), draft = "36")

# ---- 4. Section 4.1: counts (figure 2 table) -------------------------------------------------
f2 <- rd("fig02_players_by_round_and_group.csv")
F2 <- "output/tables/fig02_players_by_round_and_group.csv"
allrow <- f2[f2[[1]] == "All position groups", ]
add("CountROne",   allrow[["Round 1"]], source = paste(F2, "All position groups, Round 1"), draft = "351")
add("CountRSeven", allrow[["Round 7"]], source = paste(F2, "All position groups, Round 7"), draft = "465")
add("CountDB", f2[f2[[1]] == "DB", "All rounds"], source = paste(F2, "DB, All rounds"), draft = "567")
add("CountQB", f2[f2[[1]] == "QB", "All rounds"], source = paste(F2, "QB, All rounds"), draft = "128")
add("CountQBROne", f2[f2[[1]] == "QB", "Round 1"], source = paste(F2, "QB, Round 1"), draft = "33")
st <- f2[f2[[1]] == "Special teams", ]
add("CountSTLate", sum(st[["Round 5"]], st[["Round 6"]], st[["Round 7"]]),
    source = paste(F2, "Special teams, Rounds 5-7"), draft = "42")
add("CountST", st[["All rounds"]], source = paste(F2, "Special teams, All rounds"), draft = "46")
claim("No special teams player was taken in round 1 (draft: 'none were taken in round 1')",
      st[["Round 1"]] == 0, paste(F2, "Special teams, Round 1"))
groups_n <- sort(f2[f2[[1]] != "All position groups", "All rounds"])
claim("Quarterbacks are the second smallest group", groups_n[2] == f2[f2[[1]] == "QB", "All rounds"], F2)
claim("Defensive backs are the largest group", max(groups_n) == f2[f2[[1]] == "DB", "All rounds"], F2)
add("Defense", sum(d$side == "Defense"), source = paste(DATA, "side = Defense"), draft = "1,411")
add("Offense", sum(d$side == "Offense"), source = paste(DATA, "side = Offense"), draft = "1,343")

# ---- 5. Section 4.2: wAV by round (figure 3 table) -------------------------------------------
f3 <- rd("fig03_wav_by_round.csv"); F3 <- "output/tables/fig03_wav_by_round.csv"
r3 <- function(r, col) f3[f3[["Draft round"]] == r, col]
draft_means <- c("42.73", "27.52", "21.26", "14.39", "12.27", "8.51", "7.04")
for (r in 1:7) add(paste0("MeanR", W[r]), r3(r, "wAV: mean"), 2,
                   source = paste0(F3, " round ", r, ", wAV: mean"), draft = draft_means[r])
add("MedianROne",   r3(1, "Median (box line)"), source = paste(F3, "round 1, Median"), draft = "39")
add("MedianRSeven", r3(7, "Median (box line)"), source = paste(F3, "round 7, Median"), draft = "2")
drop <- function(r) r3(r, "Mean: lower than the round before by")
add("DropRTwo",   drop(2), 2, source = paste(F3, "round 2, lower than the round before by"), draft = "15.21")
add("DropRFive",  drop(5), 2, source = paste(F3, "round 5, lower than the round before by"), draft = "2.12")
add("DropRSix",   drop(6), 2, source = paste(F3, "round 6, lower than the round before by"), draft = "3.76")
add("DropRSeven", drop(7), 2, source = paste(F3, "round 7, lower than the round before by"), draft = "1.46")
late_drops <- vapply(5:7, drop, numeric(1))
add("DropLateMin", min(late_drops), 2, source = paste(F3, "rounds 5-7, smallest drop"), draft = "1.46")
add("DropLateMax", max(late_drops), 2, source = paste(F3, "rounds 5-7, largest drop"), draft = "3.76")
add("GapOneSeven", r3(7, "Mean: lower than round 1 by"), 2, source = paste(F3, "round 7, lower than round 1 by"), draft = "35.68")
claim("The mean sits above the median in every round", all(f3[["wAV: mean"]] > f3[["Median (box line)"]]), F3)
claim("wAV falls with every round", all(diff(f3[["wAV: mean"]]) < 0), F3)
claim("Most of the 1-to-7 gap opens in the first four rounds (section 6)",
      r3(4, "Mean: lower than round 1 by") > r3(7, "Mean: lower than round 1 by") / 2, F3)
q3 <- rd("q03_round1_vs_round7.csv"); Q3 <- "output/tables/q03_round1_vs_round7.csv"
comp_row <- grepl(as.character(comp_years[2]), q3[[1]])
add("CompMeanROne",   q3[comp_row, 4], 2, source = paste(Q3, "drafted 2009-2016, mean round 1"), draft = "43.16")
add("CompMeanRSeven", q3[comp_row, 5], 2, source = paste(Q3, "drafted 2009-2016, mean round 7"), draft = "7.25")

# ---- 6. Section 4.3: position groups and side ------------------------------------------------
cat_tab <- rd("model_candidates_categorical.csv"); CT <- "output/tables/model_candidates_categorical.csv"
gm <- function(v, k) cat_tab[cat_tab$variable == v & cat_tab$category == k, "mean_wav"]
add("GroupMeanQB", gm("position_group", "QB"), 2, source = paste(CT, "QB mean_wav"), draft = "27.03")
add("GroupMeanOL", gm("position_group", "OL"), 2, source = paste(CT, "OL mean_wav"), draft = "24.70")
add("GroupMeanDL", gm("position_group", "DL"), 2, source = paste(CT, "DL mean_wav"), draft = "21.68")
add("GroupMeanLB", gm("position_group", "LB"), 2, source = paste(CT, "LB mean_wav"), draft = "20.14")
add("GroupMeanTE", gm("position_group", "TE"), 2, source = paste(CT, "TE mean_wav"), draft = "11.15")
add("GroupMeanST", gm("position_group", "Special teams"), 2, source = paste(CT, "Special teams mean_wav"), draft = "13.11")
add("OffDefDiff", mean(d$wav[d$side == "Offense"], na.rm = TRUE) - mean(d$wav[d$side == "Defense"], na.rm = TRUE), 2,
    source = paste(DATA, "mean wav, Offense minus Defense"), draft = "0.54")
cs <- rd("model_candidates_categorical_summary.csv")
add("GroupSpread", cs[cs$variable == "position_group", "wav_difference"], 2,
    source = "output/tables/model_candidates_categorical_summary.csv position_group wav_difference", draft = "15.88")
f6 <- rd("fig06_group_avg_wav_heatmap.csv"); F6 <- "output/tables/fig06_group_avg_wav_heatmap.csv"
cell6 <- function(g, r) f6[f6[[1]] == g & f6[[2]] == r, 3]
add("HeatQBROne",   cell6("QB", 1), 2, source = paste(F6, "QB round 1"), draft = "47.27")
add("HeatQBRSeven", cell6("QB", 7), 2, source = paste(F6, "QB round 7"), draft = "3.40")
add("HeatOLRSeven", cell6("OL", 7), 2, source = paste(F6, "OL round 7"), draft = "12.68")
add("HeatRBRSeven", cell6("RB", 7), 2, source = paste(F6, "RB round 7"), draft = "3.38")
add("HeatTERSeven", cell6("TE", 7), 2, source = paste(F6, "TE round 7"), draft = "1.30")
r1 <- f6[f6[[2]] == 1 & !is.na(f6[[3]]), ]; top3 <- r1[order(-r1[[3]]), 1][1:3]
claim("Round 1's highest cells are OL, QB and DL", setequal(top3, c("OL", "QB", "DL")), F6)
claim("Every QB and TE cell has fewer than 30 players", all(f6[f6[[1]] %in% c("QB", "TE"), 4] < 30), F6)
falls <- sapply(split(f6, f6[[1]]), function(x) x[x[[2]] == 1, 3] - x[x[[2]] == 7, 3])
claim("Quarterbacks fall the furthest from round 1 to round 7", names(which.max(falls)) == "QB", F6)
add("Cells", nrow(f6), source = paste(F6, "rows"), draft = "63")
add("CellsUnderTen", sum(f6[[4]] < 10), source = paste(F6, "players behind the average < 10"), draft = "11")

# ---- 7. Section 4.4: round-to-round change (figure 4 table) ----------------------------------
f10 <- rd("fig10_round_to_round_change_by_group.csv"); F10 <- "output/tables/fig10_round_to_round_change_by_group.csv"
ch <- function(g, step, col = 7) f10[f10[[1]] == g & f10[[2]] == step, col]
add("ChangeDLOneTwo",  ch("DL", "1 to 2"), 2, source = paste(F10, "DL 1 to 2"), draft = "18.83")
add("ChangeQBFourFive", ch("QB", "4 to 5"), 2, source = paste(F10, "QB 4 to 5"), draft = "15.72")
add("QBRFiveWord", ch("QB", "4 to 5", 6), word = TRUE, source = paste(F10, "QB 4 to 5, players behind later round"), draft = "five")
add("GainWRFourFive", -ch("WR", "4 to 5"), 2, source = paste(F10, "WR 4 to 5 (negative change = gain)"), draft = "5.69")
dl <- f10[f10[[1]] == "DL", ]
add("DLRisesWord", sum(dl[[7]] < 0), word = TRUE, source = paste(F10, "DL steps with a negative change"), draft = "two")
add("StepsWord", nrow(dl), word = TRUE, source = paste(F10, "DL steps"), draft = "six")
claim("The largest loss is DL from round 1 to 2", which.max(f10[[7]]) == which(f10[[1]] == "DL" & f10[[2]] == "1 to 2"), F10)
one2 <- f10[f10[[2]] == "1 to 2", ]; next2 <- one2[order(-one2[[7]]), 1][2:3]
claim("DB and OL follow DL in the round 1 to 2 step", setequal(next2, c("DB", "OL")), F10)
claim("TE, RB and LB never gain from round to round", all(f10[f10[[1]] %in% c("TE", "RB", "LB"), 7] > 0), F10)
late <- f10[f10[[1]] %in% c("OL", "DB") & f10[[2]] %in% c("4 to 5", "5 to 6", "6 to 7"), 7]
claim("For OL and DB each step from round 4 to 7 changes the average by less than 4", all(abs(late) < 4), F10)

# ---- 8. Section 4.5: spread, never played ----------------------------------------------------
f9 <- rd("fig09_spread_and_cv_by_round.csv"); F9 <- "output/tables/fig09_spread_and_cv_by_round.csv"
r9 <- function(r, col) f9[f9[["Draft round"]] == r, col]
sdcol <- grep("standard deviation$", names(f9), value = TRUE)[1]
add("SDROne",   r9(1, sdcol), 2, source = paste(F9, "round 1, standard deviation"), draft = "26.15")
add("SDRSeven", r9(7, sdcol), 2, source = paste(F9, "round 7, standard deviation"), draft = "10.58")
add("CVROne",   r9(1, "Coefficient of variation, unrounded"), 2, source = paste(F9, "round 1, coefficient of variation"), draft = "0.61")
add("CVRSeven", r9(7, "Coefficient of variation, unrounded"), 2, source = paste(F9, "round 7, coefficient of variation"), draft = "1.50")
med <- f9[["Median (box line)"]]
add("MedBelowMin", min(abs(med)), 2, source = paste(F9, "median, smallest distance below 0"), draft = "3.04")
add("MedBelowMax", max(abs(med)), 2, source = paste(F9, "median, largest distance below 0"), draft = "5.48")
claim("The median player in every round is below the similar-player average", all(med < 0), F9)
claim("The spread decreases with each round", all(diff(f9[[sdcol]]) < 0), F9)
claim("The coefficient of variation more than doubles from round 1 to 7",
      r9(7, "Coefficient of variation, unrounded") > 2 * r9(1, "Coefficient of variation, unrounded"), F9)
q9 <- rd("q09_spread_vs_group_by_round.csv"); Q9 <- "output/tables/q09_spread_vs_group_by_round.csv"
q9 <- q9[grepl("All drafts", q9[[1]]), ]
above <- function(r) q9[q9[["Draft round"]] == r, "Above 0 (% of players with a value)"]
add("AboveROnePct",   above(1), 1, source = paste(Q9, "round 1, above 0 (%)"), draft = "45.6")
add("AboveRSixPct",   above(6), 1, source = paste(Q9, "round 6, above 0 (%)"), draft = "29.1")
add("AboveRSevenPct", above(7), 1, source = paste(Q9, "round 7, above 0 (%)"), draft = "32.3")
nr <- rd("q11_not_played_by_round.csv"); NR <- "output/tables/q11_not_played_by_round.csv"
np <- function(r, col) nr[nr[["Draft round"]] == r, col]
claim("No round 1 pick never played", np(1, 3) == 0, NR)
for (r in 5:7) {
  add(paste0("NeverR", W[r]), np(r, 3), source = paste0(NR, " round ", r, ", never played (n)"),
      draft = c("41", "64", "110")[r - 4])
  add(paste0("PicksR", W[r]), np(r, 2), source = paste0(NR, " round ", r, ", players (n)"),
      draft = c("403", "432", "465")[r - 4])
}
add("NeverRSevenPct", np(7, 4), 1, source = paste(NR, "round 7, never played (%)"), draft = "23.7")
ng <- rd("q11_not_played_by_group.csv"); NG <- "output/tables/q11_not_played_by_group.csv"
add("NeverQB", ng[ng[[1]] == "QB", 3], source = paste(NG, "QB never played (n)"), draft = "25")
claim("Quarterbacks have the highest never-played rate of any group", ng[which.max(ng[[4]]), 1] == "QB", NG)
lo <- rd("q11_left_out_of_averages.csv")
add("LeftOutComp", sum(lo[[5]]), source = "output/tables/q11_left_out_of_averages.csv sum of wAV missing", draft = "185")
claim("Almost a quarter of round 7 picks never play (section 6)", np(7, 4) > 20 & np(7, 4) < 25, NR)

# ---- 9. Section 4.6: correlations ------------------------------------------------------------
cm <- rd("correlation_matrix.csv"); CM <- "output/tables/correlation_matrix.csv"
r_w <- function(v) cm[cm$Variable == "wav", v]
add("CorAgeWav",     r_w("age"), 3, source = paste(CM, "wav x age"), draft = "-0.217")
add("CorYearWav",    r_w("draft_year"), 3, source = paste(CM, "wav x draft_year"), draft = "-0.005")
add("CorStartWav",   r_w("starter_years"), 3, source = paste(CM, "wav x starter_years"), draft = "0.914")
add("CorDravWav",    r_w("drav"), 3, source = paste(CM, "wav x drav"), draft = "0.887")
add("CorGamesWav",   r_w("games"), 3, drop0 = TRUE, source = paste(CM, "wav x games"), draft = "0.82")
add("CorPickWav",    r_w("pick"), 3, source = paste(CM, "wav x pick"), draft = "-0.499")
add("CorPickStarter", cm[cm$Variable == "starter_3plus", "pick"], 3, source = paste(CM, "starter_3plus x pick"), draft = "-0.475")
mc <- rd("model_candidates_numeric.csv")
claim("Among draft-day numeric candidates, pick has the strongest correlation with wAV and with starter_3plus",
      mc$variable[which.max(abs(mc$r_with_wav))] == "pick" &&
        mc$variable[which.max(abs(mc$r_with_starter_3plus))] %in% c("pick", "round"),
      "output/tables/model_candidates_numeric.csv")
claim("After pick and round, age has the strongest draft-day correlation with each target",
      all(mc$variable[order(-abs(mc$r_with_wav))][3] == "age",
          mc$variable[order(-abs(mc$r_with_starter_3plus))][3] == "age"),
      "output/tables/model_candidates_numeric.csv")

# ---- 10. Section 5.1: wAV model --------------------------------------------------------------
# Coefficients are read from the fitted-equation files that script 13 writes from the exact
# estimates (2 decimals for wAV, 4 for the starter model). Rounding the 4- or 5-decimal values in
# the estimates tables a second time could change the last digit.
eq_coefs <- function(path) {
  line <- grep("^Predicted", readLines(path, warn = FALSE, encoding = "UTF-8"), value = TRUE)
  rhs  <- sub("^[^=]*= ", "", line)
  int  <- as.numeric(sub(" .*", "", rhs))
  hits <- regmatches(rhs, gregexpr("[+-] [0-9.]+ \u00d7 \\([^)]*\\)", rhs))[[1]]
  vals <- as.numeric(sub("^([+-]) ([0-9.]+).*", "\\1\\2", hits))
  labs <- sub(".*\\((.*)\\)$", "\\1", hits)
  labs <- ifelse(startsWith(labs, "Age"), "Age", sub("Position group is ", "", labs))
  labs[labs == "Special teams"] <- "ST"
  c(Int = int, setNames(vals, labs))
}
we <- rd("model_wav_estimates.csv"); WE <- "output/tables/model_wav_estimates.csv"
terms <- c(Int = "(Intercept)", Age = "age", DL = "position_groupDL", LB = "position_groupLB",
           OL = "position_groupOL", QB = "position_groupQB", RB = "position_groupRB",
           ST = "position_groupSpecial teams", TE = "position_groupTE", WR = "position_groupWR")
draft_wav <- c(Int = "145.24", Age = "-5.82", DL = "7.09", LB = "5.35", OL = "11.07", QB = "13.79",
               RB = "-0.80", ST = "0.89", TE = "-3.06", WR = "1.02")
WQ <- "output/tables/model_wav_equation.txt"; wq <- eq_coefs(WQ)
stopifnot(setequal(names(wq), names(terms)))
for (k in names(terms)) {
  b <- wq[[k]]
  add(paste0("Wav", k, "Signed"), b, 2, source = paste(WQ, k), draft = draft_wav[[k]])
  add(paste0("Wav", k, "Abs"), b, 2, absval = TRUE, source = paste(WQ, k, "(size)"),
      draft = sub("^-", "", draft_wav[[k]]))
  nums[nrow(nums) + 1, ] <- list(paste0("numWav", k, "Op"), if (b < 0) "-" else "+",
                                 paste(WQ, k, "(sign)"), NA)
}
pw <- setNames(we$p_value, we$term)
claim("wAV model: age, DL, LB, OL and QB are significant at the 5% level",
      all(pw[terms[c("Age", "DL", "LB", "OL", "QB")]] < 0.05), WE)
claim("wAV model: RB, special teams, TE and WR are not significant at the 5% level",
      all(pw[terms[c("RB", "ST", "TE", "WR")]] >= 0.05), WE)
wf <- rd("model_wav_fit.csv"); WF <- "output/tables/model_wav_fit.csv"
wfv <- function(m) as.numeric(wf[wf$measure == m, "value"])
add("WavRsq", wfv("R-squared"), 4, source = paste(WF, "R-squared"), draft = "0.0951")
add("WavRsqPct", 100 * wfv("R-squared"), 1, source = paste(WF, "R-squared x 100"), draft = "9.5")
add("WavRMSE", wfv("Root mean squared error (AV points)"), 2, source = paste(WF, "RMSE"), draft = "20.69")
add("WavUsed", wfv("Rows used"), source = paste(WF, "Rows used"), draft = "2,558")
add("WavLeftOut", wfv("Rows left out for missing values"), source = paste(WF, "Rows left out"), draft = "242")
wl <- rd("model_wav_rows_left_out.csv")
add("WavLeftNoAge", wl[wl$reason == "wav missing and age missing", "rows"],
    source = "output/tables/model_wav_rows_left_out.csv wav missing and age missing", draft = "23")
u <- d[!is.na(d$wav) & !is.na(d$age), ]                 # the rows the model used
bw <- setNames(we$estimate, we$term); g <- paste0("position_group", u$position_group)
pred <- bw[["(Intercept)"]] + bw[["age"]] * u$age + ifelse(g %in% names(bw), bw[g], 0)
add("WavPredMin", min(pred), 0, source = paste(WE, "applied to the rows used: smallest prediction"), draft = "-11")
add("WavPredMax", max(pred), 0, source = paste(WE, "applied to the rows used: largest prediction"), draft = "40")
add("WavMax", max(d$wav, na.rm = TRUE), source = paste(DATA, "max(wav)"), draft = "140")

# ---- 11. Section 5.2: starter model ----------------------------------------------------------
se <- rd("model_starter_estimates.csv"); SE <- "output/tables/model_starter_estimates.csv"
draft_st <- c(Int = "2.8196", Age = "-0.1122", DL = "0.0581", LB = "0.0410", OL = "0.1420", QB = "0.0270",
              RB = "-0.1478", ST = "0.0593", TE = "0.0529", WR = "-0.0454")
draft_pp <- c(Age = "-11.22", DL = "5.81", LB = "4.10", OL = "14.20", QB = "2.70", RB = "-14.78",
              ST = "5.93", TE = "5.29", WR = "-4.54")
SQ <- "output/tables/model_starter_equation.txt"; sq <- eq_coefs(SQ)
stopifnot(setequal(names(sq), names(terms)))
for (k in names(terms)) {
  b <- sq[[k]]
  add(paste0("St", k, "Abs"), b, 4, absval = TRUE, source = paste(SQ, k, "(size)"),
      draft = sub("^-", "", draft_st[[k]]))
  nums[nrow(nums) + 1, ] <- list(paste0("numSt", k, "Op"), if (b < 0) "-" else "+",
                                 paste(SQ, k, "(sign)"), NA)
  if (k != "Int") {
    pp <- se[se$term == terms[[k]], "percentage_points"]
    add(paste0("St", k, "PPSigned"), pp, 2, source = paste(SE, terms[[k]], "percentage_points"), draft = draft_pp[[k]])
    add(paste0("St", k, "PPAbs"), pp, 2, absval = TRUE, source = paste(SE, terms[[k]], "percentage_points (size)"),
        draft = sub("^-", "", draft_pp[[k]]))
  }
}
ps <- setNames(se$p_value, se$term)
claim("Starter model: age, OL, DL and RB are significant at the 5% level",
      all(ps[terms[c("Age", "OL", "DL", "RB")]] < 0.05), SE)
claim("Starter model: LB, QB, special teams, TE and WR are not significant at the 5% level",
      all(ps[terms[c("LB", "QB", "ST", "TE", "WR")]] >= 0.05), SE)
sf <- rd("model_starter_fit.csv"); SF <- "output/tables/model_starter_fit.csv"
sfv <- function(m) as.numeric(sf[sf$measure == m, "value"])
used <- sfv("Rows used")
add("StRsq", sfv("R-squared"), 4, source = paste(SF, "R-squared"), draft = "0.0645")
add("StUsed", used, source = paste(SF, "Rows used"), draft = "2,777")
add("StLeftOut", sfv("Rows left out for missing values"), source = paste(SF, "Rows left out"), draft = "23")
add("StCorrect", sfv("Classified correctly at cutoff 0.5 (n)"), source = paste(SF, "Classified correctly (n)"), draft = "1,914")
add("StCorrectPct", 100 * sfv("Classified correctly at cutoff 0.5 (n)") / used, 1,
    source = paste(SF, "Classified correctly (n) / Rows used"), draft = "68.9")
add("StGuess", sfv("Correct by always guessing it (n)"), source = paste(SF, "Correct by always guessing it (n)"), draft = "1,873")
add("StGuessPct", 100 * sfv("Correct by always guessing it (n)") / used, 1,
    source = paste(SF, "Correct by always guessing it (n) / Rows used"), draft = "67.5")
claim("The model adds less than 2 points of accuracy over always guessing no",
      100 * (sfv("Classified correctly at cutoff 0.5 (n)") - sfv("Correct by always guessing it (n)")) / used < 2, SF)
add("StProbMin", sfv("Smallest predicted probability"), 3, source = paste(SF, "Smallest predicted probability"), draft = "-0.295")
add("StProbMax", sfv("Largest predicted probability"), 3, source = paste(SF, "Largest predicted probability"), draft = "0.718")
add("StBelowZero", sfv("Predictions below 0 (n)"), source = paste(SF, "Predictions below 0 (n)"), draft = "36")
add("StBelowZeroPct", 100 * sfv("Predictions below 0 (n)") / used, 1, source = paste(SF, "Predictions below 0 (n) / Rows used"), draft = "1.3")
claim("No predicted probability is above 1", sfv("Predictions above 1 (n)") == 0, SF)
cl <- rd("model_starter_classification.csv"); CL <- "output/tables/model_starter_classification.csv"
add("StYesFound", cl[cl$Predicted == "Yes (0.5 or more)", "Actual yes (1)"], source = paste(CL, "Yes predicted, actual yes"), draft = "105")
add("StYesAll", cl[cl$Predicted == "Total", "Actual yes (1)"], source = paste(CL, "Total, actual yes"), draft = "904")

# ---- 12. Section 5.3: three cases ------------------------------------------------------------
sc <- rd("model_scenario_predictions.csv"); SC <- "output/tables/model_scenario_predictions.csv"
add("CaseSTWav", sc[sc$position_group == "Special teams", "predicted_wav_av_points"], 2,
    source = paste(SC, "Special teams, predicted wAV"), draft = "23.96")
add("CaseSTAge", sc[sc$position_group == "Special teams", "age"], source = paste(SC, "Special teams, age"), draft = "21")
add("AgeMin", min(d$age, na.rm = TRUE), source = paste(DATA, "min(age)"), draft = "20")
add("AgeMax", max(d$age, na.rm = TRUE), source = paste(DATA, "max(age)"), draft = "28")
pn <- sc$players_in_data_with_this_group_and_age
add("CaseMinWord", min(pn), word = TRUE, source = paste(SC, "players with this group and age, fewest"), draft = "one")
add("CaseMaxWord", max(pn), word = TRUE, source = paste(SC, "players with this group and age, most"), draft = "three")
claim("All three case ages are inside the ages the models saw",
      all(sc$age >= min(d$age, na.rm = TRUE) & sc$age <= max(d$age, na.rm = TRUE)), SC)
claim("Two of the case predictions are impossible (below 0)",
      sum(sc$predicted_wav_av_points < 0) + sum(sc$predicted_probability_starter_3plus < 0) == 2, SC)

# ---- 13. Appendix B: wrangling log -----------------------------------------------------------
wl_md <- readLines("documentation/wrangling_log.md", warn = FALSE)
wl_rows <- grep("^\\| [0-9]+ \\|", wl_md, value = TRUE)
add("Steps", length(wl_rows), source = "documentation/wrangling_log.md rows", draft = "23")
cells <- lapply(strsplit(wl_rows, "|", fixed = TRUE), function(x) trimws(x[-1]))
claim("The row count is 2,800 at every wrangling step",
      all(vapply(cells, function(x) startsWith(x[6], "2,800") && x[7] == "2,800", logical(1))),
      "documentation/wrangling_log.md")

# ---- 14. Write numbers.tex and the number register -------------------------------------------
nums$matches_draft <- ifelse(is.na(nums$draft), NA, plain(nums$shown) == nums$draft)
writeLines(c("% numbers.tex: written by scripts/14_report_inputs.R. Do not edit; rerun the script.",
             "% Each command prints one number from output/tables or data/processed;",
             "% output/tables/report_numbers.csv gives the source of each.",
             sprintf("\\newcommand{\\%s}{%s}", nums$command, nums$shown)),
           file.path(out, "numbers.tex"))
write.csv(nums, "output/tables/report_numbers.csv", row.names = FALSE)
write.csv(claims, "output/tables/report_claim_checks.csv", row.names = FALSE)

# ---- 15. Table 1: key variables --------------------------------------------------------------
rng <- function(x, digits = 0, big = TRUE) paste(plain(fmt(min(x, na.rm = TRUE), digits, big)), "to",
                                                plain(fmt(max(x, na.rm = TRUE), digits, big)))
miss <- function(x) if (any(is.na(x))) paste0("; ", plain(fmt(sum(is.na(x)))), " missing") else ""
counts <- function(x) { t <- sort(table(x), decreasing = TRUE); paste(names(t), plain(fmt(as.numeric(t))), collapse = ", ") }
yr <- function(y) plain(fmt(y, big = FALSE))
kv <- data.frame(
  variable = c("wav", "starter_years", "starter_3plus", "round", "pick", "position_group", "side",
               "age", "draft_year", "group_avg_wav", "wav_vs_group"),
  meaning = c("Weighted career Approximate Value", "Seasons as primary starter",
              "Primary starter in 3 or more seasons", "Draft round", "Overall pick number",
              "Position group built from the publisher's position label", "Side of the ball",
              "Age on September 1 of the draft year", "Draft year",
              paste0("Average wAV of ", yr(comp_years[1]), "-", yr(comp_years[2]),
                     " players in the same round and position group"),
              "A player's wAV minus that average"),
  type_units = c("Whole number, AV points", "Whole number, seasons", "1 = yes, 0 = no", "Whole number",
                 "Whole number", paste(length(unique(d$position_group)), "groups"),
                 paste(length(unique(d$side)), "groups"), "Whole number, years", "Year", "AV points", "AV points"),
  values = c(paste0(rng(d$wav), miss(d$wav)), rng(d$starter_years),
             paste0(plain(fmt(sum(d$starter_3plus == 1))), " yes, ", plain(fmt(sum(d$starter_3plus == 0))), " no"),
             rng(d$round), rng(d$pick), counts(d$position_group), counts(d$side),
             paste0(rng(d$age), miss(d$age)), rng(d$draft_year, big = FALSE),
             rng(d$group_avg_wav, 2), paste0(rng(d$wav_vs_group, 2), miss(d$wav_vs_group))),
  stringsAsFactors = FALSE)
write.csv(kv, "output/tables/report_key_variables.csv", row.names = FALSE)
kv <- read.csv("output/tables/report_key_variables.csv", stringsAsFactors = FALSE)   # build from the file
P <- function(w) sprintf(">{\\raggedright\\arraybackslash}p{%s}", w)
writeLines(c(
  "% Written by scripts/14_report_inputs.R from output/tables/report_key_variables.csv. Do not edit.",
  paste0("\\begin{tabular}{", P("2.7cm"), P("4.3cm"), P("2.5cm"), P("4.8cm"), "}"),
  "\\toprule", "\\textbf{Variable} & \\textbf{Meaning} & \\textbf{Type and units} & \\textbf{Values} \\\\", "\\midrule",
  sprintf("%s & %s & %s & %s \\\\", esc(kv$variable), esc(kv$meaning), esc(kv$type_units), neg(esc(kv$values))),
  "\\bottomrule", "\\end{tabular}"), file.path(out, "tables", "tab_key_variables.tex"))

# ---- 16. Table 2: classification table -------------------------------------------------------
writeLines(c(
  "% Written by scripts/14_report_inputs.R from output/tables/model_starter_classification.csv. Do not edit.",
  "\\begin{tabular}{lrrr}", "\\toprule",
  "\\textbf{Predicted} & \\textbf{Actual no} & \\textbf{Actual yes} & \\textbf{Total} \\\\", "\\midrule",
  sprintf("%s%s & %s & %s & %s \\\\", ifelse(cl$Predicted == "Total", "\\midrule\n", ""), esc(cl$Predicted),
          fmt(cl[["Actual no (0)"]]), fmt(cl[["Actual yes (1)"]]), fmt(cl$Total)),
  "\\bottomrule", "\\end{tabular}"), file.path(out, "tables", "tab_classification.tex"))

# ---- 17. Table 3: three cases ----------------------------------------------------------------
group_words <- c(QB = "quarterback", "Special teams" = "special teams player", DB = "defensive back",
                 RB = "running back", WR = "wide receiver", TE = "tight end", OL = "offensive lineman",
                 DL = "defensive lineman", LB = "linebacker")
case <- paste0(sc$age, "-year-old ", group_words[sc$position_group])
writeLines(c(
  "% Written by scripts/14_report_inputs.R from output/tables/model_scenario_predictions.csv. Do not edit.",
  paste0("\\begin{tabular}{", P("3.6cm"), P("3cm"), P("4cm"), P("3.6cm"), "}"), "\\toprule",
  "\\textbf{Case} & \\textbf{Predicted wAV (AV points)} & \\textbf{Predicted probability of starting 3+ seasons} & \\textbf{Players in the data with this group and age} \\\\",
  "\\midrule",
  sprintf("%s & %s & %s & %s \\\\", esc(case), fmt(sc$predicted_wav_av_points, 2),
          fmt(sc$predicted_probability_starter_3plus, 3), fmt(pn)),
  "\\bottomrule", "\\end{tabular}"), file.path(out, "tables", "tab_scenarios.tex"))

# ---- 18. Appendices: codebook and wrangling log, from the markdown files ---------------------
inline <- function(s) {                      # markdown text -> LaTeX
  vapply(s, function(x) {
    parts <- strsplit(x, "`", fixed = TRUE)[[1]]
    for (i in seq_along(parts)) {
      if (i %% 2 == 0) {
        parts[i] <- paste0("\\texttt{", gsub("(\\\\_|/)", "\\1\\\\allowbreak{}", esc(parts[i])), "}")
      } else {
        p <- esc(parts[i])
        p <- gsub("\\*\\*(.+?)\\*\\*", "\\\\textbf{\\1}", p, perl = TRUE)
        p <- gsub("\\*(.+?)\\*", "\\\\emph{\\1}", p, perl = TRUE)
        parts[i] <- p
      }
    }
    unic(paste(parts, collapse = ""))
  }, character(1), USE.NAMES = FALSE)
}
md_table <- function(lines, widths, header_rows = 1) {
  rows <- lapply(strsplit(lines, "|", fixed = TRUE), function(x) trimws(x[-1]))
  head <- rows[[1]]; body <- rows[-(1:2)]
  stopifnot(all(lengths(body) == length(head)))
  hdr <- paste(paste0("\\textbf{", inline(head), "}"), collapse = " & ")
  c(paste0("\\begin{longtable}{", paste(P(widths), collapse = ""), "}"),
    "\\toprule", paste(hdr, "\\\\"), "\\midrule", "\\endfirsthead",
    "\\toprule", paste(hdr, "\\\\"), "\\midrule", "\\endhead",
    "\\bottomrule", "\\endlastfoot",
    vapply(body, function(r) paste(paste(inline(r), collapse = " & "), "\\\\"), character(1)),
    "\\end{longtable}")
}
md_doc <- function(md, widths) {             # a whole markdown file -> LaTeX (headings, lists, one table)
  outl <- character(0); i <- 1; depth <- 0
  close_lists <- function(to) { while (depth > to) { outl <<- c(outl, "\\end{itemize}"); depth <<- depth - 1 } }
  while (i <= length(md)) {
    x <- md[i]
    if (grepl("^\\|", x)) {
      close_lists(0); j <- i; while (j <= length(md) && grepl("^\\|", md[j])) j <- j + 1
      outl <- c(outl, "\\begin{landscape}", "\\scriptsize", "\\setlength{\\tabcolsep}{2pt}",
                md_table(md[i:(j - 1)], widths), "\\end{landscape}"); i <- j; next
    }
    if (grepl("^# ", x)) { i <- i + 1; next }                       # the file's own title
    if (grepl("^## ", x)) { close_lists(0); outl <- c(outl, paste0("\\subsection*{", inline(sub("^## ", "", x)), "}")) }
    else if (grepl("^ *- ", x)) {
      lev <- if (grepl("^  +- ", x)) 2 else 1
      while (depth < lev) { outl <- c(outl, "\\begin{itemize}"); depth <- depth + 1 }
      close_lists(lev)
      outl <- c(outl, paste("\\item", inline(sub("^ *- ", "", x))))
    } else if (grepl("^\\*[^*].*[^*]\\*$", x)) {                    # a whole line in italics
      close_lists(0); outl <- c(outl, "", paste0("\\emph{", inline(sub("^\\*(.*)\\*$", "\\1", x)), "}"), "")
    } else if (nzchar(trimws(x))) { close_lists(0); outl <- c(outl, "", inline(x), "") }
    else close_lists(0)
    i <- i + 1
  }
  close_lists(0); outl
}
cb <- readLines("documentation/codebook.md", warn = FALSE)
writeLines(c("% Written by scripts/14_report_inputs.R from documentation/codebook.md. Do not edit.",
             md_doc(cb, c("1.7cm", "1.8cm", "3.3cm", "1.2cm", "1.1cm", "2cm", "2.2cm", "1.2cm", "1.8cm", "2.6cm", "2.4cm"))),
           file.path(out, "tables", "appendix_codebook.tex"))
writeLines(c("% Written by scripts/14_report_inputs.R from documentation/wrangling_log.md. Do not edit.",
             md_doc(wl_md, c("0.8cm", "1.6cm", "2.6cm", "5.5cm", "5cm", "1.6cm", "1.2cm", "2.6cm"))),
           file.path(out, "tables", "appendix_wrangling_log.tex"))

# ---- 19. Figures -----------------------------------------------------------------------------
figs <- c("fig02_players_by_round_and_group", "fig03_wav_by_round", "fig06_group_avg_wav_heatmap",
          "fig10_round_to_round_change_by_group", "fig09_spread_and_cv_by_round", "correlation_heatmap",
          "model_wav_predicted_vs_actual", "model_wav_errors_vs_predicted", "model_starter_predicted_probability")
src <- file.path("output/figures", paste0(figs, ".pdf"))
stopifnot(all(file.exists(src)))
old <- setdiff(list.files(file.path(out, "figures")), basename(src))
if (length(old)) stop("Unexpected files in report/static/figures: ", paste(old, collapse = ", "))
invisible(file.copy(src, file.path(out, "figures"), overwrite = TRUE))

# ---- 20. Bibliography ------------------------------------------------------------------------
lock <- readLines("renv.lock", warn = FALSE)
lock_ver <- function(p) { i <- grep(sprintf('^ {6}"Package": "%s"', p), lock); sub('.*: "(.*)",?$', "\\1", lock[i + 1]) }
man <- read.csv("documentation/raw_file_manifest.csv", stringsAsFactors = FALSE)
dl_date <- as.Date(substr(man$downloaded[grepl("Draft.xls$", man$file)][1], 1, 10))
gl_date <- as.Date(substr(man$downloaded[grepl("Glossary", man$file)], 1, 10))
writeLines(c(
  "% references.bib: written by scripts/14_report_inputs.R (dates from documentation/raw_file_manifest.csv,",
  "% versions from R and renv.lock). Do not edit; change the script and rerun it.",
  "@dataset{pfr_draft,",
  "  author    = {{Pro-Football-Reference.com}},",
  sprintf("  title     = {``NFL Draft'' tables, %d--%d},", yrs[1], yrs[2]),
  sprintf("  year      = {%s},", format(dl_date, "%Y")),
  "  publisher = {Sports Reference LLC},",
  "  url       = {https://www.pro-football-reference.com/years/2009/draft.htm#drafts},",
  sprintf("  note      = {And the same address for each draft year %d--%d. Generated %s},", yrs[1], yrs[2],
          format(dl_date, "%m/%d/%Y")),
  "}", "",
  "@online{pfr_glossary,",
  "  author       = {{Pro-Football-Reference.com}},",
  "  title        = {Glossary},",
  "  organization = {Sports Reference LLC},",
  "  url          = {https://www.pro-football-reference.com/about/glossary.htm},",
  sprintf("  note         = {Copied %s},", sub("^0", "", format(gl_date, "%d %B %Y"))),
  "}", "",
  "@online{pfr_av,",
  "  author       = {{Pro-Football-Reference.com}},",
  "  title        = {Approximate Value},",
  "  organization = {Sports Reference LLC},",
  "  url          = {https://www.pro-football-reference.com/about/approximate_value.htm},",
  "}", "",
  "@manual{rcore,",
  "  author       = {{R Core Team}},",
  "  title        = {R: A Language and Environment for Statistical Computing},",
  sprintf("  version      = {%s.%s},", R.version$major, R.version$minor),
  sprintf("  year         = {%s},", R.version$year),
  "  organization = {R Foundation for Statistical Computing},",
  "  address      = {Vienna, Austria},",
  sprintf("  note         = {Packages: ggplot2 %s, patchwork %s, rvest %s, scales %s},",
          lock_ver("ggplot2"), lock_ver("patchwork"), lock_ver("rvest"), lock_ver("scales")),
  "}"), file.path(out, "references.bib"))

# ---- 21. Report ------------------------------------------------------------------------------
chk <- nums[!is.na(nums$matches_draft), ]
cat("Numbers written:", nrow(nums), "commands;", sum(chk$matches_draft), "of", nrow(chk),
    "match the value typed in the draft.\n")
if (any(!chk$matches_draft)) { cat("Differ from the draft:\n"); print(chk[!chk$matches_draft, c("command", "shown", "draft")], row.names = FALSE) }
cat("Claim checks:", sum(claims$holds), "of", nrow(claims), "hold.\n")
if (any(!claims$holds)) { cat("Do not hold:\n"); print(claims[!claims$holds, "claim"]) }
cat("Wrote", file.path(out, "numbers.tex"), "and", file.path(out, "references.bib"), "\n")
cat("Tables:", paste(list.files(file.path(out, "tables")), collapse = ", "), "\n")
cat("Figures copied:", length(src), "\n")
