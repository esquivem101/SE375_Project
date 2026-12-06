library(tidyverse)

#Reading in the data
df <- read_csv("data/statapult_doe.csv") %>%
  +     mutate(A = ifelse(hook == 4, 1, -1),
               +            B = ifelse(stop == 5, 1, -1),
               +            C = ifelse(tension == 3, 1, -1),
               +            D = ifelse(arm == 170, 1, -1),
               +            E = ifelse(proj == "hollow", 1, -1))

## summary of data
> stopifnot(all(df$E == df$A * df$B * df$C * df$D))
> run_summary <- df %>%
  +     group_by(hook, stop, tension, arm, proj) %>%
  +     summarise(mean_dist = mean(distance),
                  +               sd_dist   = sd(distance),
                  +               .groups   = "drop") %>%
  +     arrange(mean_dist)
> 
  > print(run_summary, n = 16)

> stopifnot(all(df$E == df$A * df$B * df$C * df$D))
> run_summary <- df %>%
+     group_by(hook, stop, tension, arm, proj) %>%
+     summarise(mean_dist = mean(distance),
+               sd_dist   = sd(distance),
+               .groups   = "drop") %>%
+     arrange(mean_dist)
> 
> print(run_summary, n = 16)



#--- fit the full model
> 
  > full <- lm(distance ~ (A + B + C + D + E)^2, data = df)
> summary(full)

Call:
  lm(formula = distance ~ (A + B + C + D + E)^2, data = df)

#half normal plot
> effects <- 2 * coef(full)[-1]   # drop the intercept
> hn <- tibble(term = names(effects),
               +              abs_effect = abs(effects)) %>%
  +     arrange(abs_effect) %>%
  +     mutate(quantile = qnorm(0.5 + 0.5 * (row_number() - 0.5) / n()))
> 
  > ggplot(hn, aes(x = quantile, y = abs_effect, label = term)) +
  +     geom_point(size = 2) +
  +     geom_text(hjust = -0.2, size = 3.5) +
  +     labs(title = "Half-Normal Plot of Effects",
             +          x = "Half-normal quantile", y = "|Effect| (in)") +
  +     theme_minimal()