# 10_check_q09.R
# Checks on the sub-question 9 pattern (round 1 has the largest standard deviation of
# "wAV minus the similar-player average"), requested by the student on 2026-12-20.
# Numbers only; no interpretation. Changes no data: "missing counted as 0" in check 2 and
# the removal of extreme players in check 3 happen inside this script only.
#
#   Check 1: standard deviation divided by the round's mean wAV        (floor / scale)
#   Check 2: standard deviation with missing wAV counted as 0          (players left out)
#   Check 3: standard deviation without the 5 players furthest from
#            their group average in each round                         (extreme values)
#   Check 4: standard deviation by round within each position group    (position mix)
#   Check 5: every check is shown for all drafts 2009-2019 and for
#            drafts 2009-2016                                          (draft year)
#
# Reads:  data/processed/draft_clean.csv, documentation/codebook.md (labels)
# Writes: output/tables/q09_check1_relative_spread.csv, q09_check2_missing_as_zero.csv,
#         q09_check3_without_5_extremes.csv, q09_check4_sd_by_round_and_group.csv
# Run from the project folder:  Rscript scripts/10_check_q09.R

if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")
d <- read.csv("data/processed/draft_clean.csv", check.names = FALSE, na.strings = "")
cb <- strsplit(grep("^\\| `", readLines("documentation/codebook.md", encoding = "UTF-8"), value = TRUE), " \\| ")
L <- setNames(vapply(cb, function(p) trimws(p[2]), ""), vapply(cb, function(p) gsub("[`| ]", "", p[1]), ""))
W <- L[["wav"]]; WG <- L[["wav_vs_group"]]
r2 <- function(x) round(x, 2)
flag <- function(n) ifelse(n < 30, "under 30", "")
periods <- list(`All drafts 2009–2019` = rep(TRUE, nrow(d)), `Drafted 2009–2016` = d$comparison_period)
grp <- c("QB", "RB", "WR", "TE", "OL", "DL", "LB", "DB", "Special teams")
save <- function(df, name) {
  write.csv(df, file.path("output/tables", name), row.names = FALSE, na = "", fileEncoding = "UTF-8")
  cat(sprintf("\n=== output/tables/%s\n", name)); print(df, row.names = FALSE, right = FALSE)
}
rank_col <- function(df, col, by = "Players included")
  ave(-df[[col]], df[[by]], FUN = function(z) rank(z, na.last = "keep", ties.method = "min"))

# Baseline standard deviation, which must match the q09 table.
q9 <- read.csv("output/tables/q09_spread_vs_group_by_round.csv", check.names = FALSE)
base_sd <- function(p, r) { v <- d$wav_vs_group[periods[[p]] & d$round == r]; sd(v, na.rm = TRUE) }
for (p in names(periods)) for (r in 1:7)
  stopifnot(abs(r2(base_sd(p, r)) - q9[q9[[1]] == p & q9[[2]] == r, 5]) < 1e-9)

# ---- Check 1: relative spread ------------------------------------------------------------------
c1 <- do.call(rbind, lapply(names(periods), function(p) do.call(rbind, lapply(1:7, function(r) {
  i <- periods[[p]] & d$round == r & !is.na(d$wav)
  s <- sd(d$wav_vs_group[i]); m <- mean(d$wav[i])
  data.frame(p, r, sum(i), r2(s), r2(m), r2(s / m), flag(sum(i)), check.names = FALSE)
}))))
names(c1) <- c("Players included", L[["round"]], paste0(WG, ": players with a value (n)"), paste0(WG, ": standard deviation"),
               paste0(W, ": mean"), "Standard deviation divided by mean wAV", "Flag (fewer than 30 players)")
c1$`Rank of standard deviation (1 = largest)` <- rank_col(c1, paste0(WG, ": standard deviation"))
c1$`Rank of relative spread (1 = largest)`    <- rank_col(c1, "Standard deviation divided by mean wAV")
save(c1, "q09_check1_relative_spread.csv")

# ---- Check 2: missing wAV counted as 0 ----------------------------------------------------------
dev0 <- ifelse(is.na(d$wav), 0 - d$group_avg_wav, d$wav_vs_group)
c2 <- do.call(rbind, lapply(names(periods), function(p) do.call(rbind, lapply(1:7, function(r) {
  i <- periods[[p]] & d$round == r
  data.frame(p, r, sum(i & !is.na(d$wav)), r2(base_sd(p, r)), sum(i), sum(i & is.na(d$wav)), r2(sd(dev0[i])),
             flag(sum(i)), check.names = FALSE)
}))))
names(c2) <- c("Players included", L[["round"]], "Players with a value (n)", "Standard deviation, missing left out (q09)",
               "All players (n)", "Missing counted as 0 (n)", "Standard deviation, missing counted as 0", "Flag (fewer than 30 players)")
c2$`Rank, missing left out (1 = largest)`     <- rank_col(c2, "Standard deviation, missing left out (q09)")
c2$`Rank, missing counted as 0 (1 = largest)` <- rank_col(c2, "Standard deviation, missing counted as 0")
save(c2, "q09_check2_missing_as_zero.csv")

# ---- Check 3: without the 5 players furthest from their group average in each round ----------
c3 <- do.call(rbind, lapply(names(periods), function(p) do.call(rbind, lapply(1:7, function(r) {
  v <- d$wav_vs_group[periods[[p]] & d$round == r]; v <- v[!is.na(v)]
  far <- order(-abs(v))[1:5]; kept <- v[-far]
  data.frame(p, r, length(v), r2(sd(v)), length(kept), r2(sd(kept)), r2(min(abs(v[far]))), r2(max(abs(v[far]))),
             flag(length(kept)), check.names = FALSE)
}))))
names(c3) <- c("Players included", L[["round"]], "Players with a value (n)", "Standard deviation, all (q09)",
               "Players after removing 5 (n)", "Standard deviation, without the 5 furthest",
               "Distance from group average of the 5 removed: smallest", "Distance from group average of the 5 removed: largest",
               "Flag (fewer than 30 players)")
c3$`Rank, all (1 = largest)`             <- rank_col(c3, "Standard deviation, all (q09)")
c3$`Rank, without the 5 (1 = largest)`   <- rank_col(c3, "Standard deviation, without the 5 furthest")
save(c3, "q09_check3_without_5_extremes.csv")

# ---- Check 4: standard deviation by round within each position group ---------------------------
c4 <- do.call(rbind, lapply(names(periods), function(p) do.call(rbind, lapply(grp, function(g) do.call(rbind, lapply(1:7, function(r) {
  v <- d$wav_vs_group[periods[[p]] & d$round == r & d$position_group == g]; v <- v[!is.na(v)]
  data.frame(p, g, r, length(v), if (length(v) > 1) r2(sd(v)) else NA, flag(length(v)), check.names = FALSE)
}))))))
names(c4) <- c("Players included", L[["position_group"]], L[["round"]], paste0(WG, ": players with a value (n)"),
               paste0(WG, ": standard deviation"), "Flag (fewer than 30 players)")
c4$`Rank within group (1 = largest)` <- ave(-c4[[5]], c4[[1]], c4[[2]], FUN = function(z) rank(z, na.last = "keep", ties.method = "min"))
save(c4, "q09_check4_sd_by_round_and_group.csv")
cat("\nBaseline standard deviations match the q09 table.\n")
