# 02_combine_draft_years.R
# Stacks the 11 yearly draft tables (2009-2019) into one table, one row per drafted player.
#
# What it changes (approved by the student on 2026-12-09):
#   - Adds draft_year, taken from each file name, because the tables have no year column.
#   - Stacks the rows. No rows are dropped and no values are changed.
#   - Removes the Player column (names), approved by the student on 2026-12-09.
#   - Gives the repeated column labels unique names (see `new_names` below), because
#     one table cannot hold two columns with the same name.
#   - Values are kept exactly as the text in the raw files; empty cells stay empty.
#
# Reads:  data/raw/<year> NFL Draft.xls   (never written to)
# Writes: data/processed/draft_2009_2019.csv
# Run from the project folder:  Rscript scripts/02_combine_draft_years.R

suppressPackageStartupMessages(library(rvest))

if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")

years    <- 2009:2019
out_path <- "data/processed/draft_2009_2019.csv"

# Column labels exactly as they appear in each raw table's header, left to right.
raw_labels <- c("Rnd", "Pick", "Tm", "Player", "Pos", "Age", "To", "AP1", "PB", "St",
                "wAV", "DrAV", "G", "Cmp", "Att", "Yds", "TD", "Int", "Att", "Yds", "TD",
                "Rec", "Yds", "TD", "Solo", "Int", "Sk", "College/Univ", "")

# Names used in the processed table. Labels that appear once are kept as they are.
# Repeated labels (Att, Yds, TD, Int) get a prefix from the header group they sit
# under in the raw table: Passing (columns 15-18), Rushing (19-21), Receiving (23-24).
# The second Int (column 26) has no group header; its tooltip in the raw file reads
# "Passes intercepted on defense", so it becomes Def_Int. The unnamed last column
# holds the text "College Stats" in every row, so it becomes College_Stats.
new_names <- c("Rnd", "Pick", "Tm", "Player", "Pos", "Age", "To", "AP1", "PB", "St",
               "wAV", "DrAV", "G", "Cmp", "Pass_Att", "Pass_Yds", "Pass_TD", "Pass_Int",
               "Rush_Att", "Rush_Yds", "Rush_TD", "Rec", "Rec_Yds", "Rec_TD", "Solo",
               "Def_Int", "Sk", "College/Univ", "College_Stats")

read_year <- function(y) {
  path <- sprintf("data/raw/%d NFL Draft.xls", y)
  tab  <- html_table(html_element(read_html(path), "table"), header = FALSE,
                     convert = FALSE)                          # keep every value as text
  hdr  <- which(apply(tab, 1, function(r) "Pick" %in% r))[1]
  labels <- as.character(unlist(tab[hdr, ]))
  if (!identical(labels, raw_labels)) {
    stop(path, ": header labels differ from the expected 29. Found: ",
         paste(labels, collapse = " | "))
  }
  rows <- tab[grepl("^[0-9]+$", tab[[2]]), ]                    # player rows: Pick is a whole number
  names(rows) <- new_names
  cbind(draft_year = y, rows, stringsAsFactors = FALSE)
}

tables <- lapply(years, read_year)
rows_before <- vapply(tables, nrow, integer(1))
expected    <- sum(rows_before)

draft <- do.call(rbind, tables)
rownames(draft) <- NULL

# Remove player names (approved by the student on 2026-12-09): a name is a personal
# identifier, the analysis does not use it, and draft_year + Pick identifies each row.
# The raw files in data/raw still hold the names.
draft$Player <- NULL

# ---- Checks -----------------------------------------------------------------------
stopifnot(
  nrow(draft) == expected,                                      # no rows gained or lost
  !any(duplicated(draft[, c("draft_year", "Pick")])),          # one row per year and pick
  ncol(draft) == length(new_names),                             # 29 raw columns + draft_year - Player
  !"Player" %in% names(draft)
)

dir.create(dirname(out_path), showWarnings = FALSE, recursive = TRUE)
write.csv(draft, out_path, row.names = FALSE, na = "", fileEncoding = "UTF-8")

# ---- Report -----------------------------------------------------------------------
cat("Rows before, by table:\n")
print(data.frame(draft_year = years, rows = rows_before), row.names = FALSE)
cat(sprintf("\n%-28s %6s\n", "", "rows"))
cat(sprintf("%-28s %6d\n", "Before (11 tables, summed)", expected))
cat(sprintf("%-28s %6d\n", "After (stacked table)", nrow(draft)))
cat(sprintf("%-28s %6d\n", "Expected", expected))
cat(sprintf("\nColumns: %d (29 from the raw tables + draft_year - Player)\n", ncol(draft)))
cat("Duplicate (draft_year, Pick) pairs:", sum(duplicated(draft[, c("draft_year", "Pick")])), "\n")
cat("Wrote", out_path, "\n")
