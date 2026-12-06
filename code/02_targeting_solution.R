# =============================================================================
# SE375 DOE Project - Script 2: Targeting Solution and Validation
# Team: CDT Emma Esquivel, CDT Ethan Washington
#
# Purpose: Use the full model to predict distance for all 32 factor
#          combinations, choose a setting for the 55 in target, and compare
#          the prediction with the Targeting Day results.
#
# Input:   data/statapult_doe.csv
#          data/targeting_day.csv (optional; see Section 5)
# Output:  figures/targeting_result.png
#
# Requires: tidyverse, here  (install once: install.packages(c("tidyverse", "here")))
# Paths are built with here(), so the script runs from any working directory.
# =============================================================================

library(tidyverse)
library(here)   # builds file paths from the project root

# Tells here() where this script sits inside the project, so paths work
# no matter what the working directory is.
here::i_am("code/02_targeting_solution.R")

dir.create(here("figures"), showWarnings = FALSE)

target <- 55   # target distance (in)


# -----------------------------------------------------------------------------
# 1. Load and code the data
# -----------------------------------------------------------------------------
#   A = Hook Position   (#2 = -1, #4 = +1)
#   B = Stop Angle Pin  (#2 = -1, #5 = +1)
#   C = Tension Pin     (#1 = -1, #3 = +1)
#   D = Arm Angle       (150 = -1, 170 = +1)
#   E = Projectile Type (smooth = -1, hollow = +1)

df <- read_csv(here("data", "statapult_doe.csv"), show_col_types = FALSE) %>%
  mutate(A = ifelse(hook == 4, 1, -1),
         B = ifelse(stop == 5, 1, -1),
         C = ifelse(tension == 3, 1, -1),
         D = ifelse(arm == 170, 1, -1),
         E = ifelse(proj == "hollow", 1, -1))


# -----------------------------------------------------------------------------
# 2. Prediction model
# -----------------------------------------------------------------------------
# The full model is used for prediction: the screening script's partial
# F-test (F(8,16) = 5.25, p = 0.002) showed the smaller terms are jointly
# significant, and dropping them raised the residual SE from 3.9 to 6.0 in.
full  <- lm(distance ~ (A + B + C + D + E)^2, data = df)
sigma <- summary(full)$sigma   # shot-to-shot SD (about 3.9 in)


# -----------------------------------------------------------------------------
# 3. Predict all 32 factor combinations
# -----------------------------------------------------------------------------
# Includes the 16 combinations the half fraction did not run. Those rely on
# the assumption that 3-factor interactions are negligible.
#
# Targeting Day is scored on the AVERAGE of 3 shots, so the interval is for
# a 3-shot mean:  SE = sqrt(sigma^2 / 3 + SE_fit^2)

grid <- expand.grid(A = c(-1, 1), B = c(-1, 1), C = c(-1, 1),
                    D = c(-1, 1), E = c(-1, 1))
pred_out <- predict(full, newdata = grid, se.fit = TRUE)

targets <- grid %>%
  mutate(hook     = ifelse(A == 1, "#4", "#2"),
         stop     = ifelse(B == 1, "#5", "#2"),
         tension  = ifelse(C == 1, "#3", "#1"),
         arm      = ifelse(D == 1, 170, 150),
         proj     = ifelse(E == 1, "hollow", "smooth"),
         tested   = (E == A * B * C * D),               # TRUE = one of our 16 runs
         pred     = pred_out$fit,
         se_mean3 = sqrt(sigma^2 / 3 + pred_out$se.fit^2),
         lower    = pred - qt(0.975, df = full$df.residual) * se_mean3,
         upper    = pred + qt(0.975, df = full$df.residual) * se_mean3,
         miss     = pred - target) %>%
  arrange(abs(miss))

# The 8 settings predicted closest to the target
targets %>%
  select(hook, stop, tension, arm, proj, tested, pred, lower, upper, miss) %>%
  head(8)


# -----------------------------------------------------------------------------
# 4. Selected setting
# -----------------------------------------------------------------------------
# Hook #2, Stop #5, Tension #1, 170 deg, Hollow ball
#   - predicted 56.5 in, only 1.5 in from the target
#   - a tested setting whose replicates agreed (55, 58 in)
#   - the setting predicted at exactly 55 in had replicates of 60 and 50 in
#   - stop #5 makes distance far less sensitive to arm angle error
chosen <- targets %>%
  filter(hook == "#2", stop == "#5", tension == "#1",
         arm == 170, proj == "hollow")

chosen %>% select(hook, stop, tension, arm, proj, pred, lower, upper)

# Replicate shots at the chosen setting
df %>%
  filter(hook == 2, stop == 5, tension == 1, arm == 170, proj == "hollow") %>%
  select(run_order, replicate, distance)


# -----------------------------------------------------------------------------
# 5. Targeting Day validation
# -----------------------------------------------------------------------------
# Confirmed Targeting Day distances: 58, 58, 54 in.
# If data/targeting_day.csv exists, it is used instead.
if (file.exists(here("data", "targeting_day.csv"))) {
  tday <- read_csv(here("data", "targeting_day.csv"), show_col_types = FALSE)
} else {
  tday <- tibble(shot = 1:3, distance = c(58, 58, 54))
}

validation <- tibble(
  predicted   = chosen$pred,
  lower_95    = chosen$lower,
  upper_95    = chosen$upper,
  actual_mean = mean(tday$distance),
  actual_sd   = sd(tday$distance),
  miss_vs_55  = mean(tday$distance) - target,
  inside_PI   = between(mean(tday$distance), chosen$lower, chosen$upper)
)
print(validation)


# -----------------------------------------------------------------------------
# 6. Targeting result plot: predicted vs. actual
# -----------------------------------------------------------------------------
p_target <- ggplot() +
  # Predicted 3-shot average with 95% interval
  geom_errorbar(aes(x = "Predicted", ymin = chosen$lower, ymax = chosen$upper),
                width = 0.15, linewidth = 1, color = "steelblue") +
  geom_point(aes(x = "Predicted", y = chosen$pred),
             size = 4, color = "steelblue") +
  # Targeting Day shots (gray) and their average (red diamond)
  geom_point(data = tday, aes(x = "Targeting Day", y = distance),
             size = 3, color = "gray50") +
  geom_point(aes(x = "Targeting Day", y = mean(tday$distance)),
             size = 4, shape = 18, color = "firebrick") +
  geom_hline(yintercept = target, linetype = "dashed") +
  annotate("text", x = 0.6, y = target + 0.8,
           label = paste0("Target: ", target, " in"), hjust = 0) +
  labs(title = "Targeting Solution: Predicted vs. Actual",
       subtitle = "Hook #2, Stop #5, Tension #1, 170°, Hollow ball",
       x = NULL, y = "Distance (in)") +
  theme_minimal(base_size = 14)

print(p_target)
ggsave(here("figures", "targeting_result.png"), p_target, width = 7, height = 5, dpi = 300)
