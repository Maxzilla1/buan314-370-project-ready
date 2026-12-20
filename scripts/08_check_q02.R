# 08_check_q02.R
# Three checks on the sub-question 2 pattern (players per round, position group, side),
# requested by the student on 2026-12-20. Counts only; no interpretation. Changes no data.
#
# Reads:  data/processed/draft_clean.csv, documentation/codebook.md (labels)
# Writes: output/tables/q02_check1_round_by_year.csv
#         output/tables/q02_check2_publisher_labels.csv
#         output/tables/q02_check2_db_labels_by_year.csv
#         output/tables/q02_check3_side_by_year.csv
#         output/tables/q02_check3_group_by_year.csv
# Run from the project folder:  Rscript scripts/08_check_q02.R

if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")
d <- read.csv("data/processed/draft_clean.csv", check.names = FALSE, na.strings = "")
cb <- strsplit(grep("^\\| `", readLines("documentation/codebook.md", encoding = "UTF-8"), value = TRUE), " \\| ")
L <- setNames(vapply(cb, function(p) trimws(p[2]), ""), vapply(cb, function(p) gsub("[`| ]", "", p[1]), ""))
out <- "output/tables"
years <- 2009:2019
save <- function(df, name) {
  write.csv(df, file.path(out, name), row.names = FALSE, na = "", fileEncoding = "UTF-8")
  cat(sprintf("\n=== %s/%s\n", out, name)); print(df, row.names = FALSE, right = FALSE)
}
wide <- function(by, levels) {
  t <- table(factor(by, levels), factor(d$draft_year, years))
  df <- data.frame(Value = levels, unclass(t)[, , drop = FALSE], Total = as.integer(rowSums(t)),
                   check.names = FALSE, row.names = NULL)
  df <- rbind(df, data.frame(Value = "All players", t(colSums(t)), Total = sum(t), check.names = FALSE))
  df
}

# ---- Check 1: players per round in each draft year ---------------------------------------------
c1 <- wide(d$round, 1:7)
names(c1)[1] <- L[["round"]]
c1$`Years above 32 players (of 11)` <- c(rowSums(as.matrix(c1[1:7, as.character(years)]) > 32), NA)
c1$`Years at 32 or fewer (of 11)`   <- c(rowSums(as.matrix(c1[1:7, as.character(years)]) <= 32), NA)
c1$`Fewest in a year` <- c(apply(as.matrix(c1[1:7, as.character(years)]), 1, min), NA)
c1$`Most in a year`   <- c(apply(as.matrix(c1[1:7, as.character(years)]), 1, max), NA)
save(c1, "q02_check1_round_by_year.csv")

# ---- Check 2: counts by the publisher's own position label ---------------------------------------
pos <- sort(table(d$position), decreasing = TRUE)
c2 <- data.frame(x1 = names(pos), x2 = as.integer(pos), x3 = round(100 * as.integer(pos) / nrow(d), 1),
                 x4 = d$position_group[match(names(pos), d$position)], check.names = FALSE)
c2$x5 <- as.integer(table(d$position_group)[c2$x4])
c2$x6 <- as.integer(tapply(d$position, d$position_group, function(z) length(unique(z)))[c2$x4])
c2$x7 <- vapply(c2$x1, function(p) paste(range(d$draft_year[d$position == p]), collapse = "–"), "")
c2$x8 <- ifelse(c2$x2 < 30, "under 30", "")
names(c2) <- c(L[["position"]], "Players (n)", "Share of 2,800 players (%)", L[["position_group"]],
               "Players in the group (n)", "Labels combined in the group (n)", "Draft years the label is used",
               "Flag (fewer than 30 players)")
save(c2, "q02_check2_publisher_labels.csv")
# The three publisher labels inside the DB group, by draft year.
c2b <- local({ t <- table(factor(d$position[d$position_group == "DB"], c("DB", "CB", "S")),
                          factor(d$draft_year[d$position_group == "DB"], years))
  df <- data.frame(Value = c("DB", "CB", "S"), unclass(t), Total = as.integer(rowSums(t)), check.names = FALSE, row.names = NULL)
  rbind(df, data.frame(Value = "DB group (all three)", t(colSums(t)), Total = sum(t), check.names = FALSE)) })
names(c2b)[1] <- L[["position"]]
save(c2b, "q02_check2_db_labels_by_year.csv")

# ---- Check 3: side and position group in each draft year ------------------------------------------
sides <- c("Offense", "Defense", "Special teams")
c3 <- wide(d$side, sides); names(c3)[1] <- L[["side"]]
off <- unlist(c3[1, as.character(years)]); def <- unlist(c3[2, as.character(years)]); all <- unlist(c3[4, as.character(years)])
c3 <- rbind(c3,
  data.frame(x = "Offense share of the year (%)", t(round(100 * off / all, 1)), Total = round(100 * sum(off) / sum(all), 1), check.names = FALSE, row.names = NULL) |> setNames(names(c3)),
  data.frame(x = "Defense share of the year (%)", t(round(100 * def / all, 1)), Total = round(100 * sum(def) / sum(all), 1), check.names = FALSE, row.names = NULL) |> setNames(names(c3)),
  data.frame(x = "Defense minus offense (n)", t(def - off), Total = sum(def) - sum(off), check.names = FALSE, row.names = NULL) |> setNames(names(c3)))
save(c3, "q02_check3_side_by_year.csv")
grp <- c("QB", "RB", "WR", "TE", "OL", "DL", "LB", "DB", "Special teams")
c3b <- wide(d$position_group, grp); names(c3b)[1] <- L[["position_group"]]
c3b$`Years under 30 players (of 11)` <- c(rowSums(as.matrix(c3b[1:9, as.character(years)]) < 30), NA)
save(c3b, "q02_check3_group_by_year.csv")

# ---- Totals must match the sub-question 2 table ----------------------------------------------------
q2 <- read.csv(file.path(out, "q02_players_by_round_group_side.csv"), check.names = FALSE)
stopifnot(all(c1$Total[1:7] == q2[q2$Variable == L[["round"]], "Players (n)"]),
          all(c3$Total[1:3] == q2[q2$Variable == L[["side"]], "Players (n)"][match(sides, q2$Value[q2$Variable == L[["side"]]])]),
          all(c3b$Total[1:9] == q2[q2$Variable == L[["position_group"]], "Players (n)"][match(grp, q2$Value[q2$Variable == L[["position_group"]]])]),
          sum(c2[["Players (n)"]]) == nrow(d))
cat("\nAll totals match the sub-question 2 table.\n")
