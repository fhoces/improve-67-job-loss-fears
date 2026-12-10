# 05_did.R
# Equation 1 (paper line 275): y_ot = alpha_o + delta_t + beta (D_o x 1[t >= Dec 2022]) + e_ot,
# occupation and month fixed effects, standard errors clustered by occupation (lines 292 to 293).
# Panel A: D_o = exposure; Panel B: D_o = predicted adoption (lines 313, 357 to 359).
# Code written from the paper by the project; the authors published none.
#
# Inputs (folder OUT_DIR): panel.csv (04_postings.R), predicted_minor.csv (03_predicted.R),
#                          exposure_minor.csv (01_exposure.R, for the weight switch)
# Output (folder OUT_DIR): did.csv (coefficients, standard errors, cells, observations and
#                          the small-sample settings of fixest)
#
# Switch (environment variable), default in brackets:
#   REG_WEIGHTS [none]  switch 6h: none (unweighted) or oes (OES May 2022 employment of the group)
#
# Usage: OUT_DIR=<out> Rscript 05_did.R
# The script prints no coefficient; read did.csv.

suppressPackageStartupMessages({
  library(data.table)
  library(fixest)
})

env <- function(k, d) { v <- Sys.getenv(k); if (nzchar(v)) v else d }
out_dir     <- env("OUT_DIR", "out")
reg_weights <- env("REG_WEIGHTS", "none")
stopifnot(reg_weights %in% c("none", "oes"))

panel <- fread(file.path(out_dir, "panel.csv"), colClasses = list(character = c("soc_minor", "ym")))
pr    <- fread(file.path(out_dir, "predicted_minor.csv"))
expo  <- fread(file.path(out_dir, "exposure_minor.csv"))
d <- merge(panel, pr[, .(soc_minor, exposure, predicted_adoption)], by = "soc_minor")
d <- merge(d, expo[, .(soc_minor, emp_total)], by = "soc_minor")
d[, w := if (reg_weights == "oes") emp_total else 1]

s <- ssc()  # fixest defaults, written to did.csv
flat <- function(x) paste(names(x), vapply(x, function(v) paste(format(v), collapse = "|"), ""),
                          sep = "=", collapse = "; ")

run <- function(dose_var, label) {
  d[, dose := get(dose_var)]
  m <- feols(log_postings ~ dose:post | soc_minor + ym, data = d, weights = ~w,
             cluster = ~soc_minor, ssc = s)
  ct <- coeftable(m)
  data.table(panel = label, dose = dose_var, outcome = "log_postings",
             coef = ct[1, "Estimate"], se = ct[1, "Std. Error"],
             cells = uniqueN(d$soc_minor[obs(m)]), observations = nobs(m),
             reg_weights = reg_weights, vcov = "clustered by soc_minor",
             ssc = flat(s), fixest_version = as.character(packageVersion("fixest")))
}

res <- rbind(run("exposure", "A"), run("predicted_adoption", "B"))
fwrite(res, file.path(out_dir, "did.csv"))
cat("settings: REG_WEIGHTS =", reg_weights, "\n")
cat("did.csv written:", nrow(res), "regressions\n")
