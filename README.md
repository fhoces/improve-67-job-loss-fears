# Improvement of "Job Loss Fears in the First Years of Generative Artificial Intelligence" (Hartley, Jolevski, Melo and Moore)

Version of October 22, 2026 (first titled "The Labor Market Effects of Generative Artificial Intelligence").

**What was improved, and how it was checked: see the report, [IMPROVEMENT-REPORT.md](IMPROVEMENT-REPORT.md).**

This repository holds the code of one improvement made by the census of quantitative analyses of AI and the US economy.
It was carried out on 9 December 2026. It holds code, notes and a test generator only, and no data.

## What is original and what is improved

| Folder | What it holds | Who wrote it |
|---|---|---|
| `original/` | A README: the authors published no code or data, and where we looked | (nothing of the authors' to copy) |
| `improved/` | R code for the chain to the paper's main output (Table 1, Panel B, column 1), every unstated choice a switch, and a test on made-up files | the census project |

## How to get the data

- **Exposure scores** (public): Eloundou et al. (2024), `data/occ_level.csv` at https://github.com/openai/GPTs-are-GPTs.
- **Occupation employment** (public): BLS OEWS May 2022, national file, https://www.bls.gov/oes/tables.htm.
- **The authors' survey** of workers on generative AI use and job loss fears (run on a Dynata sample): not public.
  Only the authors hold it.
- **Job postings** by occupation and month: Lightcast, sold by subscription (https://lightcast.io/).
- **CPS cell totals** for the survey weights: IPUMS CPS (https://cps.ipums.org/), free with registration.

Hashes of the copies used are in `improved/SOURCES.txt`. The layout the code expects is in `improved/code/00_layout.md`.

## Running

R 4.4 with data.table, readxl and fixest. From `improved/`:

    IN_DIR=<folder with the two public files> OUT_DIR=out Rscript code/01_exposure.R
    bash test/run_test.sh "$PWD"      # made-up survey and postings, execution test only

With the survey and postings: set `DATA_DIR` and `OUT_DIR` and run `code/02_adoption.R` to `code/05_did.R` in order.
