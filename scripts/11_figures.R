# 11_figures.R
# The finished figures for the reports and slides, one section per sub-question in
# documentation/eda_plan.md. Each figure is drawn from the processed data only, uses the
# project style (scripts/00_figure_style.R), and is saved as PNG and PDF in output/figures
# under a name that starts with the sub-question number (fig02_..., fig03_...).
# Each section also prints and saves the summary table behind its figure, so the picture
# can be checked against the numbers. Changes no data.
#
# Reads:  data/processed/draft_clean.csv, documentation/codebook.md (labels and units)
# Writes: output/figures/figNN_*.png and .pdf, output/tables/figNN_*.csv
# Run from the project folder:  Rscript scripts/11_figures.R

if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")
source("scripts/00_figure_style.R")
suppressPackageStartupMessages(library(patchwork))

d <- read.csv("data/processed/draft_clean.csv", check.names = FALSE, na.strings = "")

# Labels and units from the codebook.
cb <- strsplit(grep("^\\| `", readLines("documentation/codebook.md", encoding = "UTF-8"), value = TRUE), " \\| ")
cb_field <- function(k) setNames(vapply(cb, function(p) trimws(p[k]), ""), vapply(cb, function(p) gsub("[`| ]", "", p[1]), ""))
LABEL <- cb_field(2); UNITS <- cb_field(5)
# Units are added in brackets unless they are already in the label (e.g. "Draft round", units "Round").
axis_title <- function(v) if (UNITS[[v]] %in% c("—", "") || grepl(tolower(UNITS[[v]]), tolower(LABEL[[v]]), fixed = TRUE))
  LABEL[[v]] else sprintf("%s (%s)", LABEL[[v]], UNITS[[v]])
wrap <- function(x, width) paste(strwrap(x, width), collapse = "\n")

source_line <- sprintf("Source: Pro Football Reference NFL draft tables 2009–2019, data/processed/draft_clean.csv. Rows: %s drafted players.",
                       format(nrow(d), big.mark = ","))
save_table <- function(df, name) {
  write.csv(df, file.path("output/tables", name), row.names = FALSE, fileEncoding = "UTF-8")
  cat(sprintf("\n=== output/tables/%s\n", name)); print(df, row.names = FALSE, right = TRUE)
}

# ==== Figure 2: players by draft round and position group =============================================
# Sub-question 2. Top: all players in each round. Below: the players in each position group in each
# round, on one shared scale, in the order of the student's finding (largest group first).
grp_order <- names(sort(table(d$position_group), decreasing = TRUE))
tab2 <- as.data.frame.matrix(table(factor(d$position_group, grp_order), factor(d$round, 1:7)))
fig02_table <- data.frame(`Position group` = c(grp_order, "All position groups"),
                          rbind(as.matrix(tab2), colSums(tab2)), check.names = FALSE)
names(fig02_table)[2:8] <- paste("Round", 1:7)
fig02_table$`All rounds` <- rowSums(fig02_table[, 2:8])
stopifnot(sum(tab2) == nrow(d), fig02_table$`All rounds`[fig02_table$`Position group` == "All position groups"] == nrow(d))
save_table(fig02_table, "fig02_players_by_round_and_group.csv")

title02 <- paste("There are 351 players in the first round, 349 in the second, 393 in the third, 407 in the fourth,",
                 "403 in the fifth, 432 in the sixth, and 465 in the seventh. There are 567 DBs, 486 defensive linemen,",
                 "447 offensive linemen, 358 LBs, 348 WRs, 256 RBs, 164 TEs, 128 QBs, and 46 special teams players.")
base11 <- theme_project(base_size = 11)

all_rounds <- data.frame(round = factor(1:7), n = as.integer(colSums(tab2)))
p_top <- ggplot(all_rounds, aes(round, n, fill = round)) +
  geom_col(width = 0.7) +
  geom_text(aes(label = n), vjust = -0.4, size = 3.4, colour = style_neutral[["text"]]) +
  scale_fill_round() + guides(fill = "none") +
  scale_y_continuous(limits = c(0, 520), breaks = seq(0, 500, 100), expand = expansion(mult = c(0, 0))) +
  labs(subtitle = "All position groups: players in each round", x = axis_title("round"), y = "Players (n)") +
  base11 + theme(panel.grid.major.x = element_blank())

by_group <- data.frame(group = factor(rep(grp_order, 7), grp_order), round = factor(rep(1:7, each = length(grp_order))),
                       n = as.vector(as.matrix(tab2)))
strip_lab <- setNames(sprintf("%s (%d)", grp_order, as.integer(rowSums(tab2))), grp_order)
p_groups <- ggplot(by_group, aes(round, n, fill = round)) +
  geom_col(width = 0.7) +
  scale_fill_round() + guides(fill = "none") +
  facet_wrap(~ group, ncol = 3, labeller = as_labeller(strip_lab)) +
  scale_y_continuous(limits = c(0, 100), breaks = seq(0, 100, 50), expand = expansion(mult = c(0, 0.02))) +
  labs(subtitle = wrap(sprintf("Each %s: players in each round (group total in brackets). Same scale in every panel.", tolower(LABEL[["position_group"]])), 75),
       x = axis_title("round"), y = "Players (n)") +
  base11 + theme(panel.grid.major.x = element_blank(), panel.spacing = unit(10, "pt"),
                 strip.text = element_text(size = rel(0.9)))

fig02 <- (p_top / p_groups) + plot_layout(heights = c(1, 2.2)) +
  plot_annotation(title = wrap(title02, 78),
                  caption = wrap(paste(source_line, "Made by scripts/11_figures.R."), 120),
                  theme = base11 + theme(plot.title = element_text(size = rel(0.95), lineheight = 1.1)))
save_figure(fig02, "fig02_players_by_round_and_group", width = 6.5, height = 8.5)

# ==== Figure 3: wAV by draft round ===================================================================
# Sub-question 3. One box per round (all drafts 2009-2019, players with a wAV). Box = 25th to 75th
# percentile, line = median, whiskers = furthest values within 1.5 × the box height, dots beyond = single
# players. The diamond and its label = the round mean, the numbers in the student's finding; the labels
# between rounds = how much lower each round's mean is than the round before.
w3 <- d[!is.na(d$wav), ]
stats3 <- do.call(rbind, lapply(1:7, function(r) {
  x <- w3$wav[w3$round == r]; q <- quantile(x, c(.25, .5, .75), names = FALSE, type = 7); iqr <- q[3] - q[1]
  data.frame(round = r, players = sum(d$round == r), n = length(x), missing = sum(d$round == r & is.na(d$wav)),
             mean = mean(x), q1 = q[1], median = q[2], q3 = q[3],
             whisker_low = min(x[x >= q[1] - 1.5 * iqr]), whisker_high = max(x[x <= q[3] + 1.5 * iqr]),
             beyond = sum(x < q[1] - 1.5 * iqr | x > q[3] + 1.5 * iqr), min = min(x), max = max(x))
}))
stats3$drop_from_previous <- c(NA, -diff(stats3$mean))
stats3$drop_from_round1 <- stats3$mean[1] - stats3$mean
fig03_table <- data.frame(`Draft round` = stats3$round, `Players (n)` = stats3$players,
  `wAV: players with a value (n)` = stats3$n, `wAV: players missing (n)` = stats3$missing,
  `wAV: mean` = round(stats3$mean, 2), `Mean: lower than the round before by` = round(stats3$drop_from_previous, 2),
  `Mean: lower than round 1 by` = round(stats3$drop_from_round1, 2),
  `25th percentile (box bottom)` = stats3$q1, `Median (box line)` = stats3$median, `75th percentile (box top)` = stats3$q3,
  `Lower whisker end` = stats3$whisker_low, `Upper whisker end` = stats3$whisker_high,
  `Players beyond the whiskers (n)` = stats3$beyond, Minimum = stats3$min, Maximum = stats3$max, check.names = FALSE)
q3_saved <- read.csv("output/tables/q03_wav_by_round.csv", check.names = FALSE)
q3_saved <- q3_saved[q3_saved[[1]] == "All drafts 2009–2019", ]
stopifnot(all(abs(fig03_table[["wAV: mean"]] - q3_saved[[6]]) < 1e-9), all(fig03_table[["Median (box line)"]] == q3_saved[[8]]),
          sum(stats3$n) == sum(!is.na(d$wav)))
save_table(fig03_table, "fig03_wav_by_round.csv")

title03 <- paste("The mean wAV for round 1 is 42.73, 27.52 for round 2, 21.26 for round 3, 14.39 for round 4, 12.27 for round 5,",
                 "8.51 for round 6, and 7.04 for round 7. The difference between the round 1 average wAV and the round 7",
                 "average wAV is 35.69 using all 2009-2019 drafts.")
w3$round_f <- factor(w3$round, 1:7)
stats3$round_f <- factor(stats3$round, 1:7)
stats3$median_ink <- ifelse(stats3$round <= 4, "white", style_neutral[["text"]])   # median line readable on dark and light boxes
drops <- data.frame(x = 1:6 + 0.5, y = 128, label = sprintf("–%.2f", stats3$drop_from_previous[-1]))  # en dash as minus (fits the PDF font)
fig03 <- ggplot(w3, aes(round_f, wav)) +
  geom_boxplot(aes(fill = round_f), width = 0.5, colour = style_neutral[["subtle_text"]], linewidth = 0.35,
               outlier.size = 0.7, outlier.alpha = 0.45, outlier.colour = style_neutral[["subtle_text"]], median.colour = NA) +
  geom_segment(data = stats3, aes(x = as.numeric(round_f) - 0.25, xend = as.numeric(round_f) + 0.25, y = median, yend = median),
               colour = stats3$median_ink, linewidth = 0.9, inherit.aes = FALSE) +
  geom_point(data = stats3, aes(round_f, mean), shape = 23, size = 2.6, fill = "white", colour = style_neutral[["text"]],
             stroke = 0.7, inherit.aes = FALSE) +
  geom_label(data = stats3, aes(round_f, mean, label = sprintf("%.2f", mean)), nudge_x = 0.29, hjust = 0, size = 2.9,
             linewidth = 0, label.padding = unit(1.2, "pt"), fill = "white", colour = style_neutral[["text"]], inherit.aes = FALSE) +
  geom_text(data = drops, aes(x, y, label = label), size = 2.9, colour = style_neutral[["subtle_text"]], inherit.aes = FALSE) +
  scale_fill_round() + guides(fill = "none") +
  scale_x_discrete(expand = expansion(add = c(0.45, 0.85))) +
  scale_y_continuous(limits = c(-5, 142), breaks = seq(0, 140, 20), expand = expansion(mult = c(0.01, 0.02))) +
  labs(title = wrap(title03, 78),
       subtitle = wrap(paste("Box = middle half of players (25th to 75th percentile); line = median; diamond and label = mean;",
                             "dots = single players beyond the whiskers. Numbers along the top = change in the mean from the round before."), 95),
       x = axis_title("round"), y = axis_title("wav"),
       caption = wrap(paste(source_line, sprintf("Shown: %s players with a wAV; %d with no games recorded have no wAV and are left out.",
                                                 format(nrow(w3), big.mark = ","), sum(is.na(d$wav))),
                            "Made by scripts/11_figures.R."), 120)) +
  theme_project(base_size = 11) +
  theme(panel.grid.major.x = element_blank(), plot.title = element_text(size = rel(0.95), lineheight = 1.1),
        plot.subtitle = element_text(size = rel(0.8)))
save_figure(fig03, "fig03_wav_by_round", width = 6.5, height = 6)

# ==== Figure 6: average wAV of similar players by position group and round (heat map) ================
# Sub-question 6. One tile per position group × round. Fill = the group average (group_avg_wav: mean wAV of
# players drafted 2009-2016 in that round and position group); the label gives the value and, below it, the
# number of players behind it (group_n). Averages from fewer than 30 players are marked with *. Groups are
# listed top to bottom in the order of the student's finding.
grp6 <- c("QB", "RB", "WR", "TE", "OL", "DL", "LB", "DB", "Special teams")
base6 <- d[d$comparison_period & !is.na(d$wav), ]
cells6 <- expand.grid(round = 1:7, group = grp6, stringsAsFactors = FALSE)
cells6$n <- mapply(function(r, g) sum(base6$round == r & base6$position_group == g), cells6$round, cells6$group)
cells6$mean <- mapply(function(r, g) { x <- base6$wav[base6$round == r & base6$position_group == g]
                                        if (length(x)) mean(x) else NA_real_ }, cells6$round, cells6$group)
# The value drawn must equal the group_avg_wav / group_n columns already in the processed data.
stored6 <- unique(d[!is.na(d$group_avg_wav), c("round", "position_group", "group_avg_wav", "group_n")])
chk6 <- merge(cells6, stored6, by.x = c("round", "group"), by.y = c("round", "position_group"), all.x = TRUE)
stopifnot(nrow(stored6) == sum(cells6$n > 0), all(abs(chk6$mean - chk6$group_avg_wav) < 1e-9, na.rm = TRUE),
          all(chk6$n[chk6$n > 0] == chk6$group_n[chk6$n > 0]), sum(cells6$n) == nrow(base6))

fig06_table <- do.call(rbind, lapply(grp6, function(g) { s <- cells6[cells6$group == g, ]
  data.frame(`Position group` = g, t(setNames(ifelse(s$n == 0, "no players", sprintf("%.2f (%d)%s", s$mean, s$n, ifelse(s$n < 30, " *", ""))),
                                          paste("Round", 1:7))), check.names = FALSE) }))
fig06_long <- data.frame(`Position group` = cells6$group, `Draft round` = cells6$round,
                         `Average wAV of similar players (AV points)` = round(cells6$mean, 2),
                         `Number of players behind the group average` = cells6$n,
                         `Flag (fewer than 30 players)` = ifelse(cells6$n == 0, "no players", ifelse(cells6$n < 30, "under 30", "")),
                         check.names = FALSE)
cat("\nFigure 6 cells: mean (players behind it), * = fewer than 30 players")
save_table(fig06_long, "fig06_group_avg_wav_heatmap.csv")
print(fig06_table, row.names = FALSE, right = FALSE)

title06 <- paste("The wAV drop per round does differ by position group. The average wAV for the QB group decreases from 47.27",
  "in round 1 to 19.92 in round 4, then to 3.4 in round 7. The average RB wAV in round 1 goes from 35.62, to 11.4 in round 4,",
  "then 3.38 in round 7. The average WR wAV in round 1 is 38.52, then decreases to 9.92 in round 4, then 4.7 in round 7.",
  "The average wAV for the TE group in round 1 is 24.5, then 9 in round 4, and 1.3 in round 7. The average wAV of the OL in",
  "round 1 is 48.67, then 18.73 in round 4, and 12.68 in round 7. The average wAV of the DL in round 1 is 46.4, then 21.07 in",
  "round 4, then 9.08 in round 7. The average wAV for LBs is 44.27 in round 1, 15.56 in round 4, and 6.47 in round 7. The",
  "average wAV for DBs in round 1 is 37.04, 10.5 in round 4, and 7.71 in round 7. The average wAV for Special Teams is blank",
  "in round 1, 8 in round 4, and 9.5 in round 7.")
cells6$group_f <- factor(cells6$group, rev(grp6))          # first group at the top
cells6$round_f <- factor(cells6$round, 1:7)
cells6$label <- ifelse(cells6$n == 0, "no\nplayers", sprintf("%.2f%s\n(%d)", cells6$mean, ifelse(cells6$n < 30, "*", ""), cells6$n))
cells6$ink <- ifelse(!is.na(cells6$mean) & cells6$mean >= 24, "white", style_neutral[["text"]])   # readable on dark tiles
fig06 <- ggplot(cells6, aes(round_f, group_f, fill = mean)) +
  geom_tile(colour = "white", linewidth = 1) +
  geom_text(aes(label = label), colour = cells6$ink, size = 2.75, lineheight = 0.9) +
  scale_fill_amount(name = sprintf("%s (%s)", "Average wAV of similar players", UNITS[["group_avg_wav"]]),
                    limits = c(0, 50), breaks = seq(0, 50, 10)) +
  scale_x_discrete(position = "top", expand = c(0, 0)) + scale_y_discrete(expand = c(0, 0)) +
  guides(fill = guide_colourbar(title.position = "top", barwidth = unit(2.6, "in"), barheight = unit(0.12, "in"))) +
  labs(title = wrap(title06, 108),
       subtitle = wrap(paste("Each tile: the average wAV of players drafted 2009–2016 in that round and position group, and in brackets",
                             "the number of players behind it. * = fewer than 30 players. Grey = no players."), 105),
       x = axis_title("round"), y = axis_title("position_group"),
       caption = wrap(paste(source_line, sprintf("Averages use the %s players drafted 2009–2016 with a wAV.", format(nrow(base6), big.mark = ",")),
                            "Made by scripts/11_figures.R."), 120)) +
  theme_project(base_size = 11) +
  theme(panel.grid = element_blank(), panel.grid.major = element_blank(), axis.ticks = element_blank(),
        legend.title = element_text(size = rel(0.8)), legend.text = element_text(size = rel(0.75)),
        plot.title = element_text(size = rel(0.72), lineheight = 1.1, face = "bold"),
        plot.subtitle = element_text(size = rel(0.75)), axis.text.y = element_text(colour = style_neutral[["text"]]))
save_figure(fig06, "fig06_group_avg_wav_heatmap", width = 6.5, height = 7.2)

# ==== Figure 9: spread around the similar-player average and coefficient of variation by round ========
# Sub-question 9 (all drafts 2009-2019, players with a wAV). Top: one box per round of wav_vs_group (each
# player's wAV minus the average of similar players); the spread of these boxes is the standard deviation
# used in the coefficient of variation. Bottom: the coefficient of variation per round = standard deviation
# of wav_vs_group ÷ mean wAV (the same calculation as scripts/10_check_q09.R, check 1). The mean wAV of each
# round is printed under the round number so it sits next to its coefficient.
w9 <- d[!is.na(d$wav_vs_group), ]
stats9 <- do.call(rbind, lapply(1:7, function(r) {
  x <- w9$wav_vs_group[w9$round == r]; q <- quantile(x, c(.25, .5, .75), names = FALSE); iqr <- q[3] - q[1]
  data.frame(round = r, n = length(x), mean_wav = mean(w9$wav[w9$round == r]), sd = sd(x), cv = sd(x) / mean(w9$wav[w9$round == r]),
             q1 = q[1], median = q[2], q3 = q[3], whisker_low = min(x[x >= q[1] - 1.5 * iqr]),
             whisker_high = max(x[x <= q[3] + 1.5 * iqr]), beyond = sum(x < q[1] - 1.5 * iqr | x > q[3] + 1.5 * iqr),
             min = min(x), max = max(x))
}))
stats9$cv_rank <- rank(-stats9$cv)
c1_saved <- read.csv("output/tables/q09_check1_relative_spread.csv", check.names = FALSE)
c1_saved <- c1_saved[c1_saved[[1]] == "All drafts 2009–2019", ]
stopifnot(all(round(stats9$cv, 2) == c1_saved[[6]]), all(round(stats9$sd, 2) == c1_saved[[4]]),
          all(stats9$n == c1_saved[[3]]), sum(stats9$n) == sum(!is.na(d$wav)))
fig09_table <- data.frame(`Draft round` = stats9$round, `Players with a value (n)` = stats9$n,
  `wAV: mean` = round(stats9$mean_wav, 2), `wAV minus the similar-player average: standard deviation` = round(stats9$sd, 2),
  `Coefficient of variation (standard deviation ÷ mean wAV)` = round(stats9$cv, 2),
  `Coefficient of variation, unrounded` = round(stats9$cv, 4), `Rank of coefficient (1 = largest)` = stats9$cv_rank,
  `25th percentile (box bottom)` = round(stats9$q1, 2), `Median (box line)` = round(stats9$median, 2),
  `75th percentile (box top)` = round(stats9$q3, 2), `Lower whisker end` = round(stats9$whisker_low, 2),
  `Upper whisker end` = round(stats9$whisker_high, 2), `Players beyond the whiskers (n)` = stats9$beyond,
  Minimum = round(stats9$min, 2), Maximum = round(stats9$max, 2), check.names = FALSE)
save_table(fig09_table, "fig09_spread_and_cv_by_round.csv")

# Student's finding sentence; on 2026-12-20 two round numbers were corrected to match the table
# ("round 5 with 0.97" -> round 3, "round 6 with 0.77" -> round 2); no other words changed.
title09 <- paste("Round 7 has the largest variation with a coefficient of 1.5, round 6 is second with a coefficient of 1.47,",
                 "round 5 with 1.25, round 4 with 1.09, round 3 with 0.97, round 2 with 0.77, and the most predictable round",
                 "is round 1 with a coefficient of 0.61.")
w9$round_f <- factor(w9$round, 1:7); stats9$round_f <- factor(stats9$round, 1:7)
stats9$median_ink <- ifelse(stats9$round <= 4, "white", style_neutral[["text"]])
round_axis9 <- setNames(sprintf("%d\nmean wAV\n%.2f", 1:7, stats9$mean_wav), 1:7)
p9_box <- ggplot(w9, aes(round_f, wav_vs_group)) +
  geom_hline(yintercept = 0, colour = style_neutral[["subtle_text"]], linewidth = 0.4, linetype = "dashed") +
  geom_boxplot(aes(fill = round_f), width = 0.55, colour = style_neutral[["subtle_text"]], linewidth = 0.35,
               outlier.size = 0.6, outlier.alpha = 0.45, outlier.colour = style_neutral[["subtle_text"]], median.colour = NA) +
  geom_segment(data = stats9, aes(x = as.numeric(round_f) - 0.275, xend = as.numeric(round_f) + 0.275, y = median, yend = median),
               colour = stats9$median_ink, linewidth = 0.8, inherit.aes = FALSE) +
  geom_text(data = stats9, aes(round_f, 122, label = sprintf("SD %.2f", sd)), size = 2.8,
            colour = style_neutral[["subtle_text"]], inherit.aes = FALSE) +
  scale_fill_round() + guides(fill = "none") +
  scale_x_discrete(labels = NULL) +
  scale_y_continuous(limits = c(-50, 127), breaks = seq(-40, 100, 20), expand = expansion(mult = c(0.01, 0.01))) +
  labs(subtitle = wrap(paste("Spread around the similar-player average: box = middle half of players, line = median, dots = single players",
                             "beyond the whiskers, dashed line = 0 (exactly the similar-player average). SD = standard deviation."), 100),
       x = NULL, y = wrap(axis_title("wav_vs_group"), 30)) +
  theme_project(base_size = 11) +
  theme(panel.grid.major.x = element_blank(), plot.subtitle = element_text(size = rel(0.78)))
p9_cv <- ggplot(stats9, aes(round_f, cv, fill = round_f)) +
  geom_col(width = 0.55) +
  geom_text(aes(label = sprintf("%.2f", cv)), vjust = -0.4, size = 3.1, colour = style_neutral[["text"]]) +
  scale_fill_round() + guides(fill = "none") +
  scale_x_discrete(labels = round_axis9) +
  scale_y_continuous(limits = c(0, 1.8), breaks = seq(0, 1.5, 0.5), expand = expansion(mult = c(0, 0))) +
  labs(subtitle = "Coefficient of variation = standard deviation above ÷ mean wAV of the round (shown under each round)",
       x = axis_title("round"), y = "Coefficient of\nvariation (ratio)") +
  theme_project(base_size = 11) +
  theme(panel.grid.major.x = element_blank(), plot.subtitle = element_text(size = rel(0.78)),
        axis.text.x = element_text(lineheight = 0.95))
fig09 <- (p9_box / p9_cv) + plot_layout(heights = c(2.3, 1)) +
  plot_annotation(title = wrap(title09, 82),
                  caption = wrap(paste(source_line, sprintf("Shown: %s players with a wAV, all drafts 2009–2019; %d with no wAV are left out.",
                                                            format(nrow(w9), big.mark = ","), sum(is.na(d$wav_vs_group))),
                                       "Made by scripts/11_figures.R."), 120),
                  theme = theme_project(base_size = 11) + theme(plot.title = element_text(size = rel(0.95), lineheight = 1.1)))
save_figure(fig09, "fig09_spread_and_cv_by_round", width = 6.5, height = 7.5)

# ==== Figure 10: change in the similar-player average from one round to the next, by position group ====
# Sub-question 10. One panel per position group (order of figure 6). x = the pair of rounds compared;
# y = the earlier round's group_avg_wav minus the later round's (AV points; above 0 = the later round's
# average is lower). Dot size = group_n of the smaller of the two averages; hollow dot = either average
# rests on fewer than 30 players. Dot color = the earlier round, in the round colors.
# PLACEHOLDER TITLE: the student gave no finding sentence for this figure; replace title10 when given.
cells10 <- unique(d[!is.na(d$group_avg_wav), c("position_group", "round", "group_avg_wav", "group_n")])
step10 <- do.call(rbind, lapply(grp6, function(g) do.call(rbind, lapply(1:6, function(r) {
  a <- cells10[cells10$position_group == g & cells10$round == r, ]; b <- cells10[cells10$position_group == g & cells10$round == r + 1, ]
  na_ <- if (nrow(a)) a$group_n else 0L; nb <- if (nrow(b)) b$group_n else 0L
  ma <- if (nrow(a)) a$group_avg_wav else NA_real_; mb <- if (nrow(b)) b$group_avg_wav else NA_real_
  data.frame(group = g, earlier = r, step = sprintf("%d to %d", r, r + 1), avg_earlier = ma, n_earlier = na_,
             avg_later = mb, n_later = nb, diff = ma - mb, n_small = min(na_, nb))
}))))
step10$under30 <- step10$n_small < 30
q10_saved <- read.csv("output/tables/q10_round_to_round_change_by_group.csv", check.names = FALSE, na.strings = "")
k10 <- match(paste(step10$group, step10$step), paste(q10_saved[[1]], q10_saved[[2]]))
stopifnot(!anyNA(k10), all(abs(round(step10$diff, 2) - q10_saved[[7]][k10]) < 1e-9 | (is.na(step10$diff) & is.na(q10_saved[[7]][k10]))),
          all(step10$n_earlier == q10_saved[[4]][k10] | is.na(step10$avg_earlier)))
fig10_table <- data.frame(`Position group` = step10$group, `Rounds compared` = step10$step,
  `Average wAV of similar players: earlier round (AV points)` = round(step10$avg_earlier, 2), `Players behind it, earlier round (n)` = step10$n_earlier,
  `Average wAV of similar players: later round (AV points)` = round(step10$avg_later, 2), `Players behind it, later round (n)` = step10$n_later,
  `Earlier round minus later round (AV points)` = round(step10$diff, 2), `Dot size: smaller of the two (n)` = step10$n_small,
  `Hollow dot (either side has fewer than 30 players)` = ifelse(is.na(step10$diff), "no dot (no players in round 1)", ifelse(step10$under30, "yes", "")),
  check.names = FALSE)
save_table(fig10_table, "fig10_round_to_round_change_by_group.csv")

title10 <- "Sub-question 10: What does moving up or down one round change in expected wAV, for each position group?"
step10$group_f <- factor(step10$group, grp6); step10$round_f <- factor(step10$earlier, 1:7)
step10$step_f <- factor(step10$step, sprintf("%d to %d", 1:6, 2:7))
step10$lab <- ifelse(is.na(step10$diff), "", sprintf("%.1f", step10$diff))
fig10 <- ggplot(step10[!is.na(step10$diff), ], aes(step_f, diff)) +
  geom_hline(yintercept = 0, colour = style_neutral[["subtle_text"]], linewidth = 0.4, linetype = "dashed") +
  geom_segment(aes(xend = step_f, y = 0, yend = diff), colour = style_neutral[["axis"]], linewidth = 0.4) +
  geom_point(data = function(x) x[!x$under30, ], aes(size = n_small, fill = round_f), shape = 21,
             colour = style_neutral[["text"]], stroke = 0.35) +
  geom_point(data = function(x) x[x$under30, ], aes(size = n_small, colour = round_f), shape = 21,
             fill = "white", stroke = 1) +
  geom_text(aes(label = lab, vjust = ifelse(diff >= 0, -1.25, 2.1)), size = 2.25, colour = style_neutral[["text"]]) +
  geom_text(data = data.frame(group_f = factor("Special teams", grp6), step_f = factor("1 to 2", levels(step10$step_f)), y = -12),
            aes(step_f, y, label = "no\nround 1\nplayers"), size = 2.1, lineheight = 0.85, colour = style_neutral[["subtle_text"]],
            inherit.aes = FALSE) +
  facet_wrap(~ group_f, ncol = 3) +
  scale_fill_round(name = "Earlier round") + scale_colour_round(name = "Earlier round") +
  scale_size_area(name = "Players behind the smaller average (n)", max_size = 4.2, breaks = c(1, 10, 30, 50), limits = c(0, 60)) +
  guides(fill = "none", colour = "none", size = guide_legend(override.aes = list(fill = style_neutral[["subtle_text"]], shape = 21))) +
  scale_x_discrete(labels = function(x) sub(" to ", "–", x)) +   # en dash: the PDF font has no arrow
  scale_y_continuous(limits = c(-31, 25), breaks = seq(-30, 20, 10)) +
  labs(title = wrap(title10, 80),
       subtitle = wrap(paste("Each dot: the average wAV of similar players (drafted 2009–2016) in the earlier round minus the later round,",
                             "with the value printed. Above 0 = the later round's average is lower. Dot size = players behind the smaller",
                             "of the two averages; hollow dot = fewer than 30 players on either side. Dot color = the earlier round."), 100),
       x = "Rounds compared (earlier round–later round)",
       y = wrap(sprintf("%s: earlier round minus later round (%s)", "Average wAV of similar players", UNITS[["group_avg_wav"]]), 45),
       caption = wrap(paste(source_line, sprintf("Averages use the %s players drafted 2009–2016 with a wAV.", format(nrow(base6), big.mark = ",")),
                            "Made by scripts/11_figures.R."), 120)) +
  theme_project(base_size = 11) +
  theme(panel.grid.major.x = element_blank(), panel.spacing = unit(9, "pt"), strip.text = element_text(face = "bold"),
        axis.text.x = element_text(size = rel(0.72)), legend.title = element_text(size = rel(0.8)),
        legend.text = element_text(size = rel(0.8)), plot.title = element_text(size = rel(0.95), lineheight = 1.1),
        plot.subtitle = element_text(size = rel(0.75)))
save_figure(fig10, "fig10_round_to_round_change_by_group", width = 6.5, height = 7.6)
