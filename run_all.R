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
# Changes nothing in data/raw.

if (!file.exists("CLAUDE.md") || !dir.exists("scripts"))
  stop("Run this from the project folder (open the .Rproj file in RStudio first).", call. = FALSE)

needed  <- c("ggplot2", "patchwork", "rvest", "digest", "farver", "scales")
missing <- needed[!vapply(needed, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing))
  stop("Install these packages first, then run again:\n  install.packages(c(",
       paste0('"', missing, '"', collapse = ", "), "))", call. = FALSE)

scripts <- sort(list.files("scripts", pattern = "^[0-9]{2}_.*\\.R$", full.names = TRUE))
rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
watched <- c("data", "documentation", "output", "docs")       # folders whose files are tracked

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
