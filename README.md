# TB-TAT-Workflow-Analysis

R scripts used to analyze turnaround time (TAT) across the tuberculosis phenotypic drug susceptibility testing (pDST) referral network and targeted next-generation sequencing (tNGS) laboratory workflow.

## Repository structure

data/
    TAT_tNGS_pDST.csv

scripts/
    2026-07-15_TAT_tNGS_vs_pDST_boxplot.R

figures/
    2026-07-15_TAT_tNGS_vs_pDST_boxplot.png

## Requirements

- R >= 4.3
- ggplot2
- dplyr
- tidyr
- patchwork

## Output

Three-panel publication-quality boxplot illustrating:

A. Specimen transport within the pDST network

B. Processing at the tNGS laboratory

C. End-to-end turnaround time
