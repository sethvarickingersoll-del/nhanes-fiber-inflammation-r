# 1. Install required packages (only needed the very first time)
#install.packages(c("nhanesA", "tidyverse", "broom"))

# 2. Load libraries
library(nhanesA)
library(tidyverse)
library(broom)

# 3. Pull CDC NHANES 2017–2018 tables directly from CDC servers
demo <- nhanes("DEMO_J") %>% select(SEQN, RIAGENDR, RIDAGEYR, INDFMPIR)
crp  <- nhanes("HSCRP_J") %>% select(SEQN, LBXHSCRP)          # High-sensitivity CRP (mg/L)
trig <- nhanes("TRIGLY_J") %>% select(SEQN, LBXTR, LBDLDL)    # Triglycerides & LDL (mg/dL)
hdl  <- nhanes("HDL_J") %>% select(SEQN, LBDHDD)              # HDL Cholesterol (mg/dL)
diet <- nhanes("DR1TOT_J") %>% select(SEQN, DR1TKCAL, DR1TFIBE, DR1TSUGR)

# 4. Merge by respondent ID (SEQN) and apply epidemiological inclusion criteria
df <- demo %>%
  inner_join(crp, by = "SEQN") %>%
  inner_join(trig, by = "SEQN") %>%
  inner_join(hdl, by = "SEQN") %>%
  inner_join(diet, by = "SEQN") %>%
  filter(
    RIDAGEYR >= 20,                  # Adults aged 20+
    !is.na(LBXHSCRP),
    !is.na(LBXTR),
    !is.na(LBDHDD),
    !is.na(DR1TFIBE),
    DR1TKCAL > 500 & DR1TKCAL < 6000,# Exclude implausible 24-hr recall calories
    LBXHSCRP < 10                    # Exclude acute infection spikes (>10 mg/L)
  ) %>%
  mutate(
    sex = factor(RIAGENDR, labels = c("Male", "Female")),
    tg_hdl_ratio = LBXTR / LBDHDD,
    fiber_density = (DR1TFIBE / DR1TKCAL) * 1000,
    fiber_quartile = ntile(fiber_density, 4) %>%
      factor(labels = c("Q1\n(Lowest)", "Q2", "Q3", "Q4\n(Highest)"))
  )

# 5. Print sample size & summary stats to include in your write-up
cat("Final analytic sample size n =", nrow(df), "\n")
df %>%
  group_by(fiber_quartile) %>%
  summarise(
    n = n(),
    median_fiber_g = median(DR1TFIBE),
    median_hscrp = median(LBXHSCRP),
    median_tg_hdl = median(tg_hdl_ratio)
  ) %>%
  print()

# 6. Run multivariable linear regression on log-transformed hs-CRP
model <- lm(log(LBXHSCRP) ~ fiber_density + tg_hdl_ratio + RIDAGEYR + sex, data = df)
results <- tidy(model, conf.int = TRUE)
print(results)

# 7. Generate publication-style figure
plot_hscrp <- ggplot(df, aes(x = fiber_quartile, y = LBXHSCRP, fill = fiber_quartile)) +
  geom_boxplot(outlier.shape = NA, alpha = 0.85, width = 0.48, color = "#1e293b") +
  coord_cartesian(ylim = c(0, 6)) +
  scale_fill_manual(values = c("#cbd5e1", "#93c5fd", "#3b82f6", "#1d4ed8")) +
  labs(
    title = "Higher Dietary Fiber Density Associates with Lower Systemic Inflammation",
    subtitle = paste0("CDC NHANES 2017–2018 Adult Cohort (n = ", nrow(df), "; excluding hs-CRP > 10 mg/L)"),
    x = "Dietary Fiber Intake Quartile (grams per 1,000 kcal)",
    y = "High-Sensitivity C-Reactive Protein (mg/L)",
    caption = "Source: CDC NHANES (DEMO_J, HSCRP_J, TRIGLY_J, HDL_J, DR1TOT_J) | Analysis in R"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    legend.position = "none",
    plot.title = element_text(face = "bold", size = 14, color = "#0f172a"),
    plot.subtitle = element_text(size = 11, color = "#475569"),
    panel.grid.minor = element_blank()
  )

# 8. Save high-resolution PNG for LinkedIn & GitHub
ggsave("fiber_hscrp_nhanes.png", plot = plot_hscrp, width = 9, height = 5.5, dpi = 300)

