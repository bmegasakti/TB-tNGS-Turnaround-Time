############################################################
# Project: TB-tNGS Operational Analysis
# Script: 04_Workflow_Boxplots_DiagnosticYield1_NoOutliers.R
#
# Purpose:
# - Include diagnostic_yield = 1 only
# - Hide outlier points for clarity
# - Use y-axis ticks at 0, 120, 240, 360, 480
# - Preserve spacing inside panel borders
# - Remove all gridlines
############################################################

############################################################
# 1. Load libraries
############################################################

# Run once if needed:
# install.packages(c("ggplot2", "dplyr", "tidyr", "patchwork"))

library(ggplot2)
library(dplyr)
library(tidyr)
library(patchwork)

############################################################
# 2. Set working directory and output folder
############################################################

wd <- paste0(
  "/Users/BM_MacBookAir/Library/CloudStorage/",
  "GoogleDrive-bmegasakti@berkeley.edu/My Drive/",
  "202506 Work - BGSI Analisis Interim/",
  "2026_10_20-ManuscriptRevision/data"
)

setwd(wd)

output_dir <- file.path(wd, "figures")

dir.create(
  output_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

############################################################
# 3. Load semicolon-separated dataset
############################################################

input_file <- file.path(wd, "AnalysisFigure3_TAT.csv")

if (!file.exists(input_file)) {
  stop("Dataset not found: ", input_file)
}

df <- read.table(
  file = input_file,
  header = TRUE,
  sep = ";",
  dec = ".",
  quote = "\"",
  comment.char = "",
  check.names = FALSE,
  stringsAsFactors = FALSE,
  fileEncoding = "UTF-8-BOM",
  na.strings = c(
    "", "NA", "N/A", "NaN",
    "#VALUE!", "#N/A", "#REF!", "#DIV/0!",
    "not_performed"
  )
)

############################################################
# 4. Check required columns
############################################################

workflow_columns <- c(
  "pDST-a",
  "pDST-b",
  "pDST-c",
  "tNGS-a",
  "tNGS-b",
  "tNGS-c",
  "tNGS-d",
  "Overall_tNGS",
  "Overall_pDST"
)

required_columns <- c(
  "diagnostic_yield",
  workflow_columns
)

missing_columns <- setdiff(required_columns, names(df))

if (length(missing_columns) > 0) {
  stop(
    "Required columns are missing: ",
    paste(missing_columns, collapse = ", ")
  )
}

############################################################
# 5. Keep diagnostic_yield = 1 ONLY
############################################################

n_before <- nrow(df)

df <- df %>%
  filter(
    trimws(as.character(diagnostic_yield)) == "1"
  )

message(
  "Included ", nrow(df), " of ", n_before,
  " rows: diagnostic_yield = 1 only."
)

if (nrow(df) == 0) {
  stop("No rows have diagnostic_yield = 1.")
}

############################################################
# 6. Convert TAT columns to numeric
############################################################

convert_tat <- function(x, column_name) {
  original <- trimws(as.character(x))
  numeric_values <- suppressWarnings(as.numeric(original))

  unexpected <- !is.na(x) &
    nzchar(original) &
    is.na(numeric_values)

  if (any(unexpected)) {
    stop(
      "Unexpected nonnumeric entries in ",
      column_name, ": ",
      paste(unique(original[unexpected]), collapse = ", ")
    )
  }

  numeric_values
}

for (column_name in workflow_columns) {
  df[[column_name]] <- convert_tat(
    df[[column_name]],
    column_name
  )
}

############################################################
# 7. Reshape and clean data
############################################################

# Missing, nonfinite, and negative values are excluded
# separately for each workflow step.
# Statistical outliers remain in boxplot calculations.

data_long <- df %>%
  select(all_of(workflow_columns)) %>%
  pivot_longer(
    cols = everything(),
    names_to = "Workflow",
    values_to = "Days"
  ) %>%
  filter(
    is.finite(Days),
    Days >= 0
  ) %>%
  mutate(
    Workflow = factor(
      Workflow,
      levels = workflow_columns
    )
  )

if (nrow(data_long) == 0) {
  stop("No valid nonnegative TAT values remain.")
}

############################################################
# 8. Print and save descriptive summary
############################################################

tat_summary <- data_long %>%
  group_by(Workflow) %>%
  summarise(
    N = n(),
    Median = median(Days),
    Q1 = quantile(Days, 0.25, names = FALSE),
    Q3 = quantile(Days, 0.75, names = FALSE),
    Minimum = min(Days),
    Maximum = max(Days),
    .groups = "drop"
  )

print(tat_summary)

write.csv(
  tat_summary,
  file.path(
    output_dir,
    "Figure3_TAT_DiagnosticYield1_Summary.csv"
  ),
  row.names = FALSE
)

############################################################
# 9. Split panel datasets
############################################################

data_pDST <- data_long %>%
  filter(
    Workflow %in% c(
      "pDST-a", "pDST-b", "pDST-c"
    )
  )

data_tNGS <- data_long %>%
  filter(
    Workflow %in% c(
      "tNGS-a", "tNGS-b", "tNGS-c", "tNGS-d"
    )
  )

data_overall <- data_long %>%
  filter(
    Workflow %in% c(
      "Overall_tNGS", "Overall_pDST"
    )
  )

############################################################
# 10. Publication theme — no gridlines
############################################################

my_theme <- theme_light(base_size = 9) +
  theme(
    panel.background = element_rect(
      fill = "white",
      colour = NA
    ),
    plot.background = element_rect(
      fill = "white",
      colour = NA
    ),

    # Remove all major and minor gridlines.
    panel.grid = element_blank(),

    panel.border = element_rect(
      colour = "black",
      fill = NA,
      linewidth = 0.5
    ),
    plot.title = element_text(
      size = 10,
      face = "bold",
      hjust = 0.5
    ),
    axis.title = element_text(
      size = 8
    ),
    axis.text = element_text(
      size = 8,
      colour = "black"
    ),
    axis.ticks = element_line(
      colour = "black"
    ),
    legend.position = "none",
    plot.margin = margin(10, 10, 10, 10)
  )

############################################################
# 11. Panel plotting function
############################################################

make_panel <- function(
    data,
    workflow_order,
    fill_colour,
    panel_title
) {
  ggplot(
    data,
    aes(
      x = Workflow,
      y = Days
    )
  ) +
    geom_boxplot(
      fill = fill_colour,
      colour = "black",
      linewidth = 0.5,
      width = 0.65,
      coef = 1.5,
      outlier.shape = NA
    ) +
    scale_x_discrete(
      limits = workflow_order,
      labels = function(x) {
        x[x == "Overall_tNGS"] <- "Overall\ntNGS"
        x[x == "Overall_pDST"] <- "Overall\npDST"
        x
      },
      drop = FALSE,

      # Preserve the original horizontal spacing.
      expand = expansion(add = 0.6)
    ) +
    scale_y_continuous(
      breaks = c(0, 120, 240, 360, 480),
      minor_breaks = NULL,

      # Preserve padding above and below the plotted range.
      expand = expansion(mult = c(0.05, 0.05))
    ) +
    coord_cartesian(
      ylim = c(0, 480),
      expand = TRUE
    ) +
    labs(
      title = panel_title,
      x = NULL,
      y = "TAT (days)"
    ) +
    my_theme
}

############################################################
# 12. Create panels
############################################################

p1 <- make_panel(
  data = data_pDST,
  workflow_order = c(
    "pDST-a", "pDST-b", "pDST-c"
  ),
  fill_colour = "#207694",
  panel_title = "A. Specimen transport within the pDST network"
)

p2 <- make_panel(
  data = data_tNGS,
  workflow_order = c(
    "tNGS-a", "tNGS-b", "tNGS-c", "tNGS-d"
  ),
  fill_colour = "#FC8301",
  panel_title = "B. Processing at the tNGS laboratory"
)

p3 <- make_panel(
  data = data_overall,
  workflow_order = c(
    "Overall_tNGS", "Overall_pDST"
  ),
  fill_colour = "#4E9F3D",
  panel_title = "C. End-to-end turnaround time"
)

############################################################
# 13. Combine and display
############################################################

p_final <- (p1 | p2 | p3) +
  plot_layout(
    widths = c(1, 1, 1)
  ) +
  plot_annotation(
    subtitle = paste0(
      "Diagnostic yield = 1 only; outlier points hidden",
      " (", format(nrow(df), big.mark = ","), " rows)"
    ),
    theme = theme(
      plot.subtitle = element_text(
        size = 10,
        hjust = 0.5
      )
    )
  )

print(p_final)

############################################################
# 14. Save PNG and PDF
############################################################

ggsave(
  filename = file.path(
    output_dir,
    "Figure3_TAT_DiagnosticYield1_NoOutliers_NoGrid_480.png"
  ),
  plot = p_final,
  width = 17,
  height = 5.5,
  units = "in",
  dpi = 600,
  bg = "white"
)

ggsave(
  filename = file.path(
    output_dir,
    "Figure3_TAT_DiagnosticYield1_NoOutliers_NoGrid_480.pdf"
  ),
  plot = p_final,
  width = 17,
  height = 5.5,
  units = "in",
  bg = "white"
)

message(
  "Figures and summary saved to: ",
  output_dir
)

############################################################
# End of script
############################################################
