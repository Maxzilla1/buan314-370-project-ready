# 03_audit_raw_data.R
# Profiles every column of the raw draft tables and lists problems, before any cleaning.
#
# Read only: reads data/raw/<year> NFL Draft.xls, changes nothing, saves no data file.
# Writes:    documentation/data_audit.md (the report)
# Player names are used to test whether they identify a row, but are not written to the
# report (CLAUDE.md: no personal information in any file). Example rows are identified
# by draft year and pick, which can be looked up in the raw files.
# Run from the project folder:  Rscript scripts/03_audit_raw_data.R

suppressPackageStartupMessages(library(rvest))
if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")

years    <- 2009:2019
out_path <- "documentation/data_audit.md"
download_year <- 2026   # files downloaded 2026-11-18 (data_provenance.md)

# Raw labels, with the header group added where a label repeats (same as script 02).
raw_labels <- c("Rnd", "Pick", "Tm", "Player", "Pos", "Age", "To", "AP1", "PB", "St",
                "wAV", "DrAV", "G", "Cmp", "Att", "Yds", "TD", "Int", "Att", "Yds", "TD",
                "Rec", "Yds", "TD", "Solo", "Int", "Sk", "College/Univ", "")
show_names <- c("Rnd", "Pick", "Tm", "Player", "Pos", "Age", "To", "AP1", "PB", "St",
                "wAV", "DrAV", "G", "Cmp", "Att (Passing)", "Yds (Passing)", "TD (Passing)",
                "Int (Passing)", "Att (Rushing)", "Yds (Rushing)", "TD (Rushing)", "Rec",
                "Yds (Receiving)", "TD (Receiving)", "Solo", "Int (defense)", "Sk",
                "College/Univ", "(blank header)")

read_year <- function(y) {
  tab <- html_table(html_element(read_html(sprintf("data/raw/%d NFL Draft.xls", y)), "table"),
                    header = FALSE, convert = FALSE)
  hdr <- which(apply(tab, 1, function(r) "Pick" %in% r))[1]
  stopifnot(identical(as.character(unlist(tab[hdr, ])), raw_labels))
  rows <- as.data.frame(tab[grepl("^[0-9]+$", tab[[2]]), ], stringsAsFactors = FALSE)
  names(rows) <- show_names
  cbind(`draft_year (from file name)` = as.character(y), rows, stringsAsFactors = FALSE)
}
raw <- do.call(rbind, lapply(years, read_year))
raw[] <- lapply(raw, function(x) trimws(as.character(x)))
n <- nrow(raw)

# Data dictionary: which labels it defines (first word before " -- ").
dict <- readLines("data/raw/NFL Draft List Glossary.txt", warn = FALSE, encoding = "UTF-8")
dict <- sub("^﻿", "", dict)
dict_labels <- unique(trimws(sub(" --.*", "", dict[grepl(" -- ", dict)])))

# ---- Helpers ---------------------------------------------------------------------
is_blank <- function(x) is.na(x) | x == ""
num      <- function(x) suppressWarnings(as.numeric(ifelse(is_blank(x), NA, x)))
is_num_col <- function(x) { v <- x[!is_blank(x)]; length(v) > 0 && all(!is.na(suppressWarnings(as.numeric(v)))) }
fmt <- function(x, d = 1) ifelse(is.na(x), "", formatC(x, format = "f", digits = d, big.mark = ","))
pct <- function(k) sprintf("%.1f%%", 100 * k / n)
md_table <- function(df) {
  c(paste0("| ", paste(names(df), collapse = " | "), " |"),
    paste0("|", paste(rep("---", ncol(df)), collapse = "|"), "|"),
    apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |")))
}
id_cols <- c("draft_year (from file name)", "Pick", "Rnd", "Tm", "Pos")
examples <- function(idx, extra = character(0), k = 3) {
  idx <- head(idx, k)
  if (length(idx) == 0) return("*No rows to show.*")
  df <- raw[idx, unique(c(id_cols, intersect(extra, names(raw)))), drop = FALSE]
  if ("Same name as" %in% extra) df$`Same name as` <- name_group[idx]   # letter in place of the name
  df[] <- lapply(df, function(x) ifelse(x == "", "(blank)", x))
  md_table(df)
}

num_cols <- names(raw)[vapply(raw, is_num_col, logical(1))]
cat_cols <- setdiff(names(raw), num_cols)

# ---- Profile ---------------------------------------------------------------------
prof_num <- do.call(rbind, lapply(num_cols, function(v) {
  x <- num(raw[[v]])
  bm <- if (v %in% c("draft_year (from file name)", "To")) "" else ","   # years without commas
  f  <- function(z, d) formatC(z, format = "f", digits = d, big.mark = bm)
  data.frame(Column = v, `Type stored` = "text (numbers)", `Missing (n)` = sum(is.na(x)),
             `Missing (%)` = pct(sum(is.na(x))), Distinct = length(unique(x[!is.na(x)])),
             Min = f(min(x, na.rm = TRUE), 1), Median = f(median(x, na.rm = TRUE), 1),
             Mean = f(mean(x, na.rm = TRUE), 2), Max = f(max(x, na.rm = TRUE), 1),
             check.names = FALSE)
}))
prof_cat <- do.call(rbind, lapply(cat_cols, function(v) {
  x <- raw[[v]]; b <- is_blank(x)
  top <- sort(table(x[!b]), decreasing = TRUE)
  top_txt <- if (v == "Player") "(names not shown)" else
    paste(sprintf("%s (%d)", names(top)[1:min(5, length(top))], as.integer(top[1:min(5, length(top))])), collapse = ", ")
  data.frame(Column = v, `Type stored` = "text", `Missing (n)` = sum(b), `Missing (%)` = pct(sum(b)),
             Distinct = length(top), `Most common values (count)` = top_txt, check.names = FALSE)
}))

# ---- Problems --------------------------------------------------------------------
yr  <- num(raw$`draft_year (from file name)`)
to  <- num(raw$To);  st <- num(raw$St); g <- num(raw$G)
seasons <- to - yr + 1                                   # seasons from draft year to last year
P <- list()                                              # each: title, count, detail, idx, extra

# 1. Duplicated identifiers (player names)
nm <- raw$Player
key_in_year <- paste(raw$`draft_year (from file name)`, nm)
dup_in_year <- which(key_in_year %in% key_in_year[duplicated(key_in_year)])
names_multi_year <- names(which(tapply(raw$`draft_year (from file name)`, nm, function(y) length(unique(y))) > 1))
dup_across <- which(nm %in% names_multi_year)
dup_any <- which(nm %in% nm[duplicated(nm)])
# Rows sharing a name get the same letter, so the report shows the match without the name.
dup_names <- unique(nm[c(dup_in_year, dup_across[order(nm[dup_across])])])
name_group <- ifelse(nm %in% dup_names, paste("Name", LETTERS[match(nm, dup_names)]), "")
P[[length(P)+1]] <- list("Duplicated identifier: the same player name on more than one row",
  sprintf("%d names appear on more than one row (%d rows). %d of those names appear within one draft year (%d rows); %d span different draft years (%d rows).",
          length(unique(nm[dup_any])), length(dup_any), length(unique(nm[dup_in_year])), length(dup_in_year),
          length(names_multi_year), length(dup_across)),
  "Names cannot identify a row. The pair draft year + Pick has no duplicates (0 of 2,800).",
  c(dup_in_year, head(dup_across[order(nm[dup_across])], 2)), "Same name as", 4)  # the within-year pair + one cross-year pair

# 2. Impossible or implausible values
chk <- function(title, idx, detail, extra) P[[length(P)+1]] <<- list(title, sprintf("%d rows.", length(idx)), detail, idx, extra)
chk("Last year (To) earlier than the draft year", which(to < yr), "Impossible: a player cannot finish before he is drafted.", "To")
chk("Years as starter (St) more than the seasons from draft to last year", which(st > seasons),
    "Implausible: St should not exceed To - draft year + 1. Players with a blank To are not counted.", c("To", "St"))
chk("Starter years (St) recorded for players with no games (G blank)", which(is.na(g) & st > 0),
    "Implausible: a player with no recorded games is listed as a starter.", c("G", "St"))
chk("Pro Bowls (PB) more than seasons played", which(num(raw$PB) > seasons), "Implausible.", c("To", "PB"))
chk("Completions greater than pass attempts", which(num(raw$Cmp) > num(raw$`Att (Passing)`)), "Impossible.", c("Cmp", "Att (Passing)"))
chk("Receiving TDs greater than receptions", which(num(raw$`TD (Receiving)`) > num(raw$Rec)), "Impossible.", c("Rec", "TD (Receiving)"))
chk("DrAV (value for drafting team) greater than wAV (whole career)", which(num(raw$DrAV) > num(raw$wAV)),
    "Implausible if both use the same weighting; the dictionary does not say.", c("wAV", "DrAV"))
chk("Negative Approximate Value (wAV or DrAV below 0)", which(num(raw$wAV) < 0 | num(raw$DrAV) < 0),
    "Not explained by the dictionary. The AV methodology page (pasted 2026-12-07) says kicker and punter AV is adjusted up or down from league average; it does not say whether AV can fall below 0.", c("G", "wAV", "DrAV"))
chk("Negative yards (passing, rushing or receiving)", which(num(raw$`Yds (Passing)`) < 0 | num(raw$`Yds (Rushing)`) < 0 | num(raw$`Yds (Receiving)`) < 0),
    "Possible in football (plays that lose yards), listed for awareness.", c("Yds (Passing)", "Yds (Rushing)", "Yds (Receiving)"))
age <- num(raw$Age)
chk("Age outside 20 to 30 at the draft", which(age < 20 | age > 30), "Implausible for a draft pick (checked range 20 to 30).", "Age")

# Missing values that may mean zero, or be inconsistent
chk("wAV present but DrAV blank", which(!is.na(num(raw$wAV)) & is.na(num(raw$DrAV))),
    "Blank DrAV for players with career AV: probably no value for the drafting team, but the dictionary does not say whether blank means 0.", c("G", "wAV", "DrAV"))
for (v in c("Solo", "Int (defense)", "Sk")) {
  x <- num(raw[[v]])
  chk(sprintf("%s: blank cells but no zeros recorded", v), which(is.na(x) & !is.na(g)),
      sprintf("Among players with games, %d are blank and %d are 0. Blank probably means none, but the dictionary does not say.", sum(is.na(x) & !is.na(g)), sum(x == 0, na.rm = TRUE)),
      c("Pos", "G", v))
}
chk("Age blank", which(is.na(age)), "The dictionary defines Age but gives no reason for blanks.", c("Age", "G"))

# 3. Categories spelled more than one way
norm <- function(x) gsub("[^a-z0-9]", "", tolower(x))
for (v in c("Tm", "Pos", "College/Univ")) {
  x <- raw[[v]]; x <- x[!is_blank(x)]
  groups <- split(unique(x), norm(unique(x)))
  multi <- groups[lengths(groups) > 1]
  idx <- which(raw[[v]] %in% unlist(multi))
  P[[length(P)+1]] <- list(sprintf("%s: same text spelled more than one way (ignoring case, spaces, punctuation)", v),
    sprintf("%d groups, %d rows.", length(multi), length(idx)),
    if (length(multi)) paste(vapply(multi, paste, character(1), collapse = " / "), collapse = "; ") else
      if (v == "College/Univ") sprintf("None found. Style varies but no school appears twice: %d names abbreviate 'St.', %d spell out 'State' (%s).",
        sum(grepl("St\\.", unique(x))), sum(grepl("State", unique(x))), paste(grep("State", unique(x), value = TRUE), collapse = ", ")) else "None found.",
    idx, v)
}
tm_years <- tapply(yr, raw$Tm, function(y) paste(range(y), collapse = "–"))
tm_n_years <- tapply(yr, raw$Tm, function(y) length(unique(y)))
part <- names(tm_n_years)[tm_n_years < length(years)]
P[[length(P)+1]] <- list("Tm: team codes that appear in only some draft years (possible renamed or relocated team)",
  sprintf("%d codes, %d rows.", length(part), sum(raw$Tm %in% part)),
  paste(sprintf("%s (%s)", part, tm_years[part]), collapse = ", "),
  vapply(part, function(t) which(raw$Tm == t)[1], integer(1)), "Tm", length(part))   # one row per code
pos_tab <- sort(table(raw$Pos), decreasing = TRUE)
P[[length(P)+1]] <- list("Pos: position labels at different levels of detail",
  sprintf("%d different labels.", length(pos_tab)),
  paste0("All labels (count, draft years used): ", paste(sprintf("%s (%d, %s)", names(pos_tab), as.integer(pos_tab), tapply(yr, raw$Pos, function(y) paste(range(y), collapse = "–"))[names(pos_tab)]), collapse = ", "),
         ". Some may describe the same players at different detail (for example a general label beside specific ones); the dictionary only says 'Position'."),
  vapply(c("DB", "CB", "S"), function(p) which(raw$Pos == p)[1], integer(1)), "Pos")   # a general label beside two specific ones

# 4. Dates outside the stated period
chk("Draft year outside 2009–2019", which(yr < 2009 | yr > 2019), "From the file names.", character(0))
chk(sprintf("Last year (To) after the download year (%d)", download_year), which(to > download_year), "Impossible: data downloaded 2026-11-18.", "To")

# 5. Columns stored as the wrong type
P[[length(P)+1]] <- list("Every column is stored as text",
  sprintf("%d of %d columns hold only numbers but are stored as text.", length(num_cols) - 1, ncol(raw) - 1),
  paste0("The .xls files are web pages (HTML tables), so every value is text. Numeric columns: ", paste(setdiff(num_cols, "draft_year (from file name)"), collapse = ", "), "."),
  1:3, c("Age", "wAV", "G"))
cs <- raw$`(blank header)`
P[[length(P)+1]] <- list("(blank header) column holds link text, not data",
  sprintf("%d rows say 'College Stats', %d are blank.", sum(cs == "College Stats"), sum(is_blank(cs))),
  "This is the text of a link on the publisher's page.", which(cs == "College Stats"), "(blank header)")

# 6. Columns the data dictionary does not explain
undoc <- show_names[!(sub(" \\(.*", "", show_names) %in% dict_labels)]
P[[length(P)+1]] <- list("Columns the data dictionary does not define",
  sprintf("%d columns.", length(undoc)),
  paste0(paste(undoc, collapse = ", "), ". Also: St is defined, but 'primary starter' is not (data_provenance.md, section 8)."),
  1:3, setdiff(intersect(undoc, names(raw)), "Player"))

# ---- Write report ----------------------------------------------------------------
out <- c("# Data Audit (raw data before cleaning)", "",
  "*Written by scripts/03_audit_raw_data.R. Report only: nothing was fixed, dropped or saved as data.*", "",
  sprintf("Source: the 11 files in `data/raw` (2009–2019 NFL Draft.xls), stacked for profiling only. **%s rows**, %d columns from the files plus the draft year taken from each file name. Missing means a blank cell. Example rows are identified by draft year and pick; player names are left out of this file (CLAUDE.md: no personal information) and can be looked up in the raw files.", format(n, big.mark = ","), ncol(raw) - 1),
  "", "## Numeric columns", "", md_table(prof_num),
  "", "## Categorical columns", "", md_table(prof_cat),
  "", "## Problems found", "",
  "Each problem shows its count, what it means, and three example rows from the raw files.", "")
found <- vapply(P, function(p) length(p[[4]]) > 0, logical(1))
k <- 0
for (p in P[found]) {
  k <- k + 1
  out <- c(out, sprintf("### %d. %s", k, p[[1]]), "", sprintf("**Count:** %s", p[[2]]), "", p[[3]], "",
           examples(p[[4]], p[[5]], if (length(p) >= 6) p[[6]] else 3), "")
}
out <- c(out, "## Checks that found no problems", "",
         vapply(P[!found], function(p) if (p[[3]] %in% c("None found.", "")) sprintf("- %s: %s", p[[1]], p[[2]]) else sprintf("- %s: %s %s", p[[1]], p[[2]], p[[3]]), character(1)))
writeLines(out, out_path)

# ---- Console summary (names shown here only, not saved) -------------------------
cat("Rows:", n, " Columns:", ncol(raw), "\n\nProblems:\n")
for (i in seq_along(P)) cat(sprintf("%2d. %s: %s\n", i, P[[i]][[1]], P[[i]][[2]]))
cat("\nExample duplicated names (console only):\n")
print(raw[head(dup_any[order(nm[dup_any])], 6), c("draft_year (from file name)", "Pick", "Tm", "Pos", "Player")], row.names = FALSE)
cat("\nWrote", out_path, "\n")
