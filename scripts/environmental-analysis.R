library(tidyverse)
library(patchwork)

# Select environmental_log.csv when prompted.
env_data <- read_csv(file.choose(), show_col_types = FALSE) %>%
  arrange(timestamp) %>%
  mutate(
    status = factor(
      status,
      levels = c("NORMAL", "WARNING", "CRITICAL")
    )
  )

alert_colors <- c(
  "NORMAL" = "#059669",
  "WARNING" = "#D97706",
  "CRITICAL" = "#DC2626"
)

dashboard_theme <- theme_minimal(base_size = 12) +
  theme(
    plot.background = element_rect(fill = "white", color = NA),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_line(color = "#E5EAF0"),
    plot.title = element_text(
      face = "bold",
      color = "#142C47",
      size = 16
    ),
    plot.subtitle = element_text(
      color = "#64748B",
      size = 11
    ),
    axis.text = element_text(color = "#475569"),
    plot.margin = margin(20, 20, 20, 20)
  )

temp_plot <- ggplot(
  env_data, aes(timestamp, temperature_c)
) +
  geom_hline(
    yintercept = 27,
    color = "#D97706",
    linetype = "dashed",
    linewidth = 0.8
  ) +
  geom_hline(
    yintercept = 30,
    color = "#DC2626",
    linetype = "dashed",
    linewidth = 0.8
  ) +
  geom_line(
    color = "#185AC8",
    linewidth = 1
  ) +
  scale_x_datetime(
    date_labels = "%H:%M",
    date_breaks = "4 hours",
    timezone = "UTC"
  ) +
  labs(
    title = "Temperature Monitoring",
    subtitle = sprintf(
      "Average %.1f°C  |  Peak %.1f°C  |  Warning 27°C  |  Critical 30°C",
      mean(env_data$temperature_c),
      max(env_data$temperature_c)
    ),
    x = "Time (UTC)",
    y = "Temperature (°C)"
  ) +
  dashboard_theme

humidity_plot <- ggplot(
  env_data, aes(timestamp, humidity_percent)
) +
  geom_hline(
    yintercept = 60,
    color = "#D97706",
    linetype = "dashed",
    linewidth = 0.8
  ) +
  geom_hline(
    yintercept = 70,
    color = "#DC2626",
    linetype = "dashed",
    linewidth = 0.8
  ) +
  geom_line(
    color = "#7C3AED",
    linewidth = 1
  ) +
  scale_x_datetime(
    date_labels = "%H:%M",
    date_breaks = "4 hours",
    timezone = "UTC"
  ) +
  labs(
    title = "Humidity Monitoring",
    subtitle = sprintf(
      "Average %.1f%%  |  Peak %.1f%%  |  Warning 60%%  |  Critical 70%%",
      mean(env_data$humidity_percent),
      max(env_data$humidity_percent)
    ),
    x = "Time (UTC)",
    y = "Relative Humidity (%)"
  ) +
  dashboard_theme

alert_summary <- env_data %>%
  count(status, .drop = FALSE) %>%
  mutate(
    percentage = n / sum(n) * 100
  )

alert_plot <- ggplot(
  alert_summary,
  aes(status, n, fill = status)
) +
  geom_col(width = 0.6) +
  geom_text(
    aes(label = sprintf("%d (%.1f%%)", n, percentage)),
    vjust = -0.5,
    fontface = "bold",
    color = "#142C47",
    size = 4
  ) +
  scale_fill_manual(values = alert_colors) +
  scale_y_continuous(
    expand = expansion(mult = c(0, 0.15))
  ) +
  labs(
    title = "Alert Distribution",
    subtitle = "Observations classified by severity",
    x = NULL,
    y = "Number of observations"
  ) +
  dashboard_theme +
  theme(legend.position = "none")

timeline_plot <- ggplot(
  env_data,
  aes(timestamp, status, color = status)
) +
  geom_point(size = 3, alpha = 0.9) +
  scale_color_manual(values = alert_colors) +
  scale_y_discrete(
    limits = c("NORMAL", "WARNING", "CRITICAL")
  ) +
  scale_x_datetime(
    date_labels = "%H:%M",
    date_breaks = "4 hours",
    timezone = "UTC"
  ) +
  labs(
    title = "Environmental Status",
    subtitle = "Cooling failure and humidity event detection",
    x = "Time (UTC)",
    y = NULL
  ) +
  dashboard_theme +
  theme(legend.position = "none")

environmental_dashboard <- (
  (temp_plot | humidity_plot) /
    (alert_plot | timeline_plot)
) +
  plot_annotation(
    title = "Data Center Home Lab",
    subtitle = paste(
      "Environmental Monitoring Dashboard  |",
      "24-Hour Simulation  |",
      nrow(env_data), "observations"
    ),
    caption = paste(
      "Shirjan Gaire  |  Python + R  |",
      "Simulated sensor data  |  5-minute intervals"
    ),
    theme = theme(
      plot.background = element_rect(fill = "#DEE1E5", color = NA),
      plot.title = element_text(
        size = 26,
        face = "bold",
        color = "#142C47"
      ),
      plot.subtitle = element_text(
        size = 14,
        color = "#475569",
        margin = margin(b = 15)
      ),
      plot.caption = element_text(
        size = 11,
        color = "#475569"
      ),
      plot.margin = margin(25, 25, 25, 25)
    )
  )

print(environmental_dashboard)

output_dir <- if (dir.exists("~/Downloads")) "~/Downloads" else getwd()

ggsave(
  filename = file.path(output_dir, "environmental-monitoring-dashboard.png"),
  plot = environmental_dashboard,
  width = 16,
  height = 10,
  dpi = 300,
  bg = "#DEE1E5"
)
