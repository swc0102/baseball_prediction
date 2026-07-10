library(Lahman)
library(tidyverse)

mlb_data <- Teams %>%
  filter(yearID >= 2000 & yearID <= 2022 & yearID != 2020) %>%
  select(yearID, teamID, W, L, R, RA)

head(mlb_data)

mlb_data <- mlb_data %>%
  mutate(
    X = log(R/RA),
    Y = log(W/L)
  )

model <- lm(Y ~ X - 1, data = mlb_data)

summary(model)

ggplot(mlb_data, aes(x = X, y = Y)) +
  geom_point(alpha = 0.5, color = "darkgray") +
  geom_smooth(method = "lm", formula = y ~ x - 1, color = "blue", fill = "lightblue") +
  labs(
    title = "MLB Pythagorean Exponent (k) Derivation (2000-2022)",
    subtitle = paste("Estimated k = ", round(coef(model)[1], 3)),
    x = "ln(Runs Scored / Runs Allowed)",
    y = "ln(Wins / Losses)"
  ) +
  theme_minimal(base_size = 14)