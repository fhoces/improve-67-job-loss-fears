# 01_exposure.R
# Exposure score by 3-digit SOC minor group: Eloundou et al. (2024) occupation scores,
# aggregated with OES May 2022 employment weights (paper lines 182 to 185, 291 to 292).
# Code written from the paper by the project; the authors published none.
#
# Inputs (folder IN_DIR):  occ_level.csv (Eloundou et al.), national_M2022_dl.xlsx (BLS OES May 2022)
# Outputs (folder OUT_DIR): exposure_minor.csv, oes_unscored.csv
#
# Switches (environment variables), defaults in brackets:
#   RATING     [dv_rating_beta]  switch 6a: Eloundou column used as the beta score
#                                (dv_rating_beta = GPT-4 rating, human_rating_beta = human rating)
#   SUBCODE    [mean]            switch 6b: how O*NET-SOC sub-codes (xx-xxxx.01, .02) combine
#                                into one six-digit SOC code: mean or first (the .00 code if present)
#   UNSCORED   [drop]            switch 6b: OES detailed codes with no score: drop (leave the
#                                weights) or broad (take the employment-weighted score of the
#                                scored codes in their OES broad group)
#   WEIGHT     [TOT_EMP]         switch 6c: OES column used as the employment weight
#
# Usage: IN_DIR=<inputs> OUT_DIR=<out> Rscript 01_exposure.R

suppressPackageStartupMessages({
  library(data.table)
  library(readxl)
})

env <- function(k, d) { v <- Sys.getenv(k); if (nzchar(v)) v else d }
in_dir   <- env("IN_DIR", "inputs")
out_dir  <- env("OUT_DIR", "out")
rating   <- env("RATING", "dv_rating_beta")
subcode  <- env("SUBCODE", "mean")
unscored <- env("UNSCORED", "drop")
wcol     <- env("WEIGHT", "TOT_EMP")
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

stopifnot(rating %in% c("dv_rating_beta", "human_rating_beta"),
          subcode %in% c("mean", "first"), unscored %in% c("drop", "broad"))

# Eloundou et al. scores, one line per O*NET-SOC code
elou <- fread(file.path(in_dir, "occ_level.csv"), colClasses = list(character = "O*NET-SOC Code"))
setnames(elou, "O*NET-SOC Code", "onet")
elou[, score := get(rating)]
elou[, soc6 := substr(onet, 1, 7)]
elou[, sub := substr(onet, 9, 10)]
if (subcode == "mean") {
  soc6 <- elou[, .(score = mean(score), n_sub = .N), by = soc6]
} else {
  setorder(elou, soc6, sub)
  soc6 <- elou[, .(score = score[1], n_sub = .N), by = soc6]
}

# OES May 2022, national, cross-industry
oes <- as.data.table(read_excel(file.path(in_dir, "national_M2022_dl.xlsx"), sheet = 1))
oes[, w := as.numeric(get(wcol))]
minor <- oes[O_GROUP == "minor", .(soc_minor = OCC_CODE, minor_title = OCC_TITLE,
                                    prefix = substr(OCC_CODE, 1, 4))]
stopifnot(!anyDuplicated(minor$prefix))  # each 4-character prefix names one minor group
det <- oes[O_GROUP == "detailed", .(occ_code = OCC_CODE, occ_title = OCC_TITLE, w,
                                     prefix = substr(OCC_CODE, 1, 4),
                                     broad = paste0(substr(OCC_CODE, 1, 6), "0"))]
det <- merge(det, minor[, .(prefix, soc_minor)], by = "prefix", all.x = TRUE)
stopifnot(!anyNA(det$soc_minor))
det <- merge(det, soc6[, .(occ_code = soc6, score)], by = "occ_code", all.x = TRUE)

n_matched <- det[!is.na(score), .N]
if (unscored == "broad") {
  bro <- det[!is.na(score), .(score_broad = sum(score * w) / sum(w)), by = broad]
  det <- merge(det, bro, by = "broad", all.x = TRUE)
  det[is.na(score) & !is.na(score_broad), score := score_broad]
  det[, score_broad := NULL]
}

fwrite(det[is.na(score), .(occ_code, occ_title, soc_minor, tot_emp = w)][order(occ_code)],
       file.path(out_dir, "oes_unscored.csv"))

emp_total <- det[, .(emp_total = sum(w, na.rm = TRUE)), by = soc_minor]
expo <- det[!is.na(score) & !is.na(w),
            .(exposure = sum(score * w) / sum(w), n_detailed_scored = .N, emp_scored = sum(w)),
            by = soc_minor]
expo <- merge(merge(minor[, .(soc_minor, minor_title)], expo, by = "soc_minor"),
              emp_total, by = "soc_minor")
setorder(expo, soc_minor)
fwrite(expo, file.path(out_dir, "exposure_minor.csv"))

# Checks (paper line 291: 94 groups; plan counts at the defaults)
cat("settings: RATING =", rating, " SUBCODE =", subcode, " UNSCORED =", unscored, " WEIGHT =", wcol, "\n")
cat("OES minor groups:", nrow(minor), "\n")
cat("Eloundou six-digit codes:", nrow(soc6), "\n")
cat("OES detailed codes:", nrow(det), " matched to a score:", n_matched, "\n")
cat("share of OES detailed employment with a direct score:",
    round(100 * det[occ_code %in% soc6$soc6, sum(w, na.rm = TRUE)] / det[, sum(w, na.rm = TRUE)], 1), "percent\n")
cat("minor groups with a score:", nrow(expo), "\n")
cat("minor groups with no score:", paste(setdiff(minor$soc_minor, expo$soc_minor), collapse = " "), "\n")
cat("scores outside 0 to 1:", expo[exposure < 0 | exposure > 1, .N], "\n")
