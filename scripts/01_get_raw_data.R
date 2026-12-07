# 01_get_raw_data.R
# Gets the raw data into data/raw and records where it came from.
#
# Source: Pro Football Reference (Sports Reference LLC), NFL draft pages 2009-2019.
# These files cannot be downloaded by a script:
#   - Each .xls is generated in the browser by the page's "Share & Export" menu,
#     so there is no file address to download from.
#   - Sports Reference's terms forbid automated access ("scripts, bots, scrapers")
#     without written permission: https://www.sports-reference.com/data_use.html
# So this script never downloads. It checks that each file was placed in data/raw
# by hand, stops with instructions if any is missing, and otherwise records each
# file's size, SHA-256 checksum, rows and columns in documentation/data_provenance.md.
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
      "  Above the 'Drafted Players' table, open 'Share & Export' and choose\n",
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
prov <- c(
  "# Data Provenance",
  "",
  "*Written by scripts/01_get_raw_data.R. Do not edit by hand; rerun the script.*",
  "",
  "## Source",
  "",
  "- **Publisher:** Pro Football Reference, part of Sports Reference LLC",
  "- **Dataset:** NFL draft pages, one per draft year, 2009-2019 (table \"Drafted Players\")",
  "- **Terms of use:** https://www.sports-reference.com/data_use.html and https://www.sports-reference.com/termsofuse.html (clause 5)",
  "- **AI use:** the terms bar using site content to prompt or instruct AI models. The student raised this with the course instructor and reported the instructor's go-ahead on 2026-12-07.",
  "",
  "## How the files were obtained (by hand, not by script)",
  "",
  "The files cannot be downloaded by a script: each one is generated in the browser by the page's export menu, and the publisher's terms forbid automated access without written permission.",
  "",
  "1. Open the draft page for the year in a web browser, e.g. https://www.pro-football-reference.com/years/2009/draft.htm.",
  "2. Above the \"Drafted Players\" table, open **Share & Export** and choose **Get as Excel Workbook**.",
  "3. Save the file as `<year> NFL Draft.xls` and place it in `data/raw/` unchanged.",
  "4. The data dictionary (`NFL Draft List Glossary.txt`): the student copied the column definitions from https://www.pro-football-reference.com/about/glossary.htm into a Google Doc, downloaded it as plain text (.txt), and placed it in `data/raw/` unchanged.",
  "",
  "## Files",
  "",
  "| File | Source address | Downloaded (macOS record) | Size (bytes) | First recorded | SHA-256 | Player rows x columns |",
  "|---|---|---|---|---|---|---|",
  row_md,
  "",
  sprintf("**Total player rows:** %d across %d files. Last checked: %s.",
          sum(data_files$rows), nrow(data_files), now)
)
writeLines(prov, prov_path)

# ---- 6. Report ----------------------------------------------------------------------
cat("\nRaw files checked:", nrow(files), "\n")
print(data.frame(file = data_files$file, rows = data_files$rows, cols = data_files$cols), row.names = FALSE)
cat("\nTotal player rows:", sum(data_files$rows), "\n")
cat("\nFirst five rows of", data_files$file[1], ":\n")
print(head(tables[[1]], 5))
cat("\nWrote", prov_path, "and", manifest_path, "\n")
