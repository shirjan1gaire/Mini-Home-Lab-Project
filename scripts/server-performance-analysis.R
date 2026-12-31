library(tidyverse)
library(patchwork)

# Select health_log.csv when prompted.
server_data <- read_csv(file.choose(), show_col_types = FALSE) %>%
  arrange(timestamp)

dashboard_theme <- theme_minimal(base_size = 12) +
  theme(
    plot.background = element_rect(fill = "white", color = NA),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_line(color = "#E5EAF0"),
    plot.title = element_text(face = "bold", color = "#142C47", size = 16),
    plot.subtitle = element_text(color = "#64748B", size = 11),
    axis.text = element_text(color = "#475569"),
    plot.margin = margin(20, 20, 20, 20)
  )

cpu_plot <- ggplot(
  server_data, aes(timestamp, cpu_percent)
) +
  geom_area(fill = "#DBEAFE", alpha = 0.8) +
  geom_line(color = "#185AC8", linewidth = 1.2) +
  geom_point(color = "#185AC8", size = 2) +
  scale_x_datetime(date_labels = "%H:%M", timezone = "UTC") +
  labs(
    title = "CPU Utilization",
    subtitle = sprintf(
      "Average %.2f%%  |  Peak %.1f%%",
      mean(server_data$cpu_percent),
      max(server_data$cpu_percent)
    ),
    x = "Time (UTC)",
    y = "CPU (%)"
  ) +
  dashboard_theme

memory_plot <- ggplot(
  server_data, aes(timestamp, memory_percent)
) +
  geom_line(color = "#7C3AED", linewidth = 1.2) +
  geom_point(color = "#7C3AED", size = 2) +
  scale_x_datetime(date_labels = "%H:%M", timezone = "UTC") +
  labs(
    title = "Memory Utilization",
    subtitle = sprintf(
      "Average %.2f%%  |  Peak %.1f%%",
      mean(server_data$memory_percent),
      max(server_data$memory_percent)
    ),
    x = "Time (UTC)",
    y = "Memory (%)"
  ) +
  dashboard_theme

disk_plot <- ggplot(
  server_data, aes(timestamp, disk_percent)
) +
  geom_area(fill = "#CCFBF1", alpha = 0.8) +
  geom_line(color = "#0F766E", linewidth = 1.2) +
  geom_hline(
    yintercept = 80,
    color = "#DC2626",
    linetype = "dashed"
  ) +
  scale_y_continuous(limits = c(0, 100)) +
  scale_x_datetime(date_labels = "%H:%M", timezone = "UTC") +
  labs(
    title = "Disk Utilization",
    subtitle = sprintf(
      "Current %.1f%%  |  Warning threshold 80%%",
      last(server_data$disk_percent)
    ),
    x = "Time (UTC)",
    y = "Root filesystem (%)"
  ) +
  dashboard_theme

# Each check is a snapshot of the systemd unit.
service_data <- server_data %>%
  pivot_longer(
    cols = c(nginx, ssh, samba, glances),
    names_to = "service",
    values_to = "status"
  ) %>%
  group_by(service) %>%
  summarise(
    availability = mean(status == "active") * 100
  ) %>%
  mutate(service = toupper(service))

service_plot <- ggplot(
  service_data, aes(service, availability)
) +
  geom_col(fill = "#059669", width = 0.6) +
  geom_text(
    aes(label = sprintf("%.1f%%", availability)),
    vjust = -0.5,
    fontface = "bold",
    color = "#065F46"
  ) +
  scale_y_continuous(
    limits = c(0, 110),
    breaks = seq(0, 100, 25)
  ) +
  labs(
    title = "Service Availability",
    subtitle = "Percentage of checks reporting active",
    x = NULL,
    y = "Observed availability (%)"
  ) +
  dashboard_theme

dashboard <- (
  (cpu_plot | memory_plot) /
    (disk_plot | service_plot)
) +
  plot_annotation(
    title = "Data Center Home Lab",
    subtitle = paste(
      "Server Performance Dashboard  |  LAB-SRV-01  |",
      nrow(server_data), "observations"
    ),
    caption = paste(
      "Shirjan Gaire  |  Python + Cron + R  |",
      "5-minute scheduled monitoring"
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

print(dashboard)

output_dir <- if (dir.exists("~/Downloads")) "~/Downloads" else getwd()

ggsave(
  filename = file.path(output_dir, "server-performance-dashboard.png"),
  plot = dashboard,
  width = 16,
  height = 10,
  dpi = 300,
  bg = "#DEE1E5"
)
