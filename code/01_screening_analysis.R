# =============================================================================
# SE375 DOE Project - Script 1: Screening Analysis
# Team: CDT Emma Esquivel, CDT Ethan Washington
#
# Purpose: Identify which Statapult factors and two-factor interactions
#          significantly affect launch distance.
# Design:  2^(5-1) fractional factorial, generator E = ABCD, 2 replicates
#          (16 treatment combinations x 2 = 32 shots), randomized run order.
#
# Input:   data/statapult_doe.csv
# Output:  figures/half_normal.png
#          figures/main_effects.png
#          figures/interaction_stop_arm.png
#          figures/residuals_run_order.png
#          figures/diagnostics_full.png
#
# Requires: tidyverse, here  (install once: install.packages(c("tidyverse", "here")))
# Paths are built with here(), so the script runs from any working directory.
# =============================================================================

library(tidyverse)
#install.packages("here")
library(here)   # builds file paths from the project root

# Tells here() where this script sits inside the project, so paths work
# no matter what the working directory is.
here::i_am("code/01_screening_analysis.R")

dir.create(here("figures"), showWarnings = FALSE)


# -----------------------------------------------------------------------------
# 1. Load and code the data
# -----------------------------------------------------------------------------
# Factors are coded -1 / +1 so that each effect = 2 x its regression coefficient.
#   A = Hook Position   (#2 = -1, #4 = +1)
#   B = Stop Angle Pin  (#2 = -1, #5 = +1)
#   C = Tension Pin     (#1 = -1, #3 = +1)
#   D = Arm Angle       (150 = -1, 170 = +1)
#   E = Projectile Type (smooth = -1, hollow = +1)

df <- read_csv(here("data", "statapult_doe.csv"), show_col_types = FALSE) %>%
  mutate(
    A = ifelse(hook == 4, 1, -1),
    B = ifelse(stop == 5, 1, -1),
    C = ifelse(tension == 3, 1, -1),
    D = ifelse(arm == 170, 1, -1),
    E = ifelse(proj == "hollow", 1, -1),
    # Labeled versions for plots
    stop_f = factor(stop, levels = c(2, 5),     labels = c("#2", "#5")),
    arm_f  = factor(arm,  levels = c(150, 170), labels = c("150", "170"))
  )


# -----------------------------------------------------------------------------
# 2. Check the data matches the planned design
# -----------------------------------------------------------------------------
stopifnot(nrow(df) == 32)                                # 32 shots
stopifnot(!any(is.na(df$distance)))                      # no missing distances
stopifnot(all(count(df, A, B, C, D, E)$n == 2),          # 16 combos x 2 reps
          nrow(count(df, A, B, C, D, E)) == 16)
stopifnot(all(df$E == df$A * df$B * df$C * df$D))        # generator E = ABCD

cat("Design checks passed: 32 shots, 16 combinations x 2 replicates, E = ABCD.\n")


# -----------------------------------------------------------------------------
# 3. Summary of each treatment combination
# -----------------------------------------------------------------------------
# Mean and standard deviation of the two replicates, sorted by distance.
run_summary <- df %>%
  group_by(hook, stop, tension, arm, proj) %>%
  summarise(mean_dist = mean(distance),
            sd_dist   = sd(distance),
            .groups   = "drop") %>%
  arrange(mean_dist)

print(run_summary, n = 16)


# -----------------------------------------------------------------------------
# 4. Full model: all main effects and two-factor interactions
# -----------------------------------------------------------------------------
# Resolution V: 2FIs are aliased only with 3FIs (assumed negligible).
# 15 terms use all 15 df from the 16 unique runs, so the model is saturated
# and the residual error comes entirely from the replicates.
full <- lm(distance ~ (A + B + C + D + E)^2, data = df)
summary(full)

# Effects table (effect = 2 x coefficient), largest first
effects_tbl <- tibble(term    = names(coef(full))[-1],
                      effect  = 2 * coef(full)[-1],
                      p_value = summary(full)$coefficients[-1, 4]) %>%
  arrange(desc(abs(effect)))
print(effects_tbl, n = 15)


# -----------------------------------------------------------------------------
# 5. Half-normal plot of effects
# -----------------------------------------------------------------------------
# Effects that are noise fall on a line near zero; real effects stand out.
hn <- effects_tbl %>%
  mutate(abs_effect = abs(effect)) %>%
  arrange(abs_effect) %>%
  mutate(quantile = qnorm(0.5 + 0.5 * (row_number() - 0.5) / n()))

p_half_normal <- ggplot(hn, aes(x = quantile, y = abs_effect, label = term)) +
  geom_point(size = 2) +
  geom_text(hjust = -0.2, size = 3.5) +
  labs(title = "Half-Normal Plot of Effects",
       x = "Half-normal quantile", y = "|Effect| (in)") +
  theme_minimal()

print(p_half_normal)
ggsave(here("figures", "half_normal.png"), p_half_normal, width = 8, height = 5, dpi = 300)


# -----------------------------------------------------------------------------
# 6. Main effects plot
# -----------------------------------------------------------------------------
main_eff <- df %>%
  transmute(distance,
            `Hook Position` = ifelse(A == 1, "High (#4)",     "Low (#2)"),
            `Stop Pin`      = ifelse(B == 1, "High (#5)",     "Low (#2)"),
            `Tension Pin`   = ifelse(C == 1, "High (#3)",     "Low (#1)"),
            `Arm Angle`     = ifelse(D == 1, "High (170)",    "Low (150)"),
            `Projectile`    = ifelse(E == 1, "High (hollow)", "Low (smooth)")) %>%
  pivot_longer(-distance, names_to = "factor", values_to = "level") %>%
  mutate(level_num = ifelse(str_starts(level, "Low"), 1, 2)) %>%
  group_by(factor, level, level_num) %>%
  summarise(mean_dist = mean(distance), .groups = "drop")

p_main <- ggplot(main_eff, aes(x = level_num, y = mean_dist, group = factor)) +
  geom_line(linewidth = 1.1, color = "steelblue") +
  geom_point(size = 3, color = "steelblue") +
  geom_text(aes(label = level), vjust = -1, size = 3) +
  geom_hline(yintercept = mean(df$distance), linetype = "dashed", color = "gray50") +
  facet_wrap(~ factor, nrow = 1) +
  scale_x_continuous(limits = c(0.6, 2.4), breaks = NULL) +
  labs(title = "Main Effects on Launch Distance",
       x = NULL, y = "Mean distance (in)") +
  theme_minimal(base_size = 13)

print(p_main)
ggsave(here("figures", "main_effects.png"), p_main, width = 11, height = 4.5, dpi = 300)


# -----------------------------------------------------------------------------
# 7. Stop pin x arm angle interaction plot
# -----------------------------------------------------------------------------
# At stop #2, arm angle changes distance by ~58 in; at stop #5, only ~9.5 in.
bd <- df %>%
  group_by(stop_f, arm_f) %>%
  summarise(mean_dist = mean(distance), .groups = "drop")

p_interaction <- ggplot(bd, aes(x = arm_f, y = mean_dist,
                                color = stop_f, group = stop_f)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 3) +
  geom_hline(yintercept = 55, linetype = "dashed", color = "gray40") +
  annotate("text", x = 1.5, y = 57, label = "Target: 55 in", color = "gray40") +
  labs(title = "Stop Pin x Arm Angle Interaction",
       x = "Arm angle (degrees)", y = "Mean distance (in)",
       color = "Stop pin") +
  theme_minimal(base_size = 14)

print(p_interaction)
ggsave(here("figures", "interaction_stop_arm.png"), p_interaction, width = 8, height = 5, dpi = 300)


# -----------------------------------------------------------------------------
# 8. Reduced model and partial F-test
# -----------------------------------------------------------------------------
# Terms that stood out on the half-normal plot, plus main effects A and B
# for hierarchy (they appear in A:B and B:D).
reduced <- lm(distance ~ A + B + C + D + A:B + B:C + B:D, data = df)
summary(reduced)

# Does dropping the other 8 terms significantly hurt the fit?
# Result: F(8,16) = 5.25, p = 0.002 -> dropped terms are jointly significant,
# so the reduced model is the screening result and the full model is used
# for the targeting prediction (see the targeting script).
anova(reduced, full)


# -----------------------------------------------------------------------------
# 9. Residual diagnostics for the full model
# -----------------------------------------------------------------------------
# Residuals vs. fitted, normal Q-Q, and scale-location. The residuals vs.
# leverage panel is skipped by R because every point has equal leverage (0.5).
par(mfrow = c(2, 2))
plot(full)
par(mfrow = c(1, 1))

png(here("figures", "diagnostics_full.png"), width = 9, height = 7, units = "in", res = 300)
par(mfrow = c(2, 2))
plot(full)
par(mfrow = c(1, 1))
dev.off()

# Residuals vs. run order: checks for drift (e.g., rubber band fatigue)
plot_run_order <- function() {
  plot(df$run_order, resid(full), type = "b",
       xlab = "Run order", ylab = "Residual",
       main = "Residuals vs. Run Order")
  abline(h = 0, lty = 2)
}

plot_run_order()

png(here("figures", "residuals_run_order.png"), width = 8, height = 5, units = "in", res = 300)
plot_run_order()
dev.off()
