# nhanes-fiber-inflammation-r
Epidemiological analysis of dietary fiber density and systemic inflammation (hs-CRP) in CDC NHANES 2017–2018 using R
# Dietary Fiber Density & Systemic Inflammation (CDC NHANES 2017–2018)

An independent epidemiological analysis in R examining whether higher energy-adjusted dietary fiber intake (`g/1,000 kcal`) associates with lower high-sensitivity C-reactive protein (`hs-CRP`) among U.S. adults.

![Dietary Fiber Density vs. Systemic Inflammation](fiber_hscrp_nhanes.png)

## Overview & Methodology
* **Data Source:** CDC National Health and Nutrition Examination Survey (NHANES 2017–2018), merging demographics (`DEMO_J`), inflammatory biomarkers (`HSCRP_J`), blood lipids (`TRIGLY_J`, `HDL_J`), and Day 1 24-hour dietary recall (`DR1TOT_J`) via respondent ID (`SEQN`).
* **Analytic Sample ($n = 1,950$):** Adults aged $\ge 20$ years with complete biomarker and dietary records, plausible caloric intake ($500\text{–}6,000\text{ kcal/day}$), and `hs-CRP` $< 10\text{ mg/L}$ (excluding acute infection spikes).
* **Statistical Modeling:** Multivariable linear regression (`lm`) modeling log-transformed `hs-CRP` as a function of dietary fiber density (`g/1,000 kcal`), adjusting for triglyceride-to-HDL ratio (`TG/HDL`), age, and biological sex.

## Key Takeaways
* Median `hs-CRP` declines monotonically across increasing quartiles of dietary fiber density from **Q1 (~2.1 mg/L)** to **Q4 (~1.55 mg/L)**.
* Energy-adjusted fiber density shows an inverse association with systemic inflammation independent of age, sex, and atherogenic dyslipidemia (`TG/HDL` ratio).

## Limitations
* Cross-sectional observational design precludes causal inference.
* Dietary intake relies on a single 24-hour recall (`DR1TOT_J`), and estimates reflect unweighted sample observations rather than complex survey-weighted national prevalence.

## Repository Contents
* `analysis.R` — Full reproducible R pipeline (`nhanesA`, `tidyverse`, `broom`, `ggplot2`).
* `fiber_hscrp_nhanes.png` — High-resolution visualization of `hs-CRP` across dietary fiber density quartiles.
