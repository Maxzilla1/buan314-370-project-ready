# 13_models.R
# Part 8: the two linear regressions of the predictive problem statement.
#   Regression problem (Prompt 8.2): wav (Weighted career Approximate Value, AV points) on the
#   predictors the student chose on 2026-12-20: position group and age. (A first version with
#   position group, draft round and age was deleted at the student's request the same day; side
#   was considered and left out because every position group lies on one side, so its terms
#   cannot be estimated next to position group.)
#   Classification problem (Prompt 8.3): starter_3plus (1 = primary starter in 3 or more seasons,
#   0 = otherwise) on position group and age, the student's choice of 2026-12-20: a linear
#   probability model. The 0/1 target was created by scripts/04_clean_draft_data.R (step 19) and
#   its coding is in the codebook; this script rebuilds it from starter_years and stops if the two
#   differ. Predicted probabilities are used as fitted: not trimmed, rounded or capped. Cutoff 0.5.
#
# Ordinary linear regression (lm) only, fitted on all rows of the processed data and judged on
# those same rows. No split, no transformation, no predictor added or dropped. Variables enter
# as stored: age as a number, position_group as a category. R leaves out any row with
# a missing value in the target or a predictor; the script counts those rows and names the cause.
# Changes no data.
#
# Reads:  data/processed/draft_clean.csv, documentation/codebook.md (labels and units)
# Writes: output/tables/model_wav_estimates.csv, model_wav_fit.csv, model_wav_equation.txt,
#         model_wav_rows_left_out.csv, model_wav_worked_rows.csv
#         output/figures/model_wav_predicted_vs_actual.png/.pdf, model_wav_errors_vs_predicted.png/.pdf
#         output/tables/model_starter_estimates.csv, model_starter_fit.csv, model_starter_equation.txt,
#         model_starter_rows_left_out.csv, model_starter_classification.csv
#         output/figures/model_starter_predicted_probability.png/.pdf
#         output/tables/model_scenario_predictions.csv (Prompt 8.4)
#         output/tables/model_scenario_worked.csv (each case worked from both fitted equations)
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

# ==== Regression problem: wav on position_group, age ==================================================
target <- "wav"; predictors <- c("position_group", "age")
d$position_group <- factor(d$position_group)            # levels in alphabetical order (R's default)
ref_group <- levels(d$position_group)[1]                 # the category the others are compared with

# Rows left out for missing values, and which variable caused it.
miss_t <- is.na(d$wav); miss_age <- is.na(d$age)
left_out <- data.frame(
  reason = c("wav missing, age present", "wav missing and age missing", "age missing, wav present",
             "Total left out", "Rows used"),
  rows = c(sum(miss_t & !miss_age), sum(miss_t & miss_age), sum(!miss_t & miss_age),
           sum(miss_t | miss_age), sum(!miss_t & !miss_age)))
stopifnot(!anyNA(d$position_group))
save_table(left_out, "model_wav_rows_left_out.csv")

m_wav <- lm(wav ~ position_group + age, data = d)
used <- d[as.integer(rownames(model.frame(m_wav))), ]
stopifnot(nrow(used) == left_out$rows[left_out$reason == "Rows used"])

# Table of estimates.
co <- summary(m_wav)$coefficients
term_label <- function(t) {
  if (t == "(Intercept)") return(sprintf("Intercept (%s, age 0)", ref_group))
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
eq_short <- sprintf("Predicted %s = %s %s × (%s) %s",
                    LABEL[["wav"]], f2(b[["(Intercept)"]]),
                    signed(b[["age"]]), LABEL[["age"]],
                    paste(sprintf("%s × (%s is %s)", signed(b[grp_terms]), LABEL[["position_group"]], sub("position_group", "", grp_terms)), collapse = " "))
eq_lines <- c(
  "Regression problem: fitted equation (ordinary linear regression, scripts/13_models.R)",
  "",
  eq_short,
  "",
  sprintf("Units: %s in %s; %s in years.", LABEL[["wav"]], UNITS[["wav"]], LABEL[["age"]]),
  sprintf("Each position-group term is 1 when the player is in that group and 0 otherwise; %s is the group the others are compared with (all its terms are 0).", ref_group),
  sprintf("Estimates are rounded to 2 decimals here; the full values are in model_wav_estimates.csv. Rows used: %d of %d.", nrow(used), nrow(d)))
writeLines(eq_lines, file.path(out_t, "model_wav_equation.txt"), useBytes = TRUE)
cat("\n=== output/tables/model_wav_equation.txt\n"); cat(eq_lines, sep = "\n")

# ==== Three rows worked by hand from the equation ======================================================
pick3 <- sample(seq_len(nrow(used)), 3)
worked <- do.call(rbind, lapply(pick3, function(i) {
  r <- used[i, ]; g <- as.character(r$position_group)
  g_term <- if (g == ref_group) 0 else b[[paste0("position_group", g)]]
  parts <- c(b[["(Intercept)"]], b[["age"]] * r$age, g_term)
  data.frame(player_id = r$player_id, position_group = g, age = r$age,
             intercept = round(parts[1], 4),
             age_part = sprintf("%.4f × %d = %.4f", b[["age"]], r$age, parts[2]),
             group_part = if (g == ref_group) sprintf("0 (%s is the comparison group)", g) else sprintf("%.4f", g_term),
             prediction_by_hand = round(sum(parts), 4), prediction_from_model = round(unname(pred[i]), 4),
             actual_wav = r$wav, error = round(r$wav - sum(parts), 4))
}))
stopifnot(all(abs(worked$prediction_by_hand - worked$prediction_from_model) < 1e-3))
save_table(worked, "model_wav_worked_rows.csv")

# ==== Figures ==========================================================================================
# PLACEHOLDER TITLES: they say what is plotted, not a finding. The finding sentence is the student's to write.
plot_df <- data.frame(predicted = pred, actual = used$wav, error = err)
cap <- wrap(sprintf(paste("Ordinary linear regression of %s on position group (compared with %s) and age,",
                          "fitted on and judged on the same %s players (all drafted players with a wAV and an age; %d left out",
                          "for missing values). R-squared %.3f; root mean squared error %.2f AV points.",
                          "Source: Pro Football Reference NFL draft tables 2009–2019, data/processed/draft_clean.csv. Made by scripts/13_models.R."),
                    LABEL[["wav"]], ref_group, format(nrow(used), big.mark = ","), nrow(d) - nrow(used),
                    summary(m_wav)$r.squared, sqrt(mean(err^2))), 112)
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

# ==== Classification problem: starter_3plus on position_group, age (linear probability model) ==========
stopifnot(!anyNA(d$starter_years),
          identical(as.integer(d$starter_years >= 3), as.integer(d$starter_3plus)))   # target matches its coding

miss_age <- is.na(d$age); miss_s <- is.na(d$starter_3plus)
left_s <- data.frame(reason = c("starter_3plus missing", "age missing", "Total left out", "Rows used"),
                     rows = c(sum(miss_s), sum(miss_age & !miss_s), sum(miss_s | miss_age), sum(!miss_s & !miss_age)))
save_table(left_s, "model_starter_rows_left_out.csv")

m_st <- lm(starter_3plus ~ position_group + age, data = d)
used_s <- d[as.integer(rownames(model.frame(m_st))), ]
stopifnot(nrow(used_s) == left_s$rows[left_s$reason == "Rows used"])
p_st <- unname(fitted(m_st))                                  # predicted probabilities, as fitted

co_s <- summary(m_st)$coefficients
est_s <- data.frame(term = rownames(co_s), label = vapply(rownames(co_s), term_label, ""),
                    estimate = round(co_s[, 1], 5), percentage_points = round(100 * co_s[, 1], 2),
                    std_error = round(co_s[, 2], 5), t_value = round(co_s[, 3], 3), p_value = signif(co_s[, 4], 3),
                    row.names = NULL)
est_s$percentage_points[est_s$term == "(Intercept)"] <- NA     # the intercept is a probability, not a change
save_table(est_s, "model_starter_estimates.csv")

# Classification at the 0.5 cutoff.
pred_yes <- as.integer(p_st >= 0.5); act <- used_s$starter_3plus
ct <- table(Predicted = factor(pred_yes, 0:1, c("No (below 0.5)", "Yes (0.5 or more)")),
            Actual = factor(act, 0:1, c("No (0)", "Yes (1)")))
class_tab <- data.frame(Predicted = rownames(ct), `Actual no (0)` = as.integer(ct[, 1]), `Actual yes (1)` = as.integer(ct[, 2]),
                        Total = as.integer(rowSums(ct)), check.names = FALSE)
class_tab <- rbind(class_tab, data.frame(Predicted = "Total", `Actual no (0)` = sum(act == 0), `Actual yes (1)` = sum(act == 1),
                                         Total = length(act), check.names = FALSE))
save_table(class_tab, "model_starter_classification.csv")

correct <- sum(pred_yes == act); majority <- if (mean(act) >= 0.5) 1 else 0
fit_s <- data.frame(measure = c("R-squared", "Adjusted R-squared", "Rows used", "Rows left out for missing values",
                                "Category compared with (position group)",
                                "Smallest predicted probability", "Largest predicted probability",
                                "Predictions below 0 (n)", "Predictions above 1 (n)", "Predictions outside 0-1 (share of rows used)",
                                "Classified correctly at cutoff 0.5 (n)", "Classified correctly (share)",
                                "More common category", "Correct by always guessing it (n)", "Correct by always guessing it (share)",
                                "Share of yes rows (rows used)", "Average predicted probability (rows used)"),
                    value = c(round(summary(m_st)$r.squared, 4), round(summary(m_st)$adj.r.squared, 4), nrow(used_s),
                              nrow(d) - nrow(used_s), ref_group,
                              round(min(p_st), 4), round(max(p_st), 4), sum(p_st < 0), sum(p_st > 1),
                              round(mean(p_st < 0 | p_st > 1), 4),
                              correct, round(correct / length(act), 4),
                              if (majority == 1) "Yes (1)" else "No (0)", sum(act == majority), round(mean(act == majority), 4),
                              round(mean(act), 6), round(mean(p_st), 6)))
save_table(fit_s, "model_starter_fit.csv")
stopifnot(abs(mean(act) - mean(p_st)) < 1e-10)                  # equal in a linear regression with an intercept

b_s <- coef(m_st); f4 <- function(x) sprintf("%.4f", x)
signed4 <- function(x) ifelse(x < 0, sprintf("- %s", f4(abs(x))), sprintf("+ %s", f4(x)))
grp_s <- grep("^position_group", names(b_s), value = TRUE)
eq_s <- sprintf("Predicted probability of %s = %s %s × (%s) %s",
                sub(" \\(1 = yes, 0 = no\\)", "", LABEL[["starter_3plus"]]), f4(b_s[["(Intercept)"]]),
                signed4(b_s[["age"]]), LABEL[["age"]],
                paste(sprintf("%s × (%s is %s)", signed4(b_s[grp_s]), LABEL[["position_group"]], sub("position_group", "", grp_s)), collapse = " "))
eq_s_lines <- c(
  "Classification problem: fitted equation (linear probability model: ordinary linear regression of a 0/1 target, scripts/13_models.R)",
  "", eq_s, "",
  "The target is 1 for a primary starter in 3 or more seasons and 0 otherwise; the prediction is read as a probability (0.01 = 1 percentage point).",
  sprintf("Each position-group term is 1 when the player is in that group and 0 otherwise; %s is the group the others are compared with.", ref_group),
  sprintf("Age in years. Estimates rounded to 4 decimals here; full values in model_starter_estimates.csv. Rows used: %d of %d.", nrow(used_s), nrow(d)))
writeLines(eq_s_lines, file.path(out_t, "model_starter_equation.txt"), useBytes = TRUE)
cat("\n=== output/tables/model_starter_equation.txt\n"); cat(eq_s_lines, sep = "\n")

# Figure: predicted probability for the actual yes rows and the actual no rows.
# PLACEHOLDER TITLE: it says what is plotted, not a finding. The finding sentence is the student's to write.
lab_no  <- sprintf("Actual no: 0-2 seasons as primary starter (n = %s)", format(sum(act == 0), big.mark = ","))
lab_yes <- sprintf("Actual yes: 3 or more seasons as primary starter (n = %s)", format(sum(act == 1), big.mark = ","))
fig_s <- data.frame(p = p_st, actual = factor(ifelse(act == 1, lab_yes, lab_no), c(lab_no, lab_yes)))
cap_s <- wrap(sprintf(paste("Linear probability model (ordinary linear regression of a 0/1 target) of %s on position group",
                            "(compared with %s) and age, fitted on and judged on the same %s players (%d left out for a missing age).",
                            "R-squared %.3f. Predicted probabilities shown as fitted, not capped: %d below 0, %d above 1.",
                            "Bars are 0.02 wide. Source: Pro Football Reference NFL draft tables 2009–2019, data/processed/draft_clean.csv.",
                            "Made by scripts/13_models.R."),
                      tolower(sub(" \\(1 = yes, 0 = no\\)", "", LABEL[["starter_3plus"]])), ref_group,
                      format(nrow(used_s), big.mark = ","), nrow(d) - nrow(used_s), summary(m_st)$r.squared,
                      sum(p_st < 0), sum(p_st > 1)), 112)
p3 <- ggplot(fig_s, aes(p)) +
  geom_histogram(binwidth = 0.02, boundary = 0, fill = style_neutral[["subtle_text"]], colour = style_neutral[["background"]], linewidth = 0.2) +
  geom_vline(xintercept = 0.5, linetype = "dashed", linewidth = 0.7, colour = style_neutral[["text"]]) +
  annotate("text", x = 0.5, y = Inf, label = "cutoff 0.5", hjust = -0.08, vjust = 1.4, size = 3.4, colour = style_neutral[["text"]]) +
  facet_wrap(~ actual, ncol = 1) +
  scale_x_continuous(breaks = round(seq(-0.4, 1, 0.2), 1), labels = function(x) sprintf("%.1f", x)) +
  coord_cartesian(xlim = c(min(0, min(p_st)) - 0.02, max(1, max(p_st)) + 0.02)) +   # zoom only; no bar is dropped
  labs(title = "Linear probability model: predicted probability by actual outcome",
       subtitle = wrap("Each bar counts players whose predicted probability of 3 or more seasons as primary starter falls in that range; at 0.5 or more the model says yes.", 80),
       x = "Predicted probability of 3 or more seasons as primary starter", y = "Players (n)", caption = cap_s) +
  base + theme(strip.text = element_text(face = "bold", hjust = 0))
save_figure(p3, "model_starter_predicted_probability", width = 6.5, height = 6.5)

# ==== Scenario predictions (Prompt 8.4) ===============================================================
# Three cases chosen by the student on 2026-12-20. Predictions are used as computed: not adjusted.
cases <- data.frame(case = c("Case 1", "Case 2", "Case 3"),
                    description = c("28-year-old QB", "21-year-old Special teams player", "25-year-old DB"),
                    position_group = factor(c("QB", "Special teams", "DB"), levels = levels(d$position_group)),
                    age = c(28, 21, 25))
stopifnot(!anyNA(cases$position_group))
range_note <- function(dat, i) {                 # is each predictor value inside the range the model saw?
  rng <- range(dat$age); g_in <- as.character(cases$position_group[i]) %in% as.character(dat$position_group)
  a_in <- cases$age[i] >= rng[1] && cases$age[i] <= rng[2]
  if (g_in && a_in) sprintf("inside (age %d-%d seen)", rng[1], rng[2])
  else paste("OUTSIDE THE DATA:", paste(c(if (!a_in) sprintf("age outside %d-%d", rng[1], rng[2]), if (!g_in) "position group not seen"), collapse = "; "))
}
scen <- data.frame(
  case = cases$case, description = cases$description,
  position_group = as.character(cases$position_group), age = cases$age,
  predicted_wav_av_points = round(unname(predict(m_wav, newdata = cases)), 2),
  predicted_probability_starter_3plus = round(unname(predict(m_st, newdata = cases)), 4),
  range_check_wav_model = vapply(1:3, function(i) range_note(used, i), ""),
  range_check_starter_model = vapply(1:3, function(i) range_note(used_s, i), ""),
  players_in_data_with_this_group_and_age = vapply(1:3, function(i)
    sum(used_s$position_group == cases$position_group[i] & used_s$age == cases$age[i]), integer(1)))
save_table(scen, "model_scenario_predictions.csv")

# Each case worked from both fitted equations (full-precision estimates, shown to 4 decimals).
work_one <- function(b, i, model, unit) {
  g <- as.character(cases$position_group[i])
  gt <- if (g == ref_group) 0 else b[[paste0("position_group", g)]]
  gtxt <- if (g == ref_group) sprintf("0 (%s is the comparison group)", g) else sprintf("%.4f (%s term)", gt, g)
  total <- b[["(Intercept)"]] + b[["age"]] * cases$age[i] + gt
  data.frame(case = cases$case[i], description = cases$description[i], model = model,
             equation_filled_in = sprintf("%.4f + (%.4f × %d) + %s", b[["(Intercept)"]], b[["age"]], cases$age[i], gtxt),
             step = sprintf("%.4f + (%.4f) + %.4f", b[["(Intercept)"]], b[["age"]] * cases$age[i], gt),
             prediction = round(total, 4), units = unit)
}
scen_work <- do.call(rbind, lapply(1:3, function(i) rbind(
  work_one(coef(m_wav), i, "wAV (regression)", "AV points"),
  work_one(coef(m_st), i, "starter_3plus (linear probability model)", "probability"))))
stopifnot(all(abs(scen_work$prediction[scen_work$units == "AV points"] - predict(m_wav, newdata = cases)) < 1e-3),
          all(abs(scen_work$prediction[scen_work$units == "probability"] - predict(m_st, newdata = cases)) < 1e-3))
save_table(scen_work, "model_scenario_worked.csv")

