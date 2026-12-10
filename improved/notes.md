# Row 67, the chain of the main output (Table 1, Panel B, column 1)

Paper: Hartley, Jolevski, Melo and Moore, "Job Loss Fears in the First Years of Generative Artificial Intelligence", version of October 22, 2026. Line numbers are lines of the text of that version (database/text/67/3.txt in the project).

1. Exposure: Eloundou et al. (2024) beta score, "the capacity of LLMs to reduce the time required to complete a given task by at least 50% while preserving quality" (lines 182 to 185), aggregated to 3-digit SOC, 94 groups (line 291).
2. Weights: the aggregation uses "2022 Occupational Employment Statistics employment weights" (lines 291 to 292; Table 1 notes, "employment-weighted", line 357).
3. Adoption rate: share answering Yes to "Do you use generative AI for your job?" (UseGenAIForJob, lines 161 to 162, 1254 to 1255); demographics of screened-out respondents kept "to produce estimates of AI use by occupation" (lines 166 to 169); reweighting to November 2024 CPS age/sex/education/race cells (footnote 3, lines 224 to 228); attention checks exist (line 171), their use is not stated.
4. 20-respondent rule: "we drop occupations that are not recorded at least 20 times in our eight survey waves", leaving 89 minor groups (lines 300 to 301); 10 and 30 in Table A.6 (line 302, lines 1117 to 1130).
5. Cross-sectional fit: predicted adoption is "the fitted value from a cross-sectional regression of the survey adoption rate on the Panel A exposure measure" (lines 357 to 359; lines 207 to 210); weights not stated, slope not printed; Figure A.11's "Coefficient: 0.60; Intercept: 0.13" (line 765) is a fit across broad groups.
6. Postings panel: Lightcast postings aggregated "to year-month x 3-digit SOC (minor group) occupation cells", February 2021 to February 2025 (lines 248 to 250, 359); outcome log(postings) (line 323).
7. Equation 1: y_ot = alpha_o + delta_t + beta (D_o x 1[t >= Dec 2022]) + e_ot (line 275), D_o exposure (Panel A) or predicted adoption (Panel B) (lines 276, 313); standard errors clustered by occupation (lines 292 to 293, 354 to 355); weights not stated. Target: Panel B column 1, -0.130 (0.238), 89 cells, 4,354 observations (lines 336, 339, 347, 351).
