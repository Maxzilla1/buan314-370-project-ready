# 09_check_q06.R
# Checks on the sub-question 6 pattern (drop in average wAV between rounds, by position
# group, drafted 2009-2016), requested by the student on 2026-12-20. Numbers only; no
# interpretation. Changes no data: "missing counted as 0" in check 2 is done inside this
# script only and is not written back to the data.
#
# Each check recomputes two drops per position group, with the counts behind them:
#   round 1 minus round 7, and round 1 minus round 2.
#   Baseline: means of players with a wAV (the q06 table).
#   Check 1:  baseline split into drafts 2009-2012 and 2013-2016           (small groups)
#   Check 2:  means with missing wAV counted as 0                          (players left out)
#   Check 3:  medians instead of means                                     (extreme values)
#   Check 4:  means leaving out players still playing in 2026              (unfinished careers)
#
# Reads:  data/processed/draft_clean.csv, documentation/codebook.md (labels)
# Writes: output/tables/q06_check1_halves.csv, q06_check2_missing_as_zero.csv,
#         q06_check3_medians.csv, q06_check4_without_active_2026.csv
# Run from the project folder:  Rscript scripts/09_check_q06.R

if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")
d <- read.csv("data/processed/draft_clean.csv", check.names = FALSE, na.strings = "")
cb <- strsplit(grep("^\\| `", readLines("documentation/codebook.md", encoding = "UTF-8"), value = TRUE), " \\| ")
L <- setNames(vapply(cb, function(p) trimws(p[2]), ""), vapply(cb, function(p) gsub("[`| ]", "", p[1]), ""))
W <- L[["wav"]]
grp <- c("QB", "RB", "WR", "TE", "OL", "DL", "LB", "DB", "Special teams")
base <- d[d$comparison_period, ]
flag <- function(n) ifelse(n < 30, "under 30", "")

# Drops for one set of rows. stat = mean or median; zero = count missing wAV as 0.
drops <- function(rows, stat = mean, zero = FALSE, label) {
  x <- rows$wav; if (zero) x[is.na(x)] <- 0
  cell <- function(g, r) { v <- x[rows$position_group == g & rows$round == r]; v <- v[!is.na(v)]
                           c(n = length(v), s = if (length(v)) stat(v) else NA) }
  df <- do.call(rbind, lapply(grp, function(g) {
    a <- cell(g, 1); b <- cell(g, 2); z <- cell(g, 7)
    data.frame(label, g, a[["n"]], round(a[["s"]], 2), z[["n"]], round(z[["s"]], 2), round(a[["s"]] - z[["s"]], 2),
               b[["n"]], round(b[["s"]], 2), round(a[["s"]] - b[["s"]], 2), flag(min(a[["n"]], z[["n"]])),
               flag(min(a[["n"]], b[["n"]])), check.names = FALSE)
  }))
  st <- "mean or median (see Version)"
  names(df) <- c("Version", L[["position_group"]], "Round 1: players (n)", paste0(W, ": ", st, ", round 1"),
                 "Round 7: players (n)", paste0(W, ": ", st, ", round 7"), "Drop, round 1 minus round 7",
                 "Round 2: players (n)", paste0(W, ": ", st, ", round 2"), "Drop, round 1 minus round 2",
                 "Flag, 1 to 7 (either round under 30)", "Flag, 1 to 2 (either round under 30)")
  df$`Rank of drop 1 to 7 (1 = largest)` <- rank(-df[["Drop, round 1 minus round 7"]], na.last = "keep", ties.method = "min")
  df$`Rank of drop 1 to 2 (1 = largest)` <- rank(-df[["Drop, round 1 minus round 2"]], na.last = "keep", ties.method = "min")
  df
}
save <- function(df, name) {
  write.csv(df, file.path("output/tables", name), row.names = FALSE, na = "", fileEncoding = "UTF-8")
  cat(sprintf("\n=== output/tables/%s\n", name))
  print(df[, c(1, 2, 3, 5, 7, 13, 8, 10, 14, 11, 12)], row.names = FALSE, right = FALSE)
}

baseline <- drops(base, label = "Baseline: means, drafted 2009–2016 (q06)")

# The baseline must reproduce the q06 table.
q6 <- read.csv("output/tables/q06_wav_by_round_and_group.csv", check.names = FALSE)
m <- function(g, r) q6[q6[[1]] == g & q6[[2]] == r, 6]
stopifnot(all(abs(baseline[[4]] - vapply(grp, m, 0, r = 1)) < 1e-9 | is.na(baseline[[4]])),
          all(abs(baseline[[6]] - vapply(grp, m, 0, r = 7)) < 1e-9))

c1 <- rbind(baseline,
            drops(base[base$draft_year <= 2012, ], label = "Drafted 2009–2012"),
            drops(base[base$draft_year >= 2013, ], label = "Drafted 2013–2016"))
save(c1, "q06_check1_halves.csv")
c2 <- rbind(baseline, drops(base, zero = TRUE, label = "Missing wAV counted as 0, drafted 2009–2016"))
save(c2, "q06_check2_missing_as_zero.csv")
c3 <- rbind(baseline, drops(base, stat = median, label = "Medians, drafted 2009–2016"))
save(c3, "q06_check3_medians.csv")
c4 <- rbind(baseline, drops(base[!base$played_in_2026, ], label = "Leaving out players still playing in 2026, drafted 2009–2016"))
save(c4, "q06_check4_without_active_2026.csv")
cat(sprintf("\nPlayers left out in check 4: %d of %d drafted 2009–2016.\n", sum(base$played_in_2026), nrow(base)))
