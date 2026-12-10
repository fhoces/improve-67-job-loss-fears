# 04_postings.R
# Monthly postings panel by 3-digit SOC minor group, February 2021 to February 2025
# (paper lines 248 to 250, 359), outcome log(postings) (line 323), post from December 2022
# (line 355), restricted to the minor groups kept by 02_adoption.R with a predicted adoption.
# Code written from the paper by the project; the authors published none.
#
# Inputs: DATA_DIR/postings.csv (layout: 00_layout.md), OUT_DIR/predicted_minor.csv
# Outputs (folder OUT_DIR): panel.csv, panel_dropped.csv
#
# Switches (environment variables), defaults in brackets:
#   ZERO       [drop]     switch 6g: a cell-month with zero postings leaves the regression (drop),
#                         or the outcome becomes log(1 + postings) for every cell-month (log1p)
#   START      [2021-02]  first month (line 250)
#   END        [2025-02]  last month (line 250)
#   POST_FROM  [2022-12]  first month of the post period (line 355)
#
# Usage: DATA_DIR=<data> OUT_DIR=<out> Rscript 04_postings.R

suppressPackageStartupMessages(library(data.table))

env <- function(k, d) { v <- Sys.getenv(k); if (nzchar(v)) v else d }
data_dir  <- env("DATA_DIR", "data")
out_dir   <- env("OUT_DIR", "out")
zero      <- env("ZERO", "drop")
start     <- env("START", "2021-02")
end       <- env("END", "2025-02")
post_from <- env("POST_FROM", "2022-12")
stopifnot(zero %in% c("drop", "log1p"))

read_input <- function(f) {
  first <- readLines(f, n = 1)
  fread(f, skip = if (startsWith(first, "MADE UP")) 1 else 0, colClasses = "character")
}

pr <- fread(file.path(out_dir, "predicted_minor.csv"))
po <- read_input(file.path(data_dir, "postings.csv"))
po[, postings := as.numeric(postings)]
po <- po[, .(postings = sum(postings)), by = .(soc_minor, ym)]  # one line per cell-month

months <- format(seq(as.Date(paste0(start, "-01")), as.Date(paste0(end, "-01")), by = "month"), "%Y-%m")
grid <- CJ(soc_minor = pr$soc_minor, ym = months)
panel <- merge(grid, po, by = c("soc_minor", "ym"), all.x = TRUE)

dropped <- panel[is.na(postings), .(soc_minor, ym, postings, reason = "no line in postings file")]
panel <- panel[!is.na(postings)]
if (zero == "drop") {
  dropped <- rbind(dropped, panel[postings == 0, .(soc_minor, ym, postings, reason = "zero postings")])
  panel <- panel[postings > 0]
  panel[, log_postings := log(postings)]
} else {
  panel[, log_postings := log1p(postings)]
}
panel[, post := as.integer(ym >= post_from)]
setorder(panel, soc_minor, ym)
fwrite(panel, file.path(out_dir, "panel.csv"))
fwrite(dropped[order(soc_minor, ym)], file.path(out_dir, "panel_dropped.csv"))
cat("settings: ZERO =", zero, " START =", start, " END =", end, " POST_FROM =", post_from, "\n")
cat("months:", length(months), " cells:", uniqueN(panel$soc_minor),
    " cell-months kept:", nrow(panel), " dropped:", nrow(dropped), "\n")
