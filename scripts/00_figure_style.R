# 00_figure_style.R
# The figure style for the whole project: one theme, one set of fixed colors, one way to save.
#
# Every figure script loads it first:
#     source("scripts/00_figure_style.R")
# then uses theme_project(), the scale_*_round / side / period functions, scale_fill_amount() and save_figure().
#
# Run on its own (Rscript scripts/00_figure_style.R) it also writes:
#   output/figure_colors.css                    the same colors for the HTML report (CSS custom properties)
#   output/figures/style_sample.png / .pdf      every category in its color, in the project theme
#   output/figures/style_palette_cvd_check.png  the palettes as seen under simulated color-vision deficiency
#   output/tables/style_palette_cvd_check.csv   the smallest color difference within each palette, per vision type
# Reads data/processed/draft_clean.csv only for the counts in the sample figure. Changes no data.

suppressPackageStartupMessages(library(ggplot2))
if (!interactive() && dev.cur() == 1) pdf(NULL)   # keeps Rscript from writing a stray Rplots.pdf

# ---- Fixed colors -----------------------------------------------------------------------------------
# Names are the values as stored in data/processed/draft_clean.csv, so a category gets the same color
# in every figure even when some categories are absent from it.
#
# Draft round (ordered): 7 steps of the "mako" palette (viridisLite, range 0-0.85), dark = round 1.
# Lightness falls steadily with the round, so the order survives every form of color-vision deficiency
# and greyscale printing.
round_colors <- c(`1` = "#0B0405", `2` = "#2E1E3B", `3` = "#403C79", `4` = "#37649E",
                  `5` = "#348EA7", `6` = "#3FB6AD", `7` = "#84D9B1")
round_labels <- setNames(paste("Round", 1:7), names(round_colors))

# Side of the ball and comparison period: Okabe-Ito colors, chosen to stay distinct under
# color-vision deficiency (Okabe and Ito 2008, "Color Universal Design").
side_colors <- c(Offense = "#0072B2", Defense = "#D55E00", `Special teams` = "#009E73")
side_labels <- setNames(names(side_colors), names(side_colors))

period_colors <- c(`TRUE` = "#4D4D4D", `FALSE` = "#E69F00")   # comparison_period is TRUE/FALSE
period_labels <- c(`TRUE` = "Drafted 2009–2016", `FALSE` = "Drafted 2017–2019")

# Neutral colors and the diverging scale for correlations (blue negative, red positive, centered on 0).
style_neutral <- c(text = "#222222", subtle_text = "#555555", grid = "#E5E5E5", axis = "#BBBBBB",
                   background = "#FFFFFF", missing = "#CCCCCC")
diverging_colors <- c(low = "#2166AC", mid = "#F7F7F7", high = "#B2182B")
# Sequential scale for amounts of wAV in heat maps: 7 steps of the "rocket" palette (viridisLite, range
# 0.15-0.97), light = low, dark = high. Lightness carries the order, so it survives color-vision deficiency;
# its red-purple hue keeps it apart from the blue-green round colors.
sequential_colors <- c("#F9DFCC", "#F6AA82", "#F26E4C", "#DE2E44", "#AB185A", "#701F57", "#381A40")
font_family <- "sans"    # Helvetica on macOS, Arial on Windows; the HTML report uses the same stack.

# ---- Theme --------------------------------------------------------------------------------------------
# White background, light gridlines, text sized for a 16:9 slide (base 16 pt at 10 × 5.625 inches).
theme_project <- function(base_size = 16) {
  theme_minimal(base_size = base_size, base_family = font_family) +
    theme(plot.background  = element_rect(fill = style_neutral[["background"]], colour = NA),
          panel.background = element_rect(fill = style_neutral[["background"]], colour = NA),
          panel.grid.major = element_line(colour = style_neutral[["grid"]], linewidth = 0.4),
          panel.grid.minor = element_blank(),
          axis.line        = element_blank(),
          axis.ticks       = element_blank(),
          text             = element_text(colour = style_neutral[["text"]]),
          axis.text        = element_text(colour = style_neutral[["subtle_text"]]),
          plot.title       = element_text(face = "bold", size = rel(1.15)),
          plot.subtitle    = element_text(colour = style_neutral[["subtle_text"]]),
          plot.caption     = element_text(colour = style_neutral[["subtle_text"]], size = rel(0.65), hjust = 0),
          plot.title.position = "plot", plot.caption.position = "plot",
          strip.text       = element_text(face = "bold", hjust = 0),
          legend.position  = "top", legend.justification = "left",
          legend.title     = element_text(size = rel(0.85)),
          plot.margin      = margin(12, 16, 12, 12))
}

# ---- Scales: every category keeps its color, even if absent from a figure ------------------------------
fixed_scale <- function(aesthetic, colors, labels, name)
  scale_discrete_manual(aesthetics = aesthetic, values = colors, labels = labels[names(colors)],
                        breaks = names(colors), limits = names(colors), drop = FALSE, name = name)
scale_fill_round    <- function(name = "Draft round") fixed_scale("fill", round_colors, round_labels, name)
scale_colour_round  <- function(name = "Draft round") fixed_scale("colour", round_colors, round_labels, name)
scale_fill_side     <- function(name = "Side of the ball") fixed_scale("fill", side_colors, side_labels, name)
scale_colour_side   <- function(name = "Side of the ball") fixed_scale("colour", side_colors, side_labels, name)
scale_fill_period   <- function(name = NULL) fixed_scale("fill", period_colors, period_labels, name)
scale_colour_period <- function(name = NULL) fixed_scale("colour", period_colors, period_labels, name)
scale_fill_correlation <- function(name = "Correlation")
  scale_fill_gradient2(low = diverging_colors[["low"]], mid = diverging_colors[["mid"]], high = diverging_colors[["high"]],
                       midpoint = 0, limits = c(-1, 1), breaks = seq(-1, 1, 0.5), na.value = style_neutral[["missing"]], name = name)

# ---- Saving: PNG for slides and HTML previews, PDF (vector) for the LaTeX report -----------------------
scale_fill_amount <- function(name, limits = NULL, breaks = waiver())
  scale_fill_gradientn(colours = sequential_colors, limits = limits, breaks = breaks,
                       na.value = style_neutral[["missing"]], name = name)

save_figure <- function(plot, name, width = 10, height = 5.625, dir = "output/figures") {
  dir.create(dir, showWarnings = FALSE, recursive = TRUE)
  png_path <- file.path(dir, paste0(name, ".png")); pdf_path <- file.path(dir, paste0(name, ".pdf"))
  ggsave(png_path, plot, width = width, height = height, dpi = 300, bg = style_neutral[["background"]])
  # R's built-in PDF device (cairo_pdf needs XQuartz, which is not installed); the WinAnsi encoding
  # keeps characters such as the en dash in "2009–2016".
  ggsave(pdf_path, plot, width = width, height = height, device = grDevices::pdf, encoding = "WinAnsi",
         bg = style_neutral[["background"]])
  cat("Saved", png_path, "and", pdf_path, "\n")
  invisible(c(png_path, pdf_path))
}

# ---- Color-vision deficiency check ------------------------------------------------------------------------
# Simulation matrices of Machado, Oliveira and Fernandes (2009), severity 1.0 (complete loss of one cone type),
# applied in linear RGB. Color difference is CIEDE2000 (farver::compare_colour).
cvd_matrices <- list(
  Protanopia   = matrix(c(0.152286, 1.052583, -0.204868, 0.114503, 0.786281, 0.099216, -0.003882, -0.048116, 1.051998), 3, byrow = TRUE),
  Deuteranopia = matrix(c(0.367322, 0.860646, -0.227968, 0.280085, 0.672501, 0.047413, -0.011820, 0.042940, 0.968881), 3, byrow = TRUE),
  Tritanopia   = matrix(c(1.255528, -0.076749, -0.178779, -0.078411, 0.930809, 0.147602, 0.004733, 0.691367, 0.303900), 3, byrow = TRUE))
to_linear <- function(v) ifelse(v <= 0.04045, v / 12.92, ((v + 0.055) / 1.055)^2.4)
to_srgb   <- function(v) { v <- pmin(pmax(v, 0), 1); ifelse(v <= 0.0031308, 12.92 * v, 1.055 * v^(1 / 2.4) - 0.055) }
simulate_cvd <- function(hex, type) {
  if (type == "Normal vision") return(unname(hex))
  lin <- to_linear(t(col2rgb(hex)) / 255)
  out <- to_srgb(t(cvd_matrices[[type]] %*% t(lin)))
  rgb(out[, 1], out[, 2], out[, 3])
}
min_difference <- function(hex) { m <- t(col2rgb(hex))
  d <- farver::compare_colour(m, m, from_space = "rgb", method = "cie2000"); min(d[upper.tri(d)]) }

# ---- Run on its own: write the CSS file, the sample figure and the check ---------------------------------
if (sys.nframe() == 0L) {
  if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")
  palettes <- list(`Draft round` = setNames(round_colors, round_labels),
                   `Side of the ball` = side_colors,
                   `Comparison period` = setNames(period_colors, period_labels[names(period_colors)]))

  # CSS custom properties for the HTML report. Paste this block into the report's <style>;
  # JavaScript can read a value with getComputedStyle(document.documentElement).getPropertyValue("--round-1").
  slug <- function(x) gsub("[^a-z0-9]+", "-", tolower(x))
  css <- c("/* Figure colors for the HTML report. Written by scripts/00_figure_style.R; do not edit by hand. */",
           "/* Paste into the <style> block of docs/index.html so both reports use the same colors. */", ":root {",
           sprintf("  --round-%s: %s;  /* %s */", names(round_colors), round_colors, round_labels),
           sprintf("  --side-%s: %s;  /* %s */", slug(names(side_colors)), side_colors, names(side_colors)),
           sprintf("  --period-2009-2016: %s;  /* %s */", period_colors[["TRUE"]], period_labels[["TRUE"]]),
           sprintf("  --period-2017-2019: %s;  /* %s */", period_colors[["FALSE"]], period_labels[["FALSE"]]),
           sprintf("  --correlation-%s: %s;", names(diverging_colors), diverging_colors),
           sprintf("  --amount-%d: %s;  /* sequential scale, step %d of 7 (low to high) */", 1:7, sequential_colors, 1:7),
           sprintf("  --%s: %s;", gsub("_", "-", names(style_neutral)), style_neutral),
           "  --font-family: \"Helvetica Neue\", Helvetica, Arial, sans-serif;", "}")
  writeLines(css, "output/figure_colors.css"); cat("Saved output/figure_colors.css\n")

  # Sample figure: every category in its color, with the number of players in it.
  d <- read.csv("data/processed/draft_clean.csv", check.names = FALSE, na.strings = "")
  count <- function(x, levels) as.integer(table(factor(x, levels = levels)))
  s <- rbind(
    data.frame(group = "Draft round", category = round_labels, n = count(d$round, names(round_colors)), fill = round_colors),
    data.frame(group = "Side of the ball", category = names(side_colors), n = count(d$side, names(side_colors)), fill = side_colors),
    data.frame(group = "Comparison period", category = period_labels[names(period_colors)],
               n = count(as.character(d$comparison_period), names(period_colors)), fill = period_colors))
  s$group <- factor(s$group, unique(s$group)); s$key <- factor(paste(s$group, s$category), rev(paste(s$group, s$category)))
  p <- ggplot(s, aes(n, key, fill = fill)) +
    geom_col(width = 0.75) +
    geom_text(aes(label = format(n, big.mark = ",")), hjust = -0.15, size = 4.6, colour = style_neutral[["text"]]) +
    scale_fill_identity() +
    scale_y_discrete(labels = setNames(s$category, s$key)) +
    scale_x_continuous(expand = expansion(mult = c(0, 0.12)), labels = scales::label_comma()) +
    facet_grid(group ~ ., scales = "free_y", space = "free_y") +
    labs(title = "Project colors: every category in its fixed color",
         subtitle = "Bar length = number of drafted players in the category (2,800 players, 2009–2019)",
         x = "Players (n)", y = NULL,
         caption = "Source: data/processed/draft_clean.csv. Made by scripts/00_figure_style.R.") +
    theme_project() + theme(panel.grid.major.y = element_blank(), strip.text.y = element_text(angle = 0))
  save_figure(p, "style_sample", width = 10, height = 7.5)

  # Check under simulated color-vision deficiency.
  visions <- c("Normal vision", names(cvd_matrices))
  chk <- do.call(rbind, lapply(names(palettes), function(g) data.frame(Palette = g,
    t(vapply(visions, function(v) round(min_difference(simulate_cvd(palettes[[g]], v)), 1), numeric(1))), check.names = FALSE)))
  names(chk)[-1] <- paste0(visions, ": smallest CIEDE2000 difference")
  write.csv(chk, "output/tables/style_palette_cvd_check.csv", row.names = FALSE, fileEncoding = "UTF-8")
  cat("\nSmallest color difference (CIEDE2000) between any two colors of a palette:\n"); print(chk, row.names = FALSE)

  sw <- do.call(rbind, lapply(names(palettes), function(g) do.call(rbind, lapply(visions, function(v)
    data.frame(group = g, category = names(palettes[[g]]), vision = v, fill = simulate_cvd(palettes[[g]], v))))))
  sw$group <- factor(sw$group, names(palettes)); sw$vision <- factor(sw$vision, visions)
  sw$category <- factor(sw$category, rev(unlist(lapply(palettes, names), use.names = FALSE)))
  q <- ggplot(sw, aes(vision, category, fill = fill)) +
    geom_tile(colour = "white", linewidth = 1.2) + scale_fill_identity() +
    facet_grid(group ~ ., scales = "free_y", space = "free_y") +
    labs(title = "Project colors under simulated color-vision deficiency",
         subtitle = "Machado et al. (2009) simulation of complete deficiency.\nEach column shows the same colors as seen with that type of vision.",
         x = NULL, y = NULL, caption = "Made by scripts/00_figure_style.R.") +
    theme_project(base_size = 14) + theme(panel.grid.major = element_blank(), strip.text.y = element_text(angle = 0))
  ggsave("output/figures/style_palette_cvd_check.png", q, width = 10, height = 7.5, dpi = 300, bg = "white")
  cat("Saved output/figures/style_palette_cvd_check.png\n")
}
