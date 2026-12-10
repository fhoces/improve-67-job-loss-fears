# 02_adoption.R
# Survey adoption rate by 3-digit SOC minor group: share answering Yes to "Do you use
# generative AI for your job?" (UseGenAIForJob; paper lines 161 to 162, 1254 to 1255),
# reweighted to November 2024 CPS cells (footnote 3, lines 224 to 228), and the
# respondent threshold (line 300; 10 and 30 in Table A.6, line 302).
# Code written from the paper by the project; the authors published none.
#
# Inputs (folder DATA_DIR): survey.csv, occ_map.csv, cps_cells.csv (layout: 00_layout.md)
# Output (folder OUT_DIR): adoption_minor.csv
#
# Switches (environment variables), defaults in brackets:
#   EMP_SET    [employed]  switch 6d: who enters: employed (question 9 = employed full-time,
#                          part-time, contractor, self-employed; lines 1532 to 1545) or all
#   SCREENED   [no]        switch 6d: respondents ended at "heard of" or "used before"
#                          (lines 1614 to 1637) count as No (no) or leave the denominator (drop)
#   WEIGHTS    [cps]       switch 6d: cps (CPS cell weights) or none
#   ATTENTION  [drop]      switch 6d: respondents failing the attention check: drop or keep (line 171)
#   MIN_RESP   [20]        switch 6e: minimum respondents per minor group (line 300; 10 or 30, line 302)
#   COUNT_BASE [denom]     switch 6e: respondents counted for the threshold: denom (those in the
#                          adoption denominator) or all (every respondent mapped to the group)
#
# Usage: DATA_DIR=<data> OUT_DIR=<out> Rscript 02_adoption.R

suppressPackageStartupMessages(library(data.table))

env <- function(k, d) { v <- Sys.getenv(k); if (nzchar(v)) v else d }
data_dir   <- env("DATA_DIR", "data")
out_dir    <- env("OUT_DIR", "out")
emp_set    <- env("EMP_SET", "employed")
screened   <- env("SCREENED", "no")
wts        <- env("WEIGHTS", "cps")
attention  <- env("ATTENTION", "drop")
min_resp   <- as.integer(env("MIN_RESP", "20"))
count_base <- env("COUNT_BASE", "denom")
stopifnot(emp_set %in% c("employed", "all"), screened %in% c("no", "drop"),
          wts %in% c("cps", "none"), attention %in% c("drop", "keep"),
          count_base %in% c("denom", "all"), !is.na(min_resp))
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# Read a CSV, skipping a first line that marks a made-up test file
read_input <- function(f) {
  first <- readLines(f, n = 1)
  fread(f, skip = if (startsWith(first, "MADE UP")) 1 else 0, colClasses = "character")
}

sv  <- read_input(file.path(data_dir, "survey.csv"))
map <- read_input(file.path(data_dir, "occ_map.csv"))
sv  <- merge(sv, map[, .(detailed_occ, soc_minor)], by = "detailed_occ", all.x = TRUE)
sv  <- sv[!is.na(soc_minor) & soc_minor != ""]

employed <- c("employed_full", "employed_part", "contractor", "self_employed")
if (emp_set == "employed") sv <- sv[emp_status %in% employed]
if (attention == "drop") sv <- sv[attention_pass == "1"]
all_counts <- sv[, .(n_all = .N), by = soc_minor]

# Adoption: Yes to question 14; ended at question 12 or 13 means question 14 is empty
sv[, answered14 := UseGenAIForJob %in% c("Yes", "No")]
if (screened == "drop") sv <- sv[answered14 == TRUE]
sv[, adopt := as.numeric(UseGenAIForJob == "Yes")]

# CPS cell weights: each respondent gets cps_weight(cell) / respondents in the cell (all waves pooled)
cells <- c("age_group", "sex", "educ_group", "race_group")
if (wts == "cps") {
  cps <- read_input(file.path(data_dir, "cps_cells.csv"))
  cps[, cps_weight := as.numeric(cps_weight)]
  sv[, n_cell := .N, by = cells]
  sv <- merge(sv, cps[, c(cells, "cps_weight"), with = FALSE], by = cells, all.x = TRUE)
  n_nocell <- sv[is.na(cps_weight), .N]
  if (n_nocell > 0) cat("respondents in a cell absent from the CPS table, dropped:", n_nocell, "\n")
  sv <- sv[!is.na(cps_weight)]
  sv[, w := cps_weight / n_cell]
} else {
  sv[, w := 1]
}

ad <- sv[, .(respondents = .N, adoption_rate = sum(w * adopt) / sum(w)), by = soc_minor]
ad <- merge(ad, all_counts, by = "soc_minor", all = TRUE)
ad[is.na(respondents), respondents := 0L]
ad[, n_for_rule := if (count_base == "denom") respondents else n_all]
ad[, kept := as.integer(n_for_rule >= min_resp)]
ad[, c("n_all", "n_for_rule") := NULL]
setorder(ad, soc_minor)
fwrite(ad, file.path(out_dir, "adoption_minor.csv"))
cat("settings: EMP_SET =", emp_set, " SCREENED =", screened, " WEIGHTS =", wts,
    " ATTENTION =", attention, " MIN_RESP =", min_resp, " COUNT_BASE =", count_base, "\n")
cat("minor groups seen:", nrow(ad), " kept:", sum(ad$kept), "\n")
