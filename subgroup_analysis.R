# Load libraries (assumes nhanesA, tidyverse, broom are already installed)
library(nhanesA)
library(tidyverse)
library(broom)

# 1. Pull NHANES 2017-2018 tables (adding fasting glucose/insulin GLU_J / INS_J if desired)
demo <- nhanes("DEMO_J") %>% select(SEQN, RIAGENDR, RIDAGEYR)
crp  <- nhanes("HSCRP_J") %>% select(SEQN, LBXHSCRP)
trig <- nhanes("TRIGLY_J") %>% select(SEQN, LBXTR)
hdl  <- nhanes("HDL_J") %>% select(SEQN, LBDHDD)
diet <- nhanes("DR1TOT_J") %>% select(SEQN, DR1TKCAL, DR1TFIBE)

# 2. Clean cohort and define binary metabolic risk flag (TG/HDL >= 3.0 as a rough proxy)
df_sub <- demo %>%
  inner_join(crp, by = "SEQN") %>%
  inner_join(trig, by = "SEQN") %>%
  inner_join(hdl, by = "SEQN") %>%
  inner_join(diet, by = "SEQN") %>%
  filter(
    RIDAGEYR >= 20,
    !is.na(LBXHSCRP), !is.na(LBXTR), !is.na(LBDHDD), !is.na(DR1TFIBE),
    DR1TKCAL > 500 & DR1TKCAL < 6000,
    LBXHSCRP < 10
  ) %>%
  mutate(
    sex = factor(RIAGENDR, labels = c("Male", "Female")),
    tg_hdl = LBXTR / LBDHDD,
    metabolic_flag = factor(if_else(tg_hdl >= 3.0, "Higher TG/HDL (>=3.0)", "Lower TG/HDL (<3.0)")),
    fiber_density = (DR1TFIBE / DR1TKCAL) * 1000
  )

# 3. Fit interaction model: does fiber density's slope on log(hs-CRP) differ by TG/HDL risk group?
int_model <- lm(log(LBXHSCRP) ~ fiber_density * metabolic_flag + RIDAGEYR + sex, data = df_sub)
tidy(int_model, conf.int = TRUE)

# 4. Compute fitted values across observed fiber density for a clean interaction plot
grid_df <- expand_grid(
  fiber_density = seq(
    quantile(df_sub$fiber_density, 0.05),
    quantile(df_sub$fiber_density, 0.95),
    length.out = 50
  ),
  metabolic_flag = levels(df_sub$metabolic_flag),
  RIDAGEYR = median(df_sub$RIDAGEYR),
  sex = factor("Female", levels = levels(df_sub$sex))
)

pred_df <- bind_cols(grid_df, predict(int_model, newdata = grid_df, se.fit = TRUE)) %>%
  mutate(
    pred_crp = exp(fit),
    low_crp  = exp(fit - 1.96 * se.fit),
    high_crp = exp(fit + 1.96 * se.fit)
  )

plot_int <- ggplot(pred_df, aes(x = fiber_density, y = pred_crp, color = metabolic_flag, fill = metabolic_flag)) +
  geom_ribbon(aes(ymin = low_crp, ymax = high_crp), alpha = 0.18, color = NA) +
  geom_line(linewidth = 1.1) +
  labs(
    title = "Predicted hs-CRP Across Dietary Fiber Density by TG/HDL Group",
    subtitle = paste0("Adjusted for age and sex at median values (CDC NHANES 2017–2018, n = ", nrow(df_sub), ")"),
    x = "Dietary Fiber Density (g per 1,000 kcal)",
    y = "Predicted hs-CRP (mg/L, back-transformed)",
    color = "Lipid Ratio Group",
    fill = "Lipid Ratio Group",
    caption = "Source: CDC NHANES 2017–2018 | Interaction model in R"
  ) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"))

ggsave("fiber_tg_hdl_interaction.png", plot = plot_int, width = 9, height = 5.5, dpi = 300)
