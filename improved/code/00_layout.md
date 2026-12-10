# Layout of the input files the code expects

None of these files is public. Names are ours except the three survey names printed in the paper (ProbOwnJobLoss, UseGenAIForJob, HrsPerWeekGenAI, paper lines 1253 to 1257). All files are CSV with a header line. A first line starting with "MADE UP" (the test files) is skipped.

## survey.csv (the authors' survey, one line per respondent)
- resp_id: respondent identifier (ours)
- wave: survey wave, integer 1 to 8 (paper lines 139 to 140)
- emp_status: answer to question 9, one of employed_full, employed_part, contractor, self_employed, retired, unemployed, laid_off, none (ours; paper lines 1532 to 1543)
- heard_genai: question 12, Yes or No; No ends the survey (ours; lines 1614 to 1619)
- used_genai: question 13, Yes, No, or empty if ended earlier (ours; lines 1630 to 1633)
- UseGenAIForJob: question 14, Yes, No, or empty if ended earlier (printed name; lines 1254 to 1255, 1634 to 1637)
- detailed_occ: answer to question 94, the detailed occupation label (ours; lines 1606 to 1608)
- age_group: 18-34, 35-44, 45-54, 55+ (ours; footnote 3, line 226)
- sex: Male or Female (ours; line 228)
- educ_group: lt_BA or BA_plus (ours; line 225)
- race_group: White, Black, Hispanic, Other (ours; line 226)
- attention_pass: 1 if the respondent passed the attention check(s), 0 otherwise (ours; line 171)
- ProbOwnJobLoss, HrsPerWeekGenAI: printed names; not read by the scripts of the main chain.

## occ_map.csv (the authors' map, not printed: lines 1577 to 1579)
- detailed_occ: the label as in survey.csv
- soc_minor: 3-digit SOC 2018 minor group, format "15-1200"

## cps_cells.csv (November 2024 CPS cell table, footnote 3, lines 224 to 228)
- age_group, sex, educ_group, race_group: as in survey.csv
- cps_weight: sum of wtfinl over employed respondents in the cell

## postings.csv (the Lightcast extract, lines 248 to 250)
- soc_minor: 3-digit SOC minor group, format "15-1200"
- ym: year-month, format "2021-02"
- postings: count of postings (integer, 0 allowed)

## Files written by the scripts (all ours)
- exposure_minor.csv: soc_minor, minor_title, exposure, n_detailed_scored, emp_scored, emp_total (01_exposure.R)
- oes_unscored.csv: OES detailed codes with no score: occ_code, occ_title, soc_minor, tot_emp (01_exposure.R)
- adoption_minor.csv: soc_minor, respondents, adoption_rate, kept (02_adoption.R)
- predicted_minor.csv: soc_minor, exposure, adoption_rate, predicted_adoption (03_predicted.R)
- fit.csv: intercept, slope, n_cells, weights (03_predicted.R)
- panel.csv: soc_minor, ym, postings, log_postings, post (04_postings.R)
- panel_dropped.csv: soc_minor, ym, postings, reason (04_postings.R)
- did.csv: panel, dose, coef, se, cells, observations, and the standard-error settings (05_did.R)
