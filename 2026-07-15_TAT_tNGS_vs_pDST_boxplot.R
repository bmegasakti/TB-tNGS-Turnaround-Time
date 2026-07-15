############################################################
# Project:
# TB-tNGS Operational Analysis
#
# Script:
# 04_Workflow_Boxplots.R
#
# Purpose:
# Generate publication-quality boxplots illustrating
# turnaround time (TAT) across the pDST referral network
# and the tNGS laboratory workflow.
############################################################

############################################################
# Load libraries
############################################################

library(ggplot2)
library(dplyr)
library(tidyr)
library(patchwork)

############################################################
# Load dataset
############################################################

df <- read.csv(
  "data/TAT_tNGS_pDST.csv"
)

############################################################
# Prepare data for plotting
############################################################

data_long <- df %>%
  select(
    pDST_a,
    pDST_b,
    pDST_c,
    tNGS_a,
    tNGS_b,
    tNGS_c,
    tNGS_d,
    overall_tNGS,
    overall_pDST
  ) %>%
  pivot_longer(
    cols = everything(),
    names_to = "Workflow",
    values_to = "Days"
  )

############################################################
# Remove negative TAT and missing values
############################################################

data_long <- data_long %>%
  filter(
    !is.na(Days),
    Days >= 0
  )

############################################################
# Order workflow
############################################################

data_long$Workflow <- factor(
  data_long$Workflow,
  levels = c(
    "pDST_a",
    "pDST_b",
    "pDST_c",
    "tNGS_a",
    "tNGS_b",
    "tNGS_c",
    "tNGS_d",
    "overall_tNGS",
    "overall_pDST"
  ),
  labels = c(
    "pDST-a",
    "pDST-b",
    "pDST-c",
    "tNGS-a",
    "tNGS-b",
    "tNGS-c",
    "tNGS-d",
    "Overall\ntNGS",
    "Overall\npDST"
  )
)

############################################################
# Split datasets
############################################################

data_pDST <- data_long %>%
  filter(
    Workflow %in% c(
      "pDST-a",
      "pDST-b",
      "pDST-c"
    )
  )

data_tNGS <- data_long %>%
  filter(
    Workflow %in% c(
      "tNGS-a",
      "tNGS-b",
      "tNGS-c",
      "tNGS-d"
    )
  )

data_overall <- data_long %>%
  filter(
    Workflow %in% c(
      "Overall\ntNGS",
      "Overall\npDST"
    )
  )

############################################################
# Publication theme
############################################################

my_theme <- theme_light() +
  
  theme(
    
    panel.background = element_rect(
      fill = "white",
      colour = NA
    ),
    
    plot.background = element_rect(
      fill = "white",
      colour = NA
    ),
    
    panel.grid.major.y = element_line(
      colour = "grey80",
      linewidth = 0.45
    ),
    
    panel.grid.minor.y = element_line(
      colour = "grey92",
      linewidth = 0.25
    ),
    
    panel.grid.major.x = element_blank(),
    
    panel.grid.minor.x = element_blank(),
    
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
    
    legend.position = "none"
  )

############################################################
# Panel A
############################################################

p1 <- ggplot(
  data_pDST,
  aes(
    x = Workflow,
    y = Days
  )
) +
  
  geom_boxplot(
    fill = "#207694",
    colour = "black",
    linewidth = 0.5,
    width = 0.65,
    outlier.size = 1,
    outlier.alpha = 0.35
  ) +
  
  scale_y_continuous(
    breaks = c(0,120,240,360,480),
    minor_breaks = seq(0,480,30)
  ) +
  
  coord_cartesian(
    ylim = c(0,480)
  ) +
  
  labs(
    title = "A. Specimen transport within the pDST network",
    x = NULL,
    y = "TAT (days)"
  ) +
  
  my_theme

############################################################
# Panel B
############################################################

p2 <- ggplot(
  data_tNGS,
  aes(
    x = Workflow,
    y = Days
  )
) +
  
  geom_boxplot(
    fill = "#FC8301",
    colour = "black",
    linewidth = 0.5,
    width = 0.65,
    outlier.size = 1,
    outlier.alpha = 0.35
  ) +
  
  scale_y_continuous(
    breaks = c(0,120,240,360,480),
    minor_breaks = seq(0,480,30)
  ) +
  
  coord_cartesian(
    ylim = c(0,480)
  ) +
  
  labs(
    title = "B. Processing at the tNGS laboratory",
    x = NULL,
    y = "TAT (days)"
  ) +
  
  my_theme

############################################################
# Panel C
############################################################

p3 <- ggplot(
  data_overall,
  aes(
    x = Workflow,
    y = Days
  )
) +
  
  geom_boxplot(
    fill = "#4E9F3D",
    colour = "black",
    linewidth = 0.5,
    width = 0.65,
    outlier.size = 1,
    outlier.alpha = 0.35
  ) +
  
  scale_y_continuous(
    breaks = c(0,120,240,360,480,600),
    minor_breaks = seq(0,600,30)
  ) +
  
  coord_cartesian(
    ylim = c(0,600)
  ) +
  
  labs(
    title = "C. End-to-end turnaround time",
    x = NULL,
    y = "TAT (days)"
  ) +
  
  my_theme

############################################################
# Combine panels
############################################################

p_final <- p1 | p2 | p3

############################################################
# Display figure
############################################################

print(p_final)

############################################################
# Save figure
############################################################

ggsave(
  filename = "figures/Workflow_Boxplot_ThreePanels.png",
  plot = p_final,
  width = 17,
  height = 5.5,
  units = "in",
  dpi = 600,
  bg = "white"
)

############################################################
# End of script
############################################################