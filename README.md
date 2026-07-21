# TB-TAT-Workflow-Analysis

R scripts used to analyze turnaround time (TAT) across the tuberculosis phenotypic drug susceptibility testing (pDST) referral network and targeted next-generation sequencing (tNGS) laboratory workflow.

## Repository structure

data/
    TAT_tNGS_pDST.csv

scripts/
    2026-07-15_TAT_tNGS_vs_pDST_boxplot.R
    2026-07-21_TAT_route_summary.R

figures/
    2026-07-15_TAT_tNGS_vs_pDST_boxplot.png

results/
    2026-07-21_TAT_route_summary.csv

## Requirements

- R >= 4.3
- ggplot2
- dplyr
- tidyr
- patchwork

## Analysis 1. Workflow turnaround time

Produces a three-panel publication-quality boxplot illustrating:

A. Specimen transport within the pDST network

B. Processing at the tNGS laboratory

C. End-to-end turnaround time

Output:

- 2026-07-15_TAT_tNGS_vs_pDST_boxplot.png

## Analysis 2. Turnaround time by referral route

Summarizes turnaround time according to specimen referral route:

- Internal
- Within-province
- Cross-province

For each workflow, the script reports:

- Mean
- Standard deviation (SD)
- Minimum
- First quartile (Q1)
- Median
- Third quartile (Q3)
- Maximum
- Interquartile range (IQR)

Workflow stages include:

- pDST-a (Collection to arrival at pDST laboratory)
- pDST-b (Arrival at pDST laboratory to decontamination)
- pDST-c (Decontamination to shipment to tNGS laboratory)
- tNGS-a (Shipment to arrival at tNGS laboratory)
- tNGS-b (Arrival at tNGS laboratory to DNA extraction)
- tNGS-c (DNA extraction to sequencing)
- tNGS-d (Sequencing to reporting)
- Overall tNGS
- Overall pDST

Output:

- 2026-07-21_TAT_route_summary.csv
