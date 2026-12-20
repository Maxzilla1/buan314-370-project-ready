# 07_explore.R
# Computes the summary table for each approved sub-question in documentation/eda_plan.md
# (sub-questions 2, 3, 6, 9, 10, 11 and 12, as kept by the student). Numbers only:
# no charts, no interpretation. Changes no data.
#
# Reads:  data/processed/draft_clean.csv, documentation/codebook.md (variable labels)
# Writes: output/tables/qNN_*.csv  (NN = sub-question number)
#
# Rules for every table
#   - Every mean, median and percentage has its count beside it; percentages also show
#     the denominator.
#   - Any group with fewer than 30 rows behind its numbers is flagged "under 30".
#   - Column headings use the variable labels from the codebook.
#   - Missing wAV (242 players with no games recorded) is left out of means and medians;
#     the count with a value and the count missing are both shown.
# Run from the project folder:  Rscript scripts/07_explore.R

if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")
d <- read.csv("data/processed/draft_clean.csv", check.names = FALSE, na.strings = "")
out_dir <- "output/tables"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# ---- Labels from the codebook ---------------------------------------------------------------
cb <- grep("^\\| `", readLines("documentation/codebook.md", encoding = "UTF-8"), value = TRUE)
cb <- strsplit(cb, " \\| ")
L <- setNames(vapply(cb, function(p) trimws(p[2]), ""), vapply(cb, function(p) gsub("[`| ]", "", p[1]), ""))
for (v in c("wav", "round", "position_group", "side", "draft_year", "played_nfl_game", "played_in_2026",
            "comparison_period", "group_avg_wav", "group_n", "wav_vs_group"))
  if (is.na(L[v]) || L[v] == "") stop("No codebook label for ", v)
W  <- L[["wav"]]                     # "Weighted career Approximate Value"
WG <- L[["wav_vs_group"]]            # "wAV minus the similar-player average"

FLAG_UNDER <- 30
flag <- function(n) ifelse(n < FLAG_UNDER, "under 30", "")
r2 <- function(x) round(x, 2)
pct <- function(k, n) { p <- round(100 * k / n, 1); p[n == 0] <- NA; p }   # works for one value or many

# wAV summary for one group of rows.
wav_summary <- function(x) {
  v <- x[!is.na(x)]; k <- length(v)
  q <- if (k) r2(quantile(v, c(.25, .5, .75), names = FALSE, type = 7)) else rep(NA, 3)
  c(n_all = length(x), n = k, miss = length(x) - k, mean = if (k) r2(mean(v)) else NA,
    q1 = q[1], median = q[2], q3 = q[3])
}
wav_heads <- c("Players (n)", paste0(W, ": players with a value (n)"), paste0(W, ": players missing (n)"),
               paste0(W, ": mean"), paste0(W, ": 25th percentile"), paste0(W, ": median"),
               paste0(W, ": 75th percentile"), "Flag (fewer than 30 players with a value)")

save <- function(df, name) {
  path <- file.path(out_dir, name)
  write.csv(df, path, row.names = FALSE, na = "", fileEncoding = "UTF-8")
  cat(sprintf("\n=== %s  (%d rows)\n", path, nrow(df)))
  print(df, row.names = FALSE, right = FALSE)
}

periods <- list(`All drafts 2009–2019` = rep(TRUE, nrow(d)), `Drafted 2009–2016` = d$comparison_period)

# ---- Sub-question 2: players per round, position group and side ----------------------------------
q2 <- do.call(rbind, lapply(c("round", "position_group", "side"), function(v) {
  t <- table(d[[v]])
  if (v == "position_group") t <- sort(t, decreasing = TRUE)
  data.frame(Variable = L[[v]], Value = names(t), `Players (n)` = as.integer(t), `Out of (n)` = nrow(d),
             `Share of players (%)` = pct(as.integer(t), nrow(d)), `Flag (fewer than 30 players)` = flag(as.integer(t)),
             check.names = FALSE)
}))
save(q2, "q02_players_by_round_group_side.csv")

# ---- Sub-question 3: wAV by draft round ---------------------------------------------------------------
q3 <- do.call(rbind, lapply(names(periods), function(p) do.call(rbind, lapply(1:7, function(r) {
  s <- wav_summary(d$wav[periods[[p]] & d$round == r])
  df <- data.frame(p, r, t(s), flag(s[["n"]]), check.names = FALSE)
  names(df) <- c("Players included", L[["round"]], wav_heads); df
}))))
save(q3, "q03_wav_by_round.csv")
q3b <- do.call(rbind, lapply(names(periods), function(p) {
  a <- wav_summary(d$wav[periods[[p]] & d$round == 1]); b <- wav_summary(d$wav[periods[[p]] & d$round == 7])
  data.frame(`Players included` = p,
             `Round 1: players with a value (n)` = a[["n"]], `Round 7: players with a value (n)` = b[["n"]],
             x1 = a[["mean"]], x2 = b[["mean"]], x3 = r2(a[["mean"]] - b[["mean"]]),
             x4 = a[["median"]], x5 = b[["median"]], x6 = a[["median"]] - b[["median"]], check.names = FALSE)
}))
names(q3b)[4:9] <- paste0(W, c(": mean, round 1", ": mean, round 7", ": mean, round 1 minus round 7",
                              ": median, round 1", ": median, round 7", ": median, round 1 minus round 7"))
save(q3b, "q03_round1_vs_round7.csv")

# ---- Sub-question 6: mean wAV by round and position group (2009–2016) ------------------------------
grp <- c("QB", "RB", "WR", "TE", "OL", "DL", "LB", "DB", "Special teams")
base <- d[d$comparison_period, ]
q6 <- do.call(rbind, lapply(grp, function(g) do.call(rbind, lapply(1:7, function(r) {
  s <- wav_summary(base$wav[base$round == r & base$position_group == g])
  df <- data.frame(g, r, s[["n_all"]], s[["n"]], s[["miss"]], s[["mean"]], s[["median"]], flag(s[["n"]]), check.names = FALSE)
  names(df) <- c(L[["position_group"]], L[["round"]], "Players drafted 2009–2016 (n)",
                 paste0(W, ": players with a value (n)"), paste0(W, ": players missing (n)"),
                 paste0(W, ": mean (= ", L[["group_avg_wav"]], ")"), paste0(W, ": median"),
                 "Flag (fewer than 30 players with a value)"); df
}))))
save(q6, "q06_wav_by_round_and_group.csv")
# Check: the means equal the group_avg_wav column built by script 04.
chk <- merge(q6[, c(1, 2, 6)], unique(d[, c("position_group", "round", "group_avg_wav")]),
             by.x = names(q6)[1:2], by.y = c("position_group", "round"))
stopifnot(all(abs(chk[[3]] - round(chk$group_avg_wav, 2)) < 1e-9 | (is.na(chk[[3]]) & is.na(chk$group_avg_wav))))

# ---- Sub-question 9: spread around the similar-player average, by round ------------------------
q9 <- do.call(rbind, lapply(names(periods), function(p) do.call(rbind, lapply(1:7, function(r) {
  x <- d$wav_vs_group[periods[[p]] & d$round == r]; v <- x[!is.na(x)]; k <- length(v)
  q <- quantile(v, c(.25, .5, .75), names = FALSE)
  df <- data.frame(p, r, k, length(x) - k, r2(sd(v)), r2(q[1]), r2(q[2]), r2(q[3]), r2(q[3] - q[1]), r2(mean(v)),
                   sum(v > 0), pct(sum(v > 0), k), sum(v < 0), pct(sum(v < 0), k), flag(k), check.names = FALSE)
  names(df) <- c("Players included", L[["round"]], paste0(WG, ": players with a value (n)"), paste0(WG, ": players missing (n)"),
                 paste0(WG, ": standard deviation"), paste0(WG, ": 25th percentile"), paste0(WG, ": median"),
                 paste0(WG, ": 75th percentile"), paste0(WG, ": interquartile range"), paste0(WG, ": mean"),
                 "Above 0 (n)", "Above 0 (% of players with a value)", "Below 0 (n)", "Below 0 (% of players with a value)",
                 "Flag (fewer than 30 players with a value)"); df
}))))
save(q9, "q09_spread_vs_group_by_round.csv")

# ---- Sub-question 10: change in the similar-player average from one round to the next --------
q10 <- do.call(rbind, lapply(grp, function(g) do.call(rbind, lapply(1:6, function(r) {
  a <- q6[q6[[1]] == g & q6[[2]] == r, ]; b <- q6[q6[[1]] == g & q6[[2]] == r + 1, ]
  ua <- mean(base$wav[base$position_group == g & base$round == r], na.rm = TRUE)       # unrounded means,
  ub <- mean(base$wav[base$position_group == g & base$round == r + 1], na.rm = TRUE)   # so the difference is exact
  df <- data.frame(g, sprintf("%d to %d", r, r + 1), a[[6]], a[[4]], b[[6]], b[[4]], r2(ifelse(is.nan(ua - ub), NA, ua - ub)),
                   flag(min(a[[4]], b[[4]])), check.names = FALSE)
  names(df) <- c(L[["position_group"]], "Rounds compared", paste0(L[["group_avg_wav"]], ": earlier round"),
                 "Players behind it, earlier round (n)", paste0(L[["group_avg_wav"]], ": later round"),
                 "Players behind it, later round (n)", "Earlier round minus later round (AV points)",
                 "Flag (either side has fewer than 30 players)"); df
}))))
save(q10, "q10_round_to_round_change_by_group.csv")

# ---- Sub-question 11: players who never recorded an NFL game ------------------------------------
not_played <- function(rows, by, label) do.call(rbind, lapply(sort(unique(by[rows])), function(v) {
  i <- rows & by == v; n <- sum(i); k <- sum(!d$played_nfl_game[i])
  df <- data.frame(v, n, k, pct(k, n), sum(i & is.na(d$wav)), flag(n), check.names = FALSE)
  names(df) <- c(label, "Players (n)", paste0(L[["played_nfl_game"]], " = FALSE (n)"),
                 paste0(L[["played_nfl_game"]], " = FALSE (% of players)"), paste0(W, ": players missing (n)"),
                 "Flag (fewer than 30 players)"); df
}))
q11a <- not_played(rep(TRUE, nrow(d)), d$round, L[["round"]])
save(q11a, "q11_not_played_by_round.csv")
q11b <- not_played(rep(TRUE, nrow(d)), factor(d$position_group, grp), L[["position_group"]])
q11b[[1]] <- as.character(q11b[[1]])
save(q11b, "q11_not_played_by_group.csv")
q11c <- do.call(rbind, lapply(grp, function(g) do.call(rbind, lapply(1:7, function(r) {
  i <- d$comparison_period & d$position_group == g & d$round == r
  df <- data.frame(g, r, sum(i), sum(i & !is.na(d$wav)), sum(i & is.na(d$wav)), sum(i & !d$played_nfl_game),
                   flag(sum(i & !is.na(d$wav))), check.names = FALSE)
  names(df) <- c(L[["position_group"]], L[["round"]], "Players drafted 2009–2016 (n)",
                 paste0("In the similar-player average (", L[["group_n"]], ")"),
                 paste0("Left out of the average: ", W, " missing (n)"),
                 paste0(L[["played_nfl_game"]], " = FALSE (n)"), "Flag (fewer than 30 players in the average)"); df
}))))
stopifnot(all(q11c[[4]] == q6[[4]][match(paste(q11c[[1]], q11c[[2]]), paste(q6[[1]], q6[[2]]))]))
save(q11c, "q11_left_out_of_averages.csv")

# ---- Sub-question 12: wAV by draft year ------------------------------------------------------------
sets <- list(`All rounds` = rep(TRUE, nrow(d)), `Round 1` = d$round == 1, `Round 4` = d$round == 4, `Round 7` = d$round == 7)
q12 <- do.call(rbind, lapply(names(sets), function(s) do.call(rbind, lapply(2009:2019, function(y) {
  i <- sets[[s]] & d$draft_year == y; w <- wav_summary(d$wav[i])
  df <- data.frame(s, y, ifelse(y <= 2016, "yes", "no"), w[["n_all"]], w[["n"]], w[["miss"]], w[["mean"]], w[["median"]],
                   sum(d$played_in_2026[i]), pct(sum(d$played_in_2026[i]), w[["n_all"]]), flag(w[["n"]]), check.names = FALSE)
  names(df) <- c("Rounds included", L[["draft_year"]], L[["comparison_period"]], "Players (n)",
                 paste0(W, ": players with a value (n)"), paste0(W, ": players missing (n)"), paste0(W, ": mean"),
                 paste0(W, ": median"), paste0(L[["played_in_2026"]], " (n)"), paste0(L[["played_in_2026"]], " (% of players)"),
                 "Flag (fewer than 30 players with a value)"); df
}))))
save(q12, "q12_wav_by_draft_year.csv")

cat("\nTables written to", out_dir, "\n")
