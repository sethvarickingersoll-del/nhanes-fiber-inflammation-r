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
# Dietary Fiber Density & Systemic Inflammation (CDC NHANES 2017–2018)

Reproducible biostatistical analyses in R examining associations between energy-adjusted dietary fiber intake (`g/1,000 kcal`) and high-sensitivity C-reactive protein (`hs-CRP`) among U.S. adults, including an interaction test across triglyceride-to-HDL (`TG/HDL`) lipid ratio strata.

![Dietary Fiber Density vs. Systemic Inflammation](fiber_hscrp_nhanes.png)

## Overview & Cohort
* **Data Source:** CDC National Health and Nutrition Examination Survey (NHANES 2017–2018), merging demographics (`DEMO_J`), `hs-CRP` (`HSCRP_J`), triglycerides (`TRIGLY_J`), HDL cholesterol (`HDL_J`), and Day 1 24-hour dietary recall (`DR1TOT_J`) by respondent ID (`SEQN`).
* **Analytic Sample ($n = 1,950$):** Adults aged $\ge 20$ years with complete biomarker and dietary records, plausible caloric intake ($500\text{–}6,000\text{ kcal/day}$), and `hs-CRP` $< 10\text{ mg/L}$ (excluding acute infection spikes).

## Part 1: Dietary Fiber Density & Systemic Inflammation (`analysis.R`)
* **Model:** Multivariable ordinary least squares (OLS) regression of $\log(\text{hs-CRP})$ on dietary fiber density (`g/1,000 kcal`), adjusting for `TG/HDL` ratio, age, and biological sex.
* **Finding:** Median `hs-CRP` trends downward across higher fiber density quartiles (from Q1 to Q4), with an inverse association on log-transformed `hs-CRP` after adjusting for metabolic lipid ratio, age, and sex.

## Part 2: Effect Modification by TG/HDL Strata (`subgroup_analysis.R`)
To test whether the fiber–inflammation relationship differs by metabolic lipid profile, a second model adds an interaction term (`fiber_density * metabolic_flag`, splitting `TG/HDL` at $\ge 3.0$ vs. $< 3.0$) and plots back-transformed marginal predictions (`exp(fit)`) with approximate 95% intervals at median age and reference sex.

![Predicted hs-CRP Across Dietary Fiber Density by TG/HDL Group](fiber_tg_hdl_interaction.png)

## Limitations
* Cross-sectional observational design precludes causal inference, and `TG/HDL >= 3.0` is used as a simplified lipid-ratio grouping rather than a clinical diagnosis.
* Dietary data comes from a single 24-hour recall (`DR1TOT_J`), and estimates reflect unweighted sample records rather than complex survey-weighted national estimates.

## Repository Contents
* `analysis.R` — Quartile summary stats, multivariable log-`hs-CRP` regression, and quartile boxplot (`fiber_hscrp_nhanes.png`).
* `subgroup_analysis.R` — Interaction model across `TG/HDL` strata and back-transformed marginal prediction plot (`fiber_tg_hdl_interaction.png`).
