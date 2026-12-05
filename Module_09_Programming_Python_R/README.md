# Module 9: Programming for Data (Python or R)

This module turns the outputs of bioinformatics tools into tables and figures. It has two parallel **tracks**, one in R and one in Python. **Choose one track and follow only that folder.** You do not need to do both.

Both tracks teach the same skills on the same practice data, and end with the same four projects. So you can compare your results with someone on the other track, and the checkpoint numbers in the projects are the same in both.

## Choose your track

| | [R track](R_Track/README.md) | [Python track](Python_Track/README.md) |
|---|---|---|
| Folder | `R_Track/` | `Python_Track/` |
| Status | Written | In preparation |
| Reading and wrangling tables | `readr`, `dplyr` (tidyverse) | `pandas` |
| Plotting | `ggplot2` | `matplotlib`, `seaborn` |
| Good choice if | You will work mainly with statistics, RNA-seq, or Bioconductor packages, or your lab already uses R | You want a general-purpose language for scripting, automation, and machine learning, or your lab already uses Python |

If you have no preference, ask your facilitator which one your cohort or lab uses. Both are widely used in bioinformatics, and the skills carry over: once you know one, the other is much easier to learn.

## Learning objectives (both tracks)

By the end of this module, you will be able to:

- Read a tabular output file into a data frame, with or without a header line
- Filter, sort, group, summarise, and join tables
- Produce a clean, labelled plot and save it to a file
- Analyse real tool outputs: read statistics, `samtools depth` coverage, `bcftools` variants, and BLAST hits
- Write reusable scripts that take arguments, and commit them with their results to Git

## What is in this folder

| Folder | Contents |
|--------|----------|
| [`R_Track/`](R_Track/README.md) | Everything for the R track: lessons, projects, solutions, and study guide |
| [`Python_Track/`](Python_Track/README.md) | Everything for the Python track |
| [`data/`](data/README.md) | The practice tables, **shared by both tracks**, and how each was made from `Training/` |

## Prerequisites

[Module 2](../Module_02_Linux/README.md) (the command line), [Module 3](../Module_03_GitHub/README.md) (committing your work), and [Module 4](../Module_04_Conda/README.md) (conda environments). No programming experience is needed.
