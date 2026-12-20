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
  LABEL[[v]] else sprintf("%s (%s)", LABEL[[v]], tolower(UNITS[[v]]))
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
