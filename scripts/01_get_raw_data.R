# 01_get_raw_data.R
# Gets the raw data into data/raw and records where it came from.
#
# Source: Pro Football Reference (Sports Reference LLC), NFL draft pages 2009-2019.
# These files cannot be downloaded by a script:
#   - Each .xls is generated in the browser by the page's "Export Data" link,
#     so there is no file address to download from.
#   - Sports Reference's terms forbid automated access ("scripts, bots, scrapers")
#     without written permission: https://www.sports-reference.com/data_use.html
# So this script never downloads. It checks that each file was placed in data/raw
# by hand, stops with instructions if any is missing, and otherwise records each
# file's size, SHA-256 checksum, rows and columns in documentation/data_provenance.md
# (only inside the marked "file facts" block; the rest of that file is written by hand).
#
# The record is kept stable so that a fresh copy of the project rebuilds it unchanged:
#   - Download dates come from macOS file information that a browser attaches when it saves a
#     file. A copy downloaded from GitHub does not carry it, so once a date is recorded in
#     documentation/raw_file_manifest.csv it is kept from there (only for a file whose checksum
#     still matches).
#   - The date at the bottom of the block is when the facts last changed, not when this script
#     last ran: if every fact is the same as before, the earlier date is kept.
#
# It never writes to data/raw. Run from the project folder:
#   Rscript scripts/01_get_raw_data.R

suppressPackageStartupMessages({
  library(digest)  # checksums
  library(rvest)   # the .xls files are really HTML tables
})

if (!file.exists("CLAUDE.md")) stop("Run this script from the project folder.")

raw_dir       <- "data/raw"
manifest_path <- "documentation/raw_file_manifest.csv"  # checksums recorded on first sight
prov_path     <- "documentation/data_provenance.md"

years <- 2009:2019
files <- data.frame(
  file   = c(sprintf("%d NFL Draft.xls", years), "NFL Draft List Glossary.txt"),
  source = c(sprintf("https://www.pro-football-reference.com/years/%d/draft.htm", years),
             "https://www.pro-football-reference.com/about/glossary.htm (text copied by the student into a Google Doc and exported as .txt)"),
  role   = c(rep("data", length(years)), "data dictionary"),
  stringsAsFactors = FALSE
)
files$path <- file.path(raw_dir, files$file)

# ---- 1. Stop with instructions if any file is missing --------------------------------
missing <- files[!file.exists(files$path), ]
if (nrow(missing) > 0) {
  cat("\nThese files are not in data/raw yet:\n")
  cat(paste0("  - ", missing$file, collapse = "\n"), "\n\n")
  cat("They cannot be downloaded by a script. Place them by hand:\n",
      "  For each draft year, open its page in a web browser, e.g.\n",
      "    https://www.pro-football-reference.com/years/2009/draft.htm\n",
      "  Just above the draft table, click 'Export Data' and choose\n",
      "  'Get as Excel Workbook'. Save it in data/raw as '<year> NFL Draft.xls'.\n",
      "  Or copy the copies you saved on 2026-11-18 from Desktop/BUAN 314 unchanged.\n",
      "Then run this script again. Nothing was written.\n", sep = "")
  quit(status = 1)
}

# ---- 2. Size, checksum, download date ------------------------------------------------
files$size_bytes <- file.size(files$path)
files$sha256     <- vapply(files$path, digest, character(1), algo = "sha256", file = TRUE)

downloaded_at <- function(path) {   # macOS records when a browser saved the file
  if (Sys.info()[["sysname"]] != "Darwin") return(NA_character_)
  out <- suppressWarnings(system2("mdls", c("-raw", "-name", "kMDItemDownloadedDate",
                                            shQuote(path)), stdout = TRUE))
  stamp <- regmatches(out, regexpr("[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9:]{8} [+-][0-9]{4}", out))
  if (length(stamp) == 0) NA_character_ else stamp[1]
}
files$downloaded <- vapply(files$path, downloaded_at, character(1))

# ---- 3. Compare with checksums recorded earlier --------------------------------------
# A raw file must never change. On the first run the checksums are recorded; on later
# runs a different checksum stops the script.
if (file.exists(manifest_path)) {
  known <- read.csv(manifest_path, stringsAsFactors = FALSE)
  both  <- merge(files[, c("file", "sha256")], known[, c("file", "sha256")],
                 by = "file", suffixes = c("_now", "_recorded"))
  changed <- both$file[both$sha256_now != both$sha256_recorded]
  if (length(changed) > 0) {
    stop("These raw files differ from the recorded checksum (raw files must not change): ",
         paste(changed, collapse = ", "))
  }
  files$first_recorded <- known$first_recorded[match(files$file, known$file)]
  # Keep a download date already recorded (a fresh copy from GitHub has no macOS record).
  recorded_dl <- known$downloaded[match(files$file, known$file)]
  files$downloaded <- ifelse(!is.na(recorded_dl) & recorded_dl != "", recorded_dl, files$downloaded)
} else {
  files$first_recorded <- NA_character_
}
now <- format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")
files$first_recorded[is.na(files$first_recorded)] <- now
write.csv(files[, c("file", "source", "size_bytes", "sha256", "downloaded", "first_recorded")],
          manifest_path, row.names = FALSE)

# ---- 4. Rows and columns of each data file -------------------------------------------
# The table has two header rows and may repeat its header inside the body. A player row
# is one whose "Pick" cell is a whole number.
read_draft <- function(path) {
  tab <- html_table(html_element(read_html(path), "table"), header = FALSE)
  hdr <- which(apply(tab, 1, function(r) "Pick" %in% r))[1]
  names(tab) <- make.unique(as.character(unlist(tab[hdr, ])))
  tab[grepl("^[0-9]+$", tab$Pick), ]
}
data_files <- files[files$role == "data", ]
tables     <- lapply(data_files$path, read_draft)
data_files$rows <- vapply(tables, nrow, integer(1))
data_files$cols <- vapply(tables, ncol, integer(1))
files$rows_cols <- ""
files$rows_cols[files$role == "data"] <- paste(data_files$rows, "x", data_files$cols)

# ---- 5. Write the provenance record --------------------------------------------------
row_md <- sprintf("| %s | %s | %s | %s | %s | `%s` | %s |",
                  files$file, files$source, ifelse(is.na(files$downloaded), "not recorded", files$downloaded),
                  format(files$size_bytes, big.mark = ","), files$first_recorded, files$sha256,
                  ifelse(files$rows_cols == "", "not a data table", files$rows_cols))
# data_provenance.md is written by hand, except the block between these two markers,
# which this script replaces on every run. Everything outside the block is kept.
block_start <- "<!-- FILE FACTS START: written by scripts/01_get_raw_data.R, do not edit inside this block -->"
block_end   <- "<!-- FILE FACTS END -->"
facts <- c(
  "| File | Source address | Downloaded (macOS record) | Size (bytes) | First recorded | SHA-256 | Player rows x columns |",
  "|---|---|---|---|---|---|---|",
  row_md,
  ""
)
total_line <- sprintf("**Total player rows:** %d across %d files.", sum(data_files$rows), nrow(data_files))
old <- if (file.exists(prov_path)) readLines(prov_path, warn = FALSE) else character(0)
s <- match(block_start, old); e <- match(block_end, old)
# Keep the earlier date if no fact changed (the old line may say "Last checked:" or "Facts last changed:").
changed_at <- now
if (!is.na(s) && !is.na(e) && e > s) {
  old_block <- old[(s + 1):(e - 1)]
  old_total <- old_block[length(old_block)]
  old_stamp <- sub(".*(Last checked|Facts last changed): ([^.]*)\\..*", "\\2", old_total)
  if (identical(old_block[-length(old_block)], facts) && startsWith(old_total, total_line) &&
      old_stamp != old_total) changed_at <- old_stamp
}
block <- c(block_start, facts,
           sprintf("%s Facts last changed: %s.", total_line, changed_at),
           block_end)
if (!is.na(s) && !is.na(e) && e > s) {
  prov <- c(old[seq_len(s - 1)], block, old[-seq_len(e)])
} else {
  prov <- c("# Data Provenance", "", "## File facts", "", block)  # first run: start a new file
}
writeLines(prov, prov_path)

# ---- 6. Report ----------------------------------------------------------------------
cat("\nRaw files checked:", nrow(files), "\n")
print(data.frame(file = data_files$file, rows = data_files$rows, cols = data_files$cols), row.names = FALSE)
cat("\nTotal player rows:", sum(data_files$rows), "\n")
cat("\nFirst five rows of", data_files$file[1], ":\n")
print(head(tables[[1]], 5))
cat("\nFacts last changed:", changed_at, if (changed_at != now) "(nothing changed in this run)" else "", "\n")
cat("\nWrote", prov_path, "and", manifest_path, "\n")
