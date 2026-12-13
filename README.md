# Dietary Fiber Density & Systemic Inflammation (CDC NHANES 2017–2018)

Reproducible biostatistical analyses in R examining associations between energy-adjusted dietary fiber intake (`g/1,000 kcal`) and high-sensitivity C-reactive protein (`hs-CRP`) among U.S. adults, including an interaction test across triglyceride-to-HDL (`TG/HDL`) lipid ratio strata.

![Dietary Fiber Density vs. Systemic Inflammation](fiber_hscrp_nhanes.png)

## Overview & Cohort
* **Data Source:** CDC National Health and Nutrition Examination Survey (NHANES 2017–2018), merging demographics (`DEMO_J`), `hs-CRP` (`HSCRP_J`), triglycerides (`TRIGLY_J`), HDL cholesterol (`HDL_J`), and Day 1 24-hour dietary recall (`DR1TOT_J`) by respondent ID (`SEQN`).
* **Analytic Sample ($n = 1,950$):** Adults aged $\ge 20$ years with complete biomarker and dietary records, plausible caloric intake ($500\text{–}6,000\text{ kcal/day}$), and `hs-CRP` $< 10\text{ mg/L}$ (excluding acute infection spikes).

## Part 1: Dietary Fiber Density & Systemic Inflammation (`analysis.R`)
* **Model:** Multivariable ordinary least squares (OLS) regression of $\log(\text{hs-CRP})$ on dietary fiber density (`g/1,000 kcal`), adjusting for `TG/HDL` ratio, age, and biological sex ($n = 1,950$).
* **Key Estimate:** Higher dietary fiber density is inversely associated with $\log(\text{hs-CRP})$ ($\beta = -0.0174$, 95% CI: $[-0.0255, -0.00933]$, $p = 2.46 \times 10^{-5}$), alongside positive associations for `TG/HDL` ratio ($\beta = 0.0322$, $p = 4.46 \times 10^{-8}$), age ($\beta = 0.00276$, $p = 0.0182$), and female sex ($\beta = 0.267$ vs. male, $p = 1.59 \times 10^{-10}$).

## Part 2: Effect Modification by TG/HDL Strata (`subgroup_analysis.R`)
To test whether the fiber–inflammation relationship differs by metabolic lipid profile, a second model adds an interaction term (`fiber_density * metabolic_flag`, splitting `TG/HDL` at $\ge 3.0$ vs. $< 3.0$) and plots back-transformed marginal predictions (`exp(fit)`) with approximate 95% intervals at median age and reference sex.
* **Interaction Estimate:** Using `Higher TG/HDL (>=3.0)` as the reference group ($\beta_{\text{fiber}} = -0.00673$, $p = 0.441$), the additional slope in `Lower TG/HDL (<3.0)` is $\beta_{\text{interaction}} = -0.0140$ (95% CI: $[-0.0333, 0.00534]$, $p = 0.156$).

![Predicted hs-CRP Across Dietary Fiber Density by TG/HDL Group](fiber_tg_hdl_interaction.png)

## Limitations
* Cross-sectional observational design precludes causal inference, and `TG/HDL >= 3.0` is used as a simplified lipid-ratio grouping rather than a clinical diagnosis.
* Dietary data comes from a single 24-hour recall (`DR1TOT_J`), and estimates reflect unweighted sample records rather than complex survey-weighted national estimates.

## Repository Contents
* `analysis.R` — Quartile summary stats, multivariable log-`hs-CRP` regression, and quartile boxplot (`fiber_hscrp_nhanes.png`).
* `subgroup_analysis.R` — Interaction model across `TG/HDL` strata and back-transformed marginal prediction plot (`fiber_tg_hdl_interaction.png`).
