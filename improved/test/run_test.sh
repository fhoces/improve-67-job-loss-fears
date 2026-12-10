#!/bin/bash
# run_test.sh: execution test of scripts 02 to 05 on MADE-UP files.
# Writes only "passed" or "failed" per check to RESULT.txt; prints no number.
# Usage: bash run_test.sh <improve folder>
set -u
ROOT="$1"
T="$ROOT/test"
rm -rf "$T/data" "$T/out"
mkdir -p "$T/out"
cp "$ROOT/out/exposure_minor.csv" "$T/out/exposure_minor.csv"
EXPO="$ROOT/out/exposure_minor.csv" TEST_DIR="$T" Rscript "$T/make_test_data.R" >/dev/null 2>&1 || { echo "generator: failed" > "$T/RESULT.txt"; exit 1; }

ok=passed
for s in 02_adoption 03_predicted 04_postings 05_did; do
  DATA_DIR="$T/data" OUT_DIR="$T/out" Rscript "$ROOT/code/$s.R" >/dev/null 2>&1 || ok=failed
done

T="$T" Rscript -e '
suppressPackageStartupMessages(library(data.table))
t <- Sys.getenv("T"); o <- file.path(t, "out")
des <- readLines(file.path(t, "design.txt"))
small <- sub("small_group ", "", des[1])
r <- function(ok) if (isTRUE(ok)) "passed" else "failed"
ad <- tryCatch(fread(file.path(o, "adoption_minor.csv")), error = function(e) NULL)
pr <- tryCatch(fread(file.path(o, "predicted_minor.csv")), error = function(e) NULL)
dr <- tryCatch(fread(file.path(o, "panel_dropped.csv"), colClasses = "character"), error = function(e) NULL)
fi <- tryCatch(fread(file.path(o, "fit.csv")), error = function(e) NULL)
dd <- tryCatch(fread(file.path(o, "did.csv")), error = function(e) NULL)
c2 <- !is.null(ad) && !is.null(pr) && ad[soc_minor == small, kept] == 0 && !(small %in% pr$soc_minor)
zc <- strsplit(sub("zero_cells ", "", des[2]), " ")[[1]]
c3 <- !is.null(dr) && nrow(dr[reason == "zero postings"]) == 2 &&
      setequal(paste0(dr[reason == "zero postings", soc_minor], "@", dr[reason == "zero postings", ym]), zc)
sig <- function(x, y) signif(x, 6) == signif(y, 6)
c4 <- !is.null(dd) && !is.null(fi) &&
      sig(dd[panel == "B", coef], dd[panel == "A", coef] / fi$slope) &&
      sig(dd[panel == "B", se],   dd[panel == "A", se]   / fi$slope)
cat(paste0("check 2, the group under 20 respondents is dropped: ", r(c2), "\n"),
    paste0("check 3, the two zero months are counted as dropped: ", r(c3), "\n"),
    paste0("check 4, Panel B coefficient and standard error equal Panel A divided by the slope (6 significant digits): ", r(c4), "\n"),
    file = file.path(t, "RESULT.part"), sep = "")
' >/dev/null 2>&1 || ok=failed

{
  echo "MADE-UP FILES, EXECUTION TEST ONLY. No number from this test is a result."
  echo "check 1, scripts 02 to 05 finish: $ok"
  if [ -f "$T/RESULT.part" ]; then cat "$T/RESULT.part"; else echo "checks 2 to 4: failed (check script did not run)"; fi
} > "$T/RESULT.txt"
rm -f "$T/RESULT.part"
cat "$T/RESULT.txt"
