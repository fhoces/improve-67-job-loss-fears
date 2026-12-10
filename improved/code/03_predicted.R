# 03_predicted.R
# Predicted adoption: "the fitted value from a cross-sectional regression of the survey
# adoption rate on the Panel A exposure measure" (paper lines 357 to 359; lines 207 to 210),
# over the minor groups kept by the respondent threshold.
# Code written from the paper by the project; the authors published none.
#
# Inputs (folder OUT_DIR): exposure_minor.csv (01_exposure.R), adoption_minor.csv (02_adoption.R)
# Outputs (folder OUT_DIR): predicted_minor.csv, fit.csv
#
# Switch (environment variable), default in brackets:
#   FIT_WEIGHTS [none]  switch 6f: none (unweighted OLS) or oes (OES May 2022 employment of the group)
#
# Usage: OUT_DIR=<out> Rscript 03_predicted.R

suppressPackageStartupMessages(library(data.table))

env <- function(k, d) { v <- Sys.getenv(k); if (nzchar(v)) v else d }
out_dir     <- env("OUT_DIR", "out")
fit_weights <- env("FIT_WEIGHTS", "none")
stopifnot(fit_weights %in% c("none", "oes"))

expo <- fread(file.path(out_dir, "exposure_minor.csv"))
ad   <- fread(file.path(out_dir, "adoption_minor.csv"))
d <- merge(ad[kept == 1, .(soc_minor, adoption_rate)],
           expo[, .(soc_minor, exposure, emp_total)], by = "soc_minor")
n_noscore <- ad[kept == 1, .N] - nrow(d)
if (n_noscore > 0) cat("kept groups with no exposure score, left out:", n_noscore, "\n")

w <- if (fit_weights == "oes") d$emp_total else rep(1, nrow(d))
fit <- lm(adoption_rate ~ exposure, data = d, weights = w)
d[, predicted_adoption := as.numeric(predict(fit, newdata = d))]

fwrite(d[, .(soc_minor, exposure, adoption_rate, predicted_adoption)][order(soc_minor)],
       file.path(out_dir, "predicted_minor.csv"))
fwrite(data.table(intercept = unname(coef(fit)[1]), slope = unname(coef(fit)[2]),
                  n_cells = nrow(d), weights = fit_weights),
       file.path(out_dir, "fit.csv"))
cat("settings: FIT_WEIGHTS =", fit_weights, "\n")
cat("cells in the fit:", nrow(d), "\n")
