# make_test_data.R
# Writes MADE-UP input files, for execution checks only. Nothing here is data.
# Six real minor-group codes are taken from exposure_minor.csv so the scripts can join;
# every respondent, answer, weight and posting count is invented.
#
# Usage: EXPO=<path to exposure_minor.csv> TEST_DIR=<folder> Rscript make_test_data.R

suppressPackageStartupMessages(library(data.table))
set.seed(20261209)
expo_file <- Sys.getenv("EXPO")
test_dir  <- Sys.getenv("TEST_DIR")
data_dir  <- file.path(test_dir, "data")
dir.create(data_dir, showWarnings = FALSE, recursive = TRUE)
mark <- "MADE UP, FOR EXECUTION ONLY"
write_marked <- function(d, f) {
  writeLines(mark, f)
  fwrite(d, f, append = TRUE, col.names = TRUE)
}

expo <- fread(expo_file)
setorder(expo, exposure)
groups <- expo$soc_minor[round(seq(1, nrow(expo), length.out = 6))]
small  <- groups[3]  # the group given fewer than 20 respondents

# Occupation map: 15 detailed labels onto the 6 groups
occ <- data.table(detailed_occ = sprintf("Made-up occupation %02d", 1:15),
                  soc_minor = rep(groups, times = c(3, 3, 1, 3, 3, 2)))
write_marked(occ, file.path(data_dir, "occ_map.csv"))

# Survey: 600 respondents, 8 waves
n <- 600
occ_small <- occ[soc_minor == small, detailed_occ]
occ_other <- occ[soc_minor != small, detailed_occ]
det <- c(rep(occ_small, 12), sample(occ_other, n - 12, replace = TRUE))
sv <- data.table(resp_id = sprintf("r%04d", 1:n), wave = sample(1:8, n, replace = TRUE),
                 detailed_occ = det)
sv[, emp_status := ifelse(detailed_occ %in% occ_small, "employed_full",
                          sample(c("employed_full", "employed_part", "contractor", "self_employed",
                                   "retired", "unemployed"), .N, replace = TRUE,
                                 prob = c(.5, .15, .08, .1, .1, .07)))]
sv[, attention_pass := ifelse(detailed_occ %in% occ_small, "1", sample(c("1", "0"), .N, TRUE, c(.95, .05)))]
sv <- merge(sv, occ, by = "detailed_occ")
sv <- merge(sv, expo[, .(soc_minor, exposure)], by = "soc_minor")
u <- runif(n)
sv[, heard_genai := ifelse(u < 0.05, "No", "Yes")]
sv[, used_genai := ifelse(heard_genai == "No", "", ifelse(u < 0.15, "No", "Yes"))]
sv[, UseGenAIForJob := ifelse(used_genai != "Yes", "",
                              ifelse(runif(.N) < 0.1 + exposure, "Yes", "No"))]
sv[, age_group := sample(c("18-34", "35-44", "45-54", "55+"), .N, TRUE)]
sv[, sex := sample(c("Male", "Female"), .N, TRUE)]
sv[, educ_group := sample(c("lt_BA", "BA_plus"), .N, TRUE)]
sv[, race_group := sample(c("White", "Black", "Hispanic", "Other"), .N, TRUE)]
sv[, ProbOwnJobLoss := ""]
sv[, HrsPerWeekGenAI := ""]
sv <- sv[, .(resp_id, wave, emp_status, heard_genai, used_genai, UseGenAIForJob, detailed_occ,
             age_group, sex, educ_group, race_group, attention_pass, ProbOwnJobLoss, HrsPerWeekGenAI)]
write_marked(sv[order(resp_id)], file.path(data_dir, "survey.csv"))

# CPS cell table: every cell, invented totals
cps <- CJ(age_group = c("18-34", "35-44", "45-54", "55+"), sex = c("Male", "Female"),
          educ_group = c("lt_BA", "BA_plus"), race_group = c("White", "Black", "Hispanic", "Other"))
cps[, cps_weight := round(runif(.N, 2e5, 4e6))]
write_marked(cps, file.path(data_dir, "cps_cells.csv"))

# Postings: 6 groups x 49 months, two zero months in kept groups
months <- format(seq(as.Date("2021-02-01"), as.Date("2025-02-01"), by = "month"), "%Y-%m")
po <- CJ(soc_minor = groups, ym = months)
po[, postings := rpois(.N, 800)]
po[soc_minor == groups[1] & ym == "2021-07", postings := 0]
po[soc_minor == groups[5] & ym == "2023-03", postings := 0]
write_marked(po, file.path(data_dir, "postings.csv"))

writeLines(c(paste("small_group", small), paste("zero_cells", paste0(groups[1], "@2021-07"), paste0(groups[5], "@2023-03"))),
           file.path(test_dir, "design.txt"))
