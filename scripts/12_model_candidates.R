# 12_model_candidates.R
# Prompt 8.1: evidence for candidate predictors of the two targets, before any model is fitted.
#   Numeric target:    wav            (Weighted career Approximate Value, AV points)
#   Yes-or-no target:  starter_3plus  (1 = primary starter in 3 or more seasons, 0 = otherwise)
# The moment of prediction is the day of the draft (predictive problem statement, proposal.md).
#
# Fits nothing. Changes no data. Every correlation uses the rows where both values are present,
# and the count of those rows is saved next to it.
#
# Reads:  data/processed/draft_clean.csv, documentation/codebook.md (labels)
# Writes: output/tables/model_candidates_numeric.csv
#         output/tables/model_candidates_categorical.csv
#         output/tables/model_candidates_categorical_summary.csv
#         output/tables/model_candidates_pairs.csv
#         output/tables/model_candidates_columns_flagged.csv
# Run from the project folder:  Rscript scripts/12_model_candidates.R

if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")
d <- read.csv("data/processed/draft_clean.csv", na.strings = "")
out <- "output/tables"

pair_r <- function(x, y) {                       # Pearson r on rows where both are present
  ok <- !is.na(x) & !is.na(y)
  c(r = round(cor(x[ok], y[ok]), 3), n = sum(ok))
}

# ---- 1. Numeric candidates known on the day of the draft -----------------------------------------
num_cand <- c("round", "pick", "age", "draft_year")
num_tab <- do.call(rbind, lapply(num_cand, function(v) {
  a <- pair_r(d[[v]], d$wav); b <- pair_r(d[[v]], d$starter_3plus)
  data.frame(variable = v, r_with_wav = a[["r"]], n_wav = a[["n"]],
             r_with_starter_3plus = b[["r"]], n_starter_3plus = b[["n"]],
             missing_values = sum(is.na(d[[v]])))
}))
write.csv(num_tab, file.path(out, "model_candidates_numeric.csv"), row.names = FALSE)

# ---- 2. Categorical candidates known on the day of the draft --------------------------------------
cat_cand <- c("position_group", "side", "position")
cat_tab <- do.call(rbind, lapply(cat_cand, function(v) {
  lv <- sort(unique(d[[v]]))
  do.call(rbind, lapply(lv, function(g) {
    w <- d$wav[d[[v]] == g & !is.na(d$wav)]; s <- d$starter_3plus[d[[v]] == g]
    data.frame(variable = v, category = g,
               mean_wav = round(mean(w), 2), n_wav = length(w),
               share_starter_3plus = round(mean(s), 3), n_yes = sum(s), n_all = length(s))
  }))
}))
write.csv(cat_tab, file.path(out, "model_candidates_categorical.csv"), row.names = FALSE)

# One line per categorical candidate: highest minus lowest group, with the groups and counts.
# Categories with fewer than 10 players are left out of the highest/lowest pick and counted.
cat_sum <- do.call(rbind, lapply(cat_cand, function(v) {
  t <- cat_tab[cat_tab$variable == v, ]
  tw <- t[t$n_wav >= 10, ]; ts <- t[t$n_all >= 10, ]
  hi_w <- tw[which.max(tw$mean_wav), ]; lo_w <- tw[which.min(tw$mean_wav), ]
  hi_s <- ts[which.max(ts$share_starter_3plus), ]; lo_s <- ts[which.min(ts$share_starter_3plus), ]
  data.frame(variable = v, categories = nrow(t), categories_under_10 = sum(t$n_all < 10),
             wav_highest = sprintf("%s %.2f (n = %d)", hi_w$category, hi_w$mean_wav, hi_w$n_wav),
             wav_lowest  = sprintf("%s %.2f (n = %d)", lo_w$category, lo_w$mean_wav, lo_w$n_wav),
             wav_difference = round(hi_w$mean_wav - lo_w$mean_wav, 2),
             starter_highest = sprintf("%s %.1f%% (%d of %d)", hi_s$category, 100 * hi_s$share_starter_3plus, hi_s$n_yes, hi_s$n_all),
             starter_lowest  = sprintf("%s %.1f%% (%d of %d)", lo_s$category, 100 * lo_s$share_starter_3plus, lo_s$n_yes, lo_s$n_all),
             starter_difference_points = round(100 * (hi_s$share_starter_3plus - lo_s$share_starter_3plus), 1))
}))
write.csv(cat_sum, file.path(out, "model_candidates_categorical_summary.csv"), row.names = FALSE)

# ---- 3. Pairs of numeric candidates correlated above 0.8 ------------------------------------------
# Includes the flagged numeric columns that are built from draft-day variables, so the overlap shows.
pair_vars <- c(num_cand, "group_avg_wav", "group_n")
pairs <- t(combn(pair_vars, 2))
pair_tab <- do.call(rbind, lapply(seq_len(nrow(pairs)), function(i) {
  a <- pair_r(as.numeric(d[[pairs[i, 1]]]), as.numeric(d[[pairs[i, 2]]]))
  data.frame(variable_1 = pairs[i, 1], variable_2 = pairs[i, 2], r = a[["r"]], n = a[["n"]],
             above_0.8 = abs(a[["r"]]) > 0.8)
}))
write.csv(pair_tab, file.path(out, "model_candidates_pairs.csv"), row.names = FALSE)

# ---- 4. Every other column, and why it is flagged ---------------------------------------------------
after_draft <- c("last_year", "all_pro_first_team", "pro_bowls", "drav", "games",
                 "pass_cmp", "pass_att", "pass_yds", "pass_td", "pass_int", "rush_att", "rush_yds", "rush_td",
                 "receptions", "rec_yds", "rec_td", "solo_tackles", "def_int", "sacks",
                 "played_in_2026", "played_nfl_game")
flag <- rbind(
  data.frame(variable = after_draft, flag = "Not known on the day of the draft (recorded during the career)"),
  data.frame(variable = c("wav_vs_group", "group_avg_wav", "group_n"),
             flag = c("Another version of the target: wav minus the similar-player average",
                      "Built from the target: the average wav of 2009-2016 players in the same round and position group, including the player's own wav when drafted 2009-2016",
                      "Built from the target's rows: the number of 2009-2016 players with a wav in the same round and position group")),
  data.frame(variable = "starter_years", flag = "Not known on the day of the draft, and another version of the yes-or-no target (starter_3plus is starter_years >= 3)"),
  data.frame(variable = "comparison_period", flag = "Built from draft_year (TRUE for 2009-2016); known on draft day but carries the same information"),
  data.frame(variable = "player_id", flag = "Row identifier, not a measurement"))
flag$r_with_wav <- NA_real_; flag$n_wav <- NA_integer_; flag$r_with_starter_3plus <- NA_real_; flag$n_starter_3plus <- NA_integer_
for (i in seq_len(nrow(flag))) {
  v <- flag$variable[i]; if (v == "player_id") next
  a <- pair_r(as.numeric(d[[v]]), d$wav); b <- pair_r(as.numeric(d[[v]]), d$starter_3plus)
  flag[i, c("r_with_wav", "n_wav", "r_with_starter_3plus", "n_starter_3plus")] <- c(a, b)
}
write.csv(flag, file.path(out, "model_candidates_columns_flagged.csv"), row.names = FALSE)

# ---- 5. Rows with every proposed candidate present -------------------------------------------------
prop <- c("round", "pick", "age", "draft_year", "position_group", "side")
cc <- complete.cases(d[, prop])
cat(sprintf("Rows with all six proposed candidates present: %d of %d; with wav as well: %d\n",
            sum(cc), nrow(d), sum(cc & !is.na(d$wav))))
cat("\nNumeric candidates\n"); print(num_tab, row.names = FALSE)
cat("\nCategorical candidates (summary)\n"); print(cat_sum, row.names = FALSE)
cat("\nPairs above 0.8\n"); print(pair_tab[pair_tab$above_0.8, ], row.names = FALSE)
cat("\nposition_group and side, every category\n"); print(cat_tab[cat_tab$variable != "position", ], row.names = FALSE)
