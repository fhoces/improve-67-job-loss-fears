# Code for "Job Loss Fears in the First Years of Generative Artificial Intelligence"

Hartley, Jolevski, Melo and Moore (first titled "The Labor Market Effects of Generative Artificial Intelligence"), version of October 22, 2026. The authors published no code and no data. This folder holds R code written by the project from the paper for the chain of its main output: Table 1, Panel B, column 1, the effect of predicted generative AI adoption on log job postings (printed -0.130, standard error 0.238, 89 occupation cells, 4,354 observations).

The code has never been run on the authors' survey or on the Lightcast postings. Both are private, and no public dataset can stand in for them. Only the exposure block (01_exposure.R) ran on real data, from public files. Its output is our aggregation, not the authors' exposure score: no printed number checks it.

## Scripts (in code/, run in this order)
- 00_layout.md: the layout of every input file the scripts expect and of every file they write.
- 01_exposure.R: Eloundou et al. (2024) beta scores aggregated to 3-digit SOC minor groups with OES May 2022 employment weights. Ran on the public copies in inputs/; output in out/.
- 02_adoption.R: the survey adoption rate by minor group (share answering Yes to "Do you use generative AI for your job?"), reweighted to November 2024 CPS cells, and the 20-respondent rule.
- 03_predicted.R: the cross-sectional fit of the adoption rate on exposure over the kept groups; fitted values are predicted adoption; slope and intercept in fit.csv.
- 04_postings.R: the monthly postings panel, February 2021 to February 2025, log postings, post from December 2022, zero months.
- 05_did.R: equation 1 with fixest, feols(log_postings ~ dose:post | soc_minor + ym, cluster = ~soc_minor), once with dose = exposure (Panel A) and once with dose = predicted adoption (Panel B). Writes did.csv with fixest's small-sample settings.

Every script takes its folders from environment variables (IN_DIR, DATA_DIR, OUT_DIR); none holds an absolute path. Example, from this folder:

    IN_DIR=inputs OUT_DIR=out Rscript code/01_exposure.R
    DATA_DIR=<folder with survey.csv, occ_map.csv, cps_cells.csv, postings.csv> OUT_DIR=out Rscript code/02_adoption.R
    OUT_DIR=out Rscript code/03_predicted.R
    DATA_DIR=<same folder> OUT_DIR=out Rscript code/04_postings.R
    OUT_DIR=out Rscript code/05_did.R

Software: R 4.4.0, data.table 1.16.4, readxl 1.4.3, fixest 0.14.0.

## Switches
Every step the paper states without all its parameters is a switch (an environment variable). CHOICES.md lists each with its default, the paper line and the alternatives: RATING, SUBCODE, UNSCORED, WEIGHT (01); EMP_SET, SCREENED, WEIGHTS, ATTENTION, MIN_RESP, COUNT_BASE (02); FIT_WEIGHTS (03); ZERO, START, END, POST_FROM (04); REG_WEIGHTS (05).

## Inputs
inputs/ holds copies of two public files filed for other rows, with their sha256 in inputs/SOURCES.txt: the Eloundou et al. occupation file (occ_level.csv) and BLS OES May 2022 national (national_M2022_dl.xlsx). Not here, and needed for scripts 02 to 05: the survey microdata, the authors' map from detailed occupations to SOC minor groups (not printed, paper lines 1577 to 1579), the November 2024 CPS cell table, and the Lightcast postings extract.

## Test
test/ holds a generator of MADE-UP files (make_test_data.R) and a runner (run_test.sh) that runs scripts 02 to 05 on them and checks that the scripts finish, that a group under 20 respondents is dropped, that two zero months are dropped, and that the Panel B coefficient and standard error equal Panel A's divided by the slope of the fit (paper line 210). test/RESULT.txt holds only passed or failed. The made-up outputs are deleted after the run: no number from them is a result.

## Printed targets for a holder of the data
Line numbers are lines of the text of the October 22, 2026 version.
1. 94 minor groups (line 291). OES May 2022 has 94; our exposure block scores 93 (39-7000 has no Eloundou score).
2. Table A.6 at 10 respondents has 93 cells (line 1125); this equals our count of scored groups, which does not prove the authors lost the same group.
3. The slope of the fit behind Panel B is not printed. Panel A over Panel B in Table 1 gives about 0.368 for the 89 cells (coefficients 0.369, 0.368, 0.367; standard errors 0.370, 0.369, 0.368; lines 328 to 341). Table A.6 gives about 0.355 to 0.359 at 10 respondents and 0.398 to 0.403 at 30 (lines 1084 to 1109); Table A.7 (Anthropic score) about 0.325 (lines 1156 to 1169). Figure A.11's 0.60 (line 765) is a fit across broad groups.
4. Observations: 4,354 = 89 x 49 - 7 (line 351); Table A.6 4,550 = 93 x 49 - 7 and 4,207 = 86 x 49 - 7 (lines 1132 to 1133); Table A.8 2,204 = 45 x 49 - 1 (line 1213). Seven cell-months are missing in each sample (switch ZERO).
5. CPS columns (not built here): 5,161 = 89 x 58 - 1 (line 352); 5,393 and 4,987 (lines 1134 to 1135); 2,609 (line 1214). 58 months fit February 2021 to November 2025, not the notes' February 2021 to January 2026.
6. Predicted adoption: the employment-weighted median is 0.33 (Figure A.13 note, line 780).
7. Table A.8: 45 cells from the top and bottom quartiles of exposure (lines 1209, 1219 to 1220).
8. The text's readings: 1.3 percent per ten points and a bound of 5.8 percent for postings (lines 363 to 365): 0.1 x 0.130 = 1.3 percent; 1 - exp(0.1 x (-0.130 - 1.96 x 0.238)) = 5.8 percent. EU 0.34 and EN 0.14 percentage points (lines 318, 380 to 382).
9. Main output: Table 1, Panel B, column 1: -0.130 (0.238), 89 cells, 4,354 observations (lines 336, 339, 347, 351). Proposed match rule: within [-0.1352, -0.1248] (4 percent), rounding to -0.130 with standard error rounding to 0.238, on 89 cells and 4,354 observations.

## Not built
The EU and EN transition columns of Table 1 from public CPS (an optional tier of the plan) were not built.
