# run_all.R
# The master script: rebuilds every number, table and figure from the raw data in data/raw.
#
# It runs each numbered script in scripts/ in order (00, 01, 02, ...), each in its own fresh R
# session started with --vanilla, so no script depends on anything left over from another or from
# your own session. After each script it prints whether it finished, how long it took and which
# files it wrote. If a script stops with an error, run_all.R stops there and prints that error.
#
# How to run (see README.md): open the project in RStudio (double-click the .Rproj file), then
#   source("run_all.R")          in the Console, or click "Source" with this file open.
# From a terminal in the project folder:  Rscript run_all.R
#
# Packages needed: ggplot2, patchwork, rvest, digest, farver, scales (README.md, "Software").
# Before running anything it checks that they are installed and lists every package whose installed
# version differs from the version recorded in renv.lock (a difference does not stop the run).
# Changes nothing in data/raw.

if (!file.exists("CLAUDE.md") || !dir.exists("scripts"))
  stop("Run this from the project folder (open the .Rproj file in RStudio first).", call. = FALSE)

needed  <- c("ggplot2", "patchwork", "rvest", "digest", "farver", "scales")
missing <- needed[!vapply(needed, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing))
  stop("These packages are not installed: ", paste(missing, collapse = ", "), "\n",
       "To install the exact versions used (README steps 3 and 4):\n",
       "  install.packages(\"renv\"); renv::activate()     then, after R restarts:  renv::restore()\n",
       "If renv::restore() failed, use the newest versions instead:\n",
       "  renv::deactivate()     then, after R restarts:\n",
       "  install.packages(c(", paste0('"', needed, '"', collapse = ", "), "))\n",
       "Then run source(\"run_all.R\") again.", call. = FALSE)

# Compare installed versions with renv.lock (read as plain text, so no extra package is needed).
if (file.exists("renv.lock")) {
  lock <- readLines("renv.lock", warn = FALSE)
  pk <- sub('.*: "(.*)",?$', "\\1", grep('^ {6}"Package": ', lock, value = TRUE))
  vr <- sub('.*: "(.*)",?$', "\\1", grep('^ {6}"Version": ', lock, value = TRUE))
  r_rec <- sub('.*: "(.*)",?$', "\\1", grep('^ {4}"Version": ', lock, value = TRUE)[1])
  if (length(pk) == length(vr)) {
    rec  <- setNames(vr, pk)[pk != "renv"]
    have <- vapply(names(rec), function(p) {
      v <- suppressWarnings(utils::packageDescription(p, fields = "Version"))
      if (is.na(v)) "not installed" else v }, "")
    diff <- names(rec)[have != rec]
    r_now <- paste(R.version$major, R.version$minor, sep = ".")
    if (length(diff) || (!is.na(r_rec) && r_now != r_rec)) {
      cat("Note: this computer's versions differ from renv.lock, so results may differ slightly:\n")
      if (!is.na(r_rec) && r_now != r_rec) cat(sprintf("  %-12s recorded %-8s here %s\n", "R", r_rec, r_now))
      cat(sprintf("  %-12s recorded %-8s here %s\n", diff, rec[diff], have[diff]), sep = "")
      cat("To use the recorded versions, follow README steps 3 and 4 (renv). Continuing.\n\n")
    } else {
      cat("Package versions: all", length(rec), "match renv.lock.\n")
    }
  }
}

scripts <- sort(list.files("scripts", pattern = "^[0-9]{2}_.*\\.R$", full.names = TRUE))
rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
watched <- c("data", "documentation", "output", "docs", "report")       # folders whose files are tracked

snapshot <- function() {
  f <- list.files(watched, recursive = TRUE, full.names = TRUE, all.files = FALSE)
  setNames(file.mtime(f), f)
}

cat(sprintf("run_all.R: %d scripts, %s, started %s\n\n", length(scripts), R.version.string,
            format(Sys.time(), "%Y-%m-%d %H:%M:%S")))
t_all <- Sys.time(); all_written <- character(0)

for (s in scripts) {
  before <- snapshot(); t0 <- Sys.time()
  out <- suppressWarnings(system2(rscript, c("--vanilla", shQuote(s)), stdout = TRUE, stderr = TRUE))
  status <- attr(out, "status"); secs <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  after <- snapshot()
  written <- names(after)[is.na(before[names(after)]) | after > before[names(after)]]
  if (!is.null(status) && status != 0) {
    cat(sprintf("FAILED  %-32s after %5.1f s\n", basename(s), secs))
    cat(tail(out, 25), sep = "\n")
    stop(sprintf("%s stopped with an error (shown above). Nothing after it was run.", basename(s)), call. = FALSE)
  }
  cat(sprintf("done    %-32s %5.1f s   %2d file(s) written\n", basename(s), secs, length(written)))
  if (length(written)) cat(paste0("          ", sort(written)), sep = "\n")
  all_written <- union(all_written, written)
}

cat(sprintf("\nAll %d scripts finished in %.1f seconds. %d distinct files written.\n",
            length(scripts), as.numeric(difftime(Sys.time(), t_all, units = "secs")), length(all_written)))
