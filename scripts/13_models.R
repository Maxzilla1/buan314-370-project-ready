# 13_models.R
# Part 8: the two linear regressions of the predictive problem statement.
#   Regression problem (Prompt 8.2): wav (Weighted career Approximate Value, AV points) on the
#   predictors the student chose on 2026-12-20: position group, draft round and age.
#
# Ordinary linear regression (lm) only, fitted on all rows of the processed data and judged on
# those same rows. No split, no transformation, no predictor added or dropped. Variables enter
# as stored: round and age as numbers, position_group as a category. R leaves out any row with
# a missing value in the target or a predictor; the script counts those rows and names the cause.
# Changes no data.
#
# Reads:  data/processed/draft_clean.csv, documentation/codebook.md (labels and units)
# Writes: output/tables/model_wav_estimates.csv, model_wav_fit.csv, model_wav_equation.txt,
#         model_wav_rows_left_out.csv, model_wav_worked_rows.csv
#         output/figures/model_wav_predicted_vs_actual.png/.pdf, model_wav_errors_vs_predicted.png/.pdf
# Run from the project folder:  Rscript scripts/13_models.R

if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")
source("scripts/00_figure_style.R")
set.seed(370)                                   # used only to pick the three rows worked by hand

d <- read.csv("data/processed/draft_clean.csv", check.names = FALSE, na.strings = "")
out_t <- "output/tables"

cb <- strsplit(grep("^\\| `", readLines("documentation/codebook.md", encoding = "UTF-8"), value = TRUE), " \\| ")
cb_field <- function(k) setNames(vapply(cb, function(p) trimws(p[k]), ""), vapply(cb, function(p) gsub("[`| ]", "", p[1]), ""))
LABEL <- cb_field(2); UNITS <- cb_field(5)
wrap <- function(x, width) paste(strwrap(x, width), collapse = "\n")
save_table <- function(df, name) {
  write.csv(df, file.path(out_t, name), row.names = FALSE, fileEncoding = "UTF-8")
  cat(sprintf("\n=== %s/%s\n", out_t, name)); print(df, row.names = FALSE, right = TRUE)
}

# ==== Regression problem: wav on position_group, round, age ===========================================
target <- "wav"; predictors <- c("position_group", "round", "age")
d$position_group <- factor(d$position_group)            # levels in alphabetical order (R's default)
ref_group <- levels(d$position_group)[1]                 # the category the others are compared with

# Rows left out for missing values, and which variable caused it.
miss_t <- is.na(d$wav); miss_age <- is.na(d$age)
left_out <- data.frame(
  reason = c("wav missing, age present", "wav missing and age missing", "age missing, wav present",
             "Total left out", "Rows used"),
  rows = c(sum(miss_t & !miss_age), sum(miss_t & miss_age), sum(!miss_t & miss_age),
           sum(miss_t | miss_age), sum(!miss_t & !miss_age)))
stopifnot(!anyNA(d$position_group), !anyNA(d$round))
save_table(left_out, "model_wav_rows_left_out.csv")

m_wav <- lm(wav ~ position_group + round + age, data = d)
used <- d[as.integer(rownames(model.frame(m_wav))), ]
stopifnot(nrow(used) == left_out$rows[left_out$reason == "Rows used"])

# Table of estimates.
co <- summary(m_wav)$coefficients
term_label <- function(t) {
  if (t == "(Intercept)") return(sprintf("Intercept (%s, round 0, age 0)", ref_group))
  if (startsWith(t, "position_group")) return(sprintf("%s: %s compared with %s", LABEL[["position_group"]], sub("position_group", "", t), ref_group))
  sprintf("%s (per 1 %s)", LABEL[[t]], sub("s$", "", tolower(UNITS[[t]])))
}
est <- data.frame(term = rownames(co), label = vapply(rownames(co), term_label, ""),
                  estimate = round(co[, 1], 4), std_error = round(co[, 2], 4),
                  t_value = round(co[, 3], 3), p_value = signif(co[, 4], 3), row.names = NULL)
save_table(est, "model_wav_estimates.csv")

# Fit on the rows used.
pred <- fitted(m_wav); err <- residuals(m_wav)
fit <- data.frame(measure = c("R-squared", "Adjusted R-squared", "Root mean squared error (AV points)",
                              "Rows used", "Rows left out for missing values", "Category compared with (position group)"),
                  value = c(round(summary(m_wav)$r.squared, 4), round(summary(m_wav)$adj.r.squared, 4),
                            round(sqrt(mean(err^2)), 3), nrow(used), nrow(d) - nrow(used), ref_group))
save_table(fit, "model_wav_fit.csv")

# Fitted equation with the estimated numbers and codebook labels.
b <- coef(m_wav); f2 <- function(x) sprintf("%.2f", x)
grp_terms <- grep("^position_group", names(b), value = TRUE)
signed <- function(x) ifelse(x < 0, sprintf("- %s", f2(abs(x))), sprintf("+ %s", f2(x)))
eq_short <- sprintf("Predicted %s = %s %s × (%s) %s × (%s) %s",
                    LABEL[["wav"]], f2(b[["(Intercept)"]]),
                    signed(b[["round"]]), LABEL[["round"]], signed(b[["age"]]), LABEL[["age"]],
                    paste(sprintf("%s × (%s is %s)", signed(b[grp_terms]), LABEL[["position_group"]], sub("position_group", "", grp_terms)), collapse = " "))
eq_lines <- c(
  "Regression problem: fitted equation (ordinary linear regression, scripts/13_models.R)",
  "",
  eq_short,
  "",
  sprintf("Units: %s in %s; %s in rounds (1-7); %s in years.", LABEL[["wav"]], UNITS[["wav"]], LABEL[["round"]], LABEL[["age"]]),
  sprintf("Each position-group term is 1 when the player is in that group and 0 otherwise; %s is the group the others are compared with (all its terms are 0).", ref_group),
  sprintf("Estimates are rounded to 2 decimals here; the full values are in model_wav_estimates.csv. Rows used: %d of %d.", nrow(used), nrow(d)))
writeLines(eq_lines, file.path(out_t, "model_wav_equation.txt"), useBytes = TRUE)
cat("\n=== output/tables/model_wav_equation.txt\n"); cat(eq_lines, sep = "\n")

# ==== Three rows worked by hand from the equation ======================================================
pick3 <- sample(seq_len(nrow(used)), 3)
worked <- do.call(rbind, lapply(pick3, function(i) {
  r <- used[i, ]; g <- as.character(r$position_group)
  g_term <- if (g == ref_group) 0 else b[[paste0("position_group", g)]]
  parts <- c(b[["(Intercept)"]], b[["round"]] * r$round, b[["age"]] * r$age, g_term)
  data.frame(player_id = r$player_id, position_group = g, round = r$round, age = r$age,
             intercept = round(parts[1], 4),
             round_part = sprintf("%.4f × %d = %.4f", b[["round"]], r$round, parts[2]),
             age_part = sprintf("%.4f × %d = %.4f", b[["age"]], r$age, parts[3]),
             group_part = if (g == ref_group) sprintf("0 (%s is the comparison group)", g) else sprintf("%.4f", g_term),
             prediction_by_hand = round(sum(parts), 4), prediction_from_model = round(unname(pred[i]), 4),
             actual_wav = r$wav, error = round(r$wav - sum(parts), 4))
}))
stopifnot(all(abs(worked$prediction_by_hand - worked$prediction_from_model) < 1e-3))
save_table(worked, "model_wav_worked_rows.csv")

# ==== Figures ==========================================================================================
# PLACEHOLDER TITLES: they say what is plotted, not a finding. The finding sentence is the student's to write.
plot_df <- data.frame(predicted = pred, actual = used$wav, error = err)
cap <- wrap(sprintf(paste("Ordinary linear regression of %s on position group (compared with %s), draft round and age,",
                          "fitted on and judged on the same %s players (all drafted players with a wAV and an age; %d left out",
                          "for missing values). R-squared %.3f; root mean squared error %.2f AV points.",
                          "Source: Pro Football Reference NFL draft tables 2009–2019, data/processed/draft_clean.csv. Made by scripts/13_models.R."),
                    LABEL[["wav"]], ref_group, format(nrow(used), big.mark = ","), nrow(d) - nrow(used),
                    summary(m_wav)$r.squared, sqrt(mean(err^2))), 125)
lim <- range(c(plot_df$predicted, plot_df$actual))
base <- theme_project(base_size = 12)

p1 <- ggplot(plot_df, aes(predicted, actual)) +
  geom_point(colour = style_neutral[["text"]], alpha = 0.25, size = 1.4, stroke = 0) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", linewidth = 0.7, colour = style_neutral[["subtle_text"]]) +
  annotate("text", x = lim[2] * 0.97, y = lim[2] * 0.97, label = "predicted = actual", hjust = 1, vjust = -0.6,
           size = 3.4, colour = style_neutral[["subtle_text"]], angle = 0) +
  coord_equal(xlim = lim, ylim = lim) +
  labs(title = "Regression for wAV: predicted against actual",
       subtitle = wrap("Each point is one drafted player. Points on the dashed line were predicted exactly.", 80),
       x = sprintf("Predicted %s (%s)", LABEL[["wav"]], UNITS[["wav"]]),
       y = sprintf("Actual %s (%s)", LABEL[["wav"]], UNITS[["wav"]]), caption = cap) + base
save_figure(p1, "model_wav_predicted_vs_actual", width = 6.5, height = 7)

p2 <- ggplot(plot_df, aes(predicted, error)) +
  geom_hline(yintercept = 0, linetype = "dashed", linewidth = 0.7, colour = style_neutral[["subtle_text"]]) +
  geom_point(colour = style_neutral[["text"]], alpha = 0.25, size = 1.4, stroke = 0) +
  labs(title = "Regression for wAV: prediction errors against predicted values",
       subtitle = wrap("Each point is one drafted player. Error = actual minus predicted; above 0 = the model predicted too low.", 80),
       x = sprintf("Predicted %s (%s)", LABEL[["wav"]], UNITS[["wav"]]),
       y = sprintf("Prediction error: actual minus predicted (%s)", UNITS[["wav"]]), caption = cap) + base
save_figure(p2, "model_wav_errors_vs_predicted", width = 6.5, height = 5.5)
