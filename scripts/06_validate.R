# 06_validate.R
# Checks the processed data against the codebook and the wrangling log. Changes nothing.
#
# Reads: data/processed/draft_clean.csv, data/processed/draft_2009_2019.csv,
#        documentation/codebook.md, documentation/wrangling_log.md,
#        data/raw/<year> NFL Draft.xls (only to count rows)
# Writes: nothing.
#
# Tests
#   1. The identifier (player_id) is unique and never missing.
#   2. The processed file has 2,800 rows.
#   3. Every numeric variable lies inside the rule in the codebook's "Allowed" column.
#   4. Every categorical variable (text and TRUE/FALSE) takes only the codebook's values.
#   5. The row accounting in the wrangling log adds up, from the raw files to the processed file.
# The rules for tests 3 and 4 are read from the codebook itself. A rule the script cannot
# understand counts as a failure, so no variable is skipped silently.
# All tests run, the results are printed, and the script stops with an error if any failed.
# Run from the project folder:  Rscript scripts/06_validate.R

suppressPackageStartupMessages(library(rvest))
if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")

clean_path <- "data/processed/draft_clean.csv"
stack_path <- "data/processed/draft_2009_2019.csv"
d <- read.csv(clean_path, check.names = FALSE, na.strings = "")

results <- data.frame(test = character(0), result = character(0), detail = character(0))
record <- function(test, ok, detail) results[nrow(results) + 1, ] <<- list(test, if (ok) "PASS" else "FAIL", detail)
num <- function(s) as.numeric(gsub(",", "", s))

# ---- Read the codebook table ---------------------------------------------------------------
cb_lines <- grep("^\\| `", readLines("documentation/codebook.md", encoding = "UTF-8"), value = TRUE)
cb <- do.call(rbind, lapply(strsplit(cb_lines, " \\| "), function(p) {
  p <- trimws(sub("^\\| ", "", sub(" \\|$", "", p)))
  data.frame(var = gsub("`", "", p[1]), type = p[4], allowed = p[6], observed = p[7], stringsAsFactors = FALSE)
}))
rule_of <- setNames(cb$allowed, cb$var)

# ---- Test 1: identifier unique ---------------------------------------------------------------
id <- d$player_id
n_dup <- sum(duplicated(id)); n_na <- sum(is.na(id))
record("1. Identifier (player_id) is unique and never missing", n_dup == 0 && n_na == 0,
       sprintf("%d values, %d duplicated, %d missing", length(id), n_dup, n_na))

# ---- Test 2: row count ---------------------------------------------------------------------------
record("2. Row count equals 2,800", nrow(d) == 2800, sprintf("%d rows", nrow(d)))

# ---- Shared values used by the rules -------------------------------------------------------------
seasons <- d$last_year - d$draft_year + 1
picks_in_year <- ave(d$pick, d$draft_year, FUN = length)
whole <- function(x) abs(x - round(x)) < 1e-9

# Every column must have a codebook row, or it cannot be tested.
not_in_cb <- setdiff(names(d), cb$var); not_in_file <- setdiff(cb$var, names(d))

# ---- Test 3: numeric variables inside their codebook range ---------------------------------------
num_vars <- names(d)[vapply(d, is.numeric, logical(1))]
t3 <- character(0)
for (v in num_vars) {
  rule <- rule_of[v]; x <- d[[v]]
  if (is.na(rule)) { t3 <- c(t3, sprintf("%s: no codebook row", v)); next }
  clauses <- trimws(strsplit(gsub("\\([^)]*\\)", "", rule), ";")[[1]])
  ok <- rep(TRUE, length(x)); understood <- TRUE
  for (cl in clauses) {
    hit <- FALSE
    if (grepl("^must equal the count of 2009–2016 players with a `wav` in the same round and position group$", cl)) {
      ok <- ok & x == ave(as.numeric(d$draft_year <= 2016 & !is.na(d$wav)), d$round, d$position_group, FUN = sum); hit <- TRUE
    } else if (grepl("^must equal the average `wav` of the players counted in `group_n`$", cl)) {
      ok <- ok & abs(x - ave(ifelse(d$draft_year <= 2016, d$wav, NA), d$round, d$position_group,
                             FUN = function(z) mean(z, na.rm = TRUE))) < 1e-9; hit <- TRUE
    } else if (grepl("^must equal `wav` − `group_avg_wav`$", cl)) {
      ok <- ok & abs(x - (d$wav - d$group_avg_wav)) < 1e-9; hit <- TRUE
    } else if (grepl("^1 when `starter_years` ≥ 3, otherwise 0$", cl)) {
      ok <- ok & x == as.integer(d$starter_years >= 3); hit <- TRUE
    } else if (grepl("^unique within a year$", cl)) {
      ok <- ok & !duplicated(paste(d$draft_year, x)); hit <- TRUE
    } else {
      if (grepl("^Whole number", cl)) { ok <- ok & whole(x); hit <- TRUE }
      if (grepl("^Number", cl)) hit <- TRUE
      m <- regmatches(cl, regexec("(-?[0-9]+)–(-?[0-9]+)", cl))[[1]]
      if (length(m)) { ok <- ok & x >= num(m[2]) & x <= num(m[3]); hit <- TRUE }
      if (grepl("≥ 0", cl)) { ok <- ok & x >= 0; hit <- TRUE }
      if (grepl("from 0 to the seasons since the draft", cl)) { ok <- ok & x >= 0 & (is.na(seasons) | x <= seasons); hit <- TRUE }
      if (grepl("from 1 to the number of picks in that draft year", cl)) { ok <- ok & x >= 1 & x <= picks_in_year; hit <- TRUE }
      if (grepl("from the draft year to 2026", cl)) { ok <- ok & x >= d$draft_year & x <= 2026; hit <- TRUE }
      m <- regmatches(cl, regexec("from 0 to `([a-z_]+)`", cl))[[1]]
      if (length(m)) { y <- d[[m[2]]]; ok <- ok & x >= 0 & (is.na(y) | x <= y); hit <- TRUE }
      if (grepl("in steps of 0\\.5", cl)) { ok <- ok & whole(2 * x); hit <- TRUE }
    }
    if (!hit) { understood <- FALSE; t3 <- c(t3, sprintf("%s: rule not understood: \"%s\"", v, cl)) }
  }
  bad <- which(!is.na(x) & !(ok %in% TRUE))
  if (understood && length(bad))
    t3 <- c(t3, sprintf("%s: %d value(s) outside \"%s\", e.g. %s", v, length(bad), rule,
                        paste(sprintf("%s = %s", d$player_id[head(bad, 3)], x[head(bad, 3)]), collapse = ", ")))
}
record(sprintf("3. Every numeric variable (%d) lies inside its codebook range", length(num_vars)), length(t3) == 0,
       if (length(t3)) paste(t3, collapse = " | ") else sprintf("all %d variables, %s non-missing values checked",
         length(num_vars), format(sum(!is.na(d[num_vars])), big.mark = ",")))

# ---- Test 4: categorical variables take only their codebook values ------------------------------
cat_vars <- setdiff(names(d)[!vapply(d, is.numeric, logical(1))], "player_id")   # the identifier is test 1
t4 <- character(0)
for (v in cat_vars) {
  rule <- rule_of[v]; x <- d[[v]]
  if (is.na(rule)) { t4 <- c(t4, sprintf("%s: no codebook row", v)); next }
  first <- trimws(strsplit(rule, ";")[[1]][1])
  if (is.logical(x)) {
    m <- regmatches(first, regexec("^TRUE when `([a-z_]+)` (≤|=|>) ([0-9]+), otherwise FALSE$", first))[[1]]
    if (!length(m)) { t4 <- c(t4, sprintf("%s: rule not understood: \"%s\"", v, first)); next }
    y <- d[[m[2]]]; k <- num(m[4])
    expect <- switch(m[3], "≤" = !is.na(y) & y <= k, "=" = !is.na(y) & y == k, ">" = !is.na(y) & y > k)
    bad <- which(is.na(x) | x != expect)
    allowed_txt <- "TRUE/FALSE by its rule"
  } else {
    if (grepl("^Three capital letters", first)) { bad <- which(!is.na(x) & !grepl("^[A-Z]{3}$", x)); allowed_txt <- "three capital letters" }
    else if (grepl("listed in Observed$", first)) {
      obs <- cb$observed[cb$var == v]
      vals <- sub(" [0-9,]+$", "", trimws(strsplit(obs, ";")[[1]]))
      bad <- which(!is.na(x) & !x %in% vals); allowed_txt <- sprintf("%d listed labels", length(vals))
    } else if (grepl("^Text \\(", first)) { bad <- which(!is.na(x) & !nzchar(x)); allowed_txt <- "any non-empty text" }
    else if (grepl(", ", first)) {
      vals <- trimws(strsplit(first, ",")[[1]])
      bad <- which(!is.na(x) & !x %in% vals); allowed_txt <- paste(vals, collapse = "/")
    } else { t4 <- c(t4, sprintf("%s: rule not understood: \"%s\"", v, first)); next }
  }
  if (length(bad)) t4 <- c(t4, sprintf("%s: %d value(s) not allowed (%s), e.g. %s", v, length(bad), allowed_txt,
                                       paste(sprintf("%s = %s", d$player_id[head(bad, 3)], x[head(bad, 3)]), collapse = ", ")))
}
if (length(not_in_cb))   t4 <- c(t4, sprintf("columns with no codebook row: %s", paste(not_in_cb, collapse = ", ")))
if (length(not_in_file)) t4 <- c(t4, sprintf("codebook rows with no column: %s", paste(not_in_file, collapse = ", ")))
record(sprintf("4. Every categorical variable (%d) takes only its codebook values", length(cat_vars)), length(t4) == 0,
       if (length(t4)) paste(t4, collapse = " | ") else sprintf("%s (also: all %d columns have a codebook row)",
         paste(cat_vars, collapse = ", "), ncol(d)))

# ---- Test 5: row accounting in the wrangling log ---------------------------------------------------
wl <- grep("^\\| [0-9]+ \\|", readLines("documentation/wrangling_log.md", encoding = "UTF-8"), value = TRUE)
wl <- do.call(rbind, lapply(strsplit(wl, " \\| "), function(p) {
  p <- trimws(sub("^\\| ", "", p))
  data.frame(step = as.integer(p[1]), script = p[3], before_txt = p[6], before = num(sub(" .*", "", p[6])),
             after = num(sub(" .*", "", p[7])), stringsAsFactors = FALSE)
}))
raw_by_year <- vapply(2009:2019, function(y) {
  tab <- html_table(html_element(read_html(sprintf("data/raw/%d NFL Draft.xls", y)), "table"), header = FALSE, convert = FALSE)
  sum(grepl("^[0-9]+$", tab[[2]]))
}, integer(1))
logged_years <- num(strsplit(sub(".*tables: ([0-9, ]+)\\).*", "\\1", wl$before_txt[1]), ",")[[1]])
t5 <- character(0)
if (!identical(wl$step, seq_len(nrow(wl)))) t5 <- c(t5, "steps are not numbered 1, 2, 3, ... without gaps")
if (wl$before[1] != sum(raw_by_year)) t5 <- c(t5, sprintf("step 1 rows before (%d) differ from rows in the raw files (%d)", wl$before[1], sum(raw_by_year)))
if (!identical(as.numeric(logged_years), as.numeric(raw_by_year))) t5 <- c(t5, "step 1's per-year counts differ from the raw files")
chain <- which(wl$after[-nrow(wl)] != wl$before[-1])
if (length(chain)) t5 <- c(t5, sprintf("rows after step %s do not equal rows before the next step", paste(wl$step[chain], collapse = ", ")))
last02 <- max(wl$step[wl$script == "scripts/02_combine_draft_years.R"])
n_stack <- nrow(read.csv(stack_path, check.names = FALSE))
if (wl$after[last02] != n_stack) t5 <- c(t5, sprintf("rows after step %d (%d) differ from %s (%d)", last02, wl$after[last02], stack_path, n_stack))
removed <- wl$before - wl$after
if (sum(raw_by_year) - sum(removed) != nrow(d)) t5 <- c(t5, sprintf("raw %d - removed %d = %d, but %s has %d rows",
  sum(raw_by_year), sum(removed), sum(raw_by_year) - sum(removed), clean_path, nrow(d)))
record(sprintf("5. Row accounting in the wrangling log adds up (%d steps)", nrow(wl)), length(t5) == 0,
       if (length(t5)) paste(t5, collapse = " | ") else sprintf("raw files %d - removed %d = %d = rows in %s",
         sum(raw_by_year), sum(removed), sum(raw_by_year) - sum(removed), clean_path))

# ---- Report -------------------------------------------------------------------------------------------
cat("\nValidation of", clean_path, "\n\n")
for (i in seq_len(nrow(results))) cat(sprintf("  [%s]  %s\n          %s\n", results$result[i], results$test[i], results$detail[i]))
cat("\nAccounting from the wrangling log:\n")
cat(sprintf("  Rows in the raw files              %d\n", sum(raw_by_year)))
cat(sprintf("  - rows removed in steps 1-%d        %d  (per step: %s)\n", nrow(wl), sum(removed), paste(removed, collapse = " ")))
cat(sprintf("  = rows in the processed file       %d\n\n", nrow(d)))
failed <- results$test[results$result == "FAIL"]
if (length(failed)) stop(sprintf("%d of %d tests failed:\n  %s", length(failed), nrow(results), paste(failed, collapse = "\n  ")), call. = FALSE)
cat(sprintf("All %d tests passed.\n", nrow(results)))
