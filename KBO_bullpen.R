kbo_2025 <- kbo_2025 %>%
  mutate(
    Actual_Win_Pct = W / (W + L),
    Pyth_Win_Pct = (R^k_kbo) / (R^k_kbo + RA^k_kbo),
    Residual = Actual_Win_Pct - Pyth_Win_Pct
  )

residual_model <- lm(Residual ~ Bullpen_ERA, data = kbo_2025)
summary(residual_model)

ggplot(kbo_2025, aes(x = Bullpen_ERA, y = Residual, label = Team)) +
  geom_point(color = "red", size = 3) +
  geom_text(vjust = -1, size = 4, fontface = "bold") +
  geom_smooth(method = "lm", color = "blue", fill = "lightblue", alpha = 0.2) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "darkgray") +
  labs(
    title = "KBO Pythagorean vs Bullpen ERA (2025)",
    x = "구원투수 ERA",
    y = "잔차 (실제 승률 - 기대 승률)"
  ) +
  theme_minimal(base_size = 14)