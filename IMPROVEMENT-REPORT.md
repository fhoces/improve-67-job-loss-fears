# Improvement report: Job Loss Fears in the First Years of Generative Artificial Intelligence

| | |
|---|---|
| Study | Job Loss Fears in the First Years of Generative Artificial Intelligence (first titled "The Labor Market Effects of Generative Artificial Intelligence") |
| Authors | Jonathan S. Hartley, Filip Jolevski, Vitor Melo and Brendan Moore, working paper |
| Version used | Version of October 22, 2026 |
| Census score before | 3 of 7: method described in detail; no code or data published |
| Census score after | 4 of 7: code exists, but the survey and postings are not public, so it cannot be run to the paper's result; mark "our code" |
| Date | 9 December 2026 |
| Done by | Claude Opus 5.5, as the agent that wrote the code and as a second agent that advised it and checked the work, under the census project's improvement protocol |
| Cost | 2.69 dollars at list prices (writing the code and its test 1.92; advice and checks 0.77). Writing the improvement plan cost 4.21 more |

## 1. Summary
The authors published no code or data. This repository adds R code, written from the October 2026 version, for the chain
to the paper's main output: Table 1, Panel B, column 1, the difference-in-differences of log job postings on predicted
AI adoption by occupation group (-0.130, standard error 0.238). The first step, occupation exposure from public files,
runs on the real public data. The later steps need the authors' survey and commercial job postings, so they ran only on
made-up files. The score rises from 3 to 4 of 7.

## 2. What the authors published
The paper, with no data or code statement. Nothing else was found on the authors' pages, OSF, Harvard Dataverse, GitHub
or Zenodo (9 December 2026). Details in `original/README.md`.

## 3. What was improved
- **Exposure** (`improved/code/01_exposure.R`): the Eloundou et al. beta scores aggregated to the 94 three-digit
  occupation groups with May 2022 OEWS employment weights, as the paper describes. Run on the public files.
- **Adoption** (`02_adoption.R`, `03_predicted.R`): the survey's adoption rate by group with CPS cell weights and the
  20-respondent threshold, then the fit of adoption on exposure that gives predicted adoption.
- **Postings and estimate** (`04_postings.R`, `05_did.R`): the monthly postings panel from February 2021 to February 2025,
  treatment from December 2022, and equation 1 with occupation and month effects and errors clustered by group, for
  Panel A (exposure) and Panel B (predicted adoption).
- **Every unstated choice as a switch**, each with its paper line (`improved/CHOICES.md`).

## 4. How it was checked
- The exposure step on the public files: 94 groups in OEWS, as the paper says. 93 of them get a score (one group of
  production occupations has none). The 93 equal the paper's count of cells at its lowest respondent threshold; that is
  a matching count, not proof. Scores all lie between 0 and 1. Rerun by the second agent from a fresh copy of this
  repository: the output file is identical.
- A test on made-up survey and postings files (`improved/test/`): the scripts finish, a group below 20 respondents is
  dropped, zero months are counted as dropped, and Panel B's coefficient and standard error equal Panel A's divided by
  the fit's slope, as they must. A control with the slope changed by 0.01 percent fails that check, so it can fail.
- No check against the paper's main number was possible. `improved/README.md` lists the printed targets for a holder of
  the data.

## 5. What it does not do
- It does not reproduce the paper's results: the survey and postings were not available.
- It does not build the CPS columns of Table 1 (an optional part of the plan that would not change the score).
- The made-up test outputs are not results and are not kept here.

## 6. Choices the paper does not state
All in `improved/CHOICES.md`. The main ones: which Eloundou rating is used (default the model-coded rating, which
covers every occupation; the human rating is the switch), what happens to occupations with no score (dropped from the
weights by default), how survey weights are built from CPS cells, whether months with zero postings are dropped, and
whether the regression is weighted (unweighted by default; the paper weights only the aggregation of scores).

## 7. How to get the data
The two public inputs (Eloundou scores, OEWS May 2022) and where to get the private ones are in the top README, with the
hashes of the copies used in `improved/SOURCES.txt`.

## 8. How to run it
R 4.4 with data.table, readxl and fixest. Commands in the top README.

## 9. Files
- `original/`: a README on what the authors published (no code or data) and where we looked.
- `improved/`: the code, the switches, the test, the code's README (scripts, inputs, printed targets), sources and notes.
