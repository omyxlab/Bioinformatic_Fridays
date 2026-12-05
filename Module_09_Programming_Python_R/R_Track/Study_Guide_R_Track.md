# Module 9 R Track — Study Guide

This guide explains how to work through the R track, either on your own or in facilitated sessions. It also lists fixes for the problems learners hit most often.

## What you will build

By the end of the track you will have a project folder, `~/Bioinformatic_Fridays/r_course`, under Git version control, containing:

- About ten R scripts, each of which runs from start to finish with `Rscript`
- Summary tables in `results/` and figures in `figures/`, all made by those scripts
- Four short project reports, each with a script, tables, figures, and written answers

## The route through the track

| Step | File | Core time | What you can do afterwards |
|------|------|-----------|----------------------------|
| 1 | [Lesson 1 — Getting Started](Lesson_1_Getting_Started_R_Track.md) | 45 min | Install R, set up the project, run a script |
| 2 | [Lesson 2 — R Basics](Lesson_2_R_Basics_R_Track.md) | 60 min | Use objects, vectors, and functions; read error messages |
| 3 | [Lesson 3 — Reading Tables](Lesson_3_Reading_Data_R_Track.md) | 60 min | Load and inspect any tool output, with or without a header |
| 4 | [Lesson 4 — Wrangling with dplyr](Lesson_4_Wrangling_Data_R_Track.md) | 90 min | Filter, sort, summarise by group, and join tables |
| 5 | [Lesson 5 — Plotting with ggplot2](Lesson_5_Plotting_with_ggplot2_R_Track.md) | 90 min | Make and save publication-quality figures |
| 6 | [Lesson 6 — Bioinformatics Outputs](Lesson_6_Bioinformatics_Outputs_R_Track.md) | 2 h | Analyse coverage, variants, and BLAST results |
| 7 | [Lesson 7 — Scripts and Git](Lesson_7_Reusable_Scripts_and_Git_R_Track.md) | 90 min | Write reusable scripts with arguments and functions; commit your work |
| 8 | [Projects](Projects_R_Track.md) | 6 to 9 h in total | Plan and complete an analysis on your own |

"Core time" covers reading the lesson and running the worked examples. Add about half as much again for the exercises.

## Studying on your own

The track is written so that you can complete it without an instructor. Every command shows its expected output, and every exercise and project has a full solution.

1. **Type the code; do not paste it.** Typing builds memory and gives you practice at fixing your own typos. Pasting is fine for long scripts in Lesson 7 and the projects.
2. **Compare your output with the lesson, line by line.** If a number is different, stop and find out why before going on. The most common causes are listed in Troubleshooting below.
3. **Attempt every exercise before you open the solution.** If you are stuck after ten minutes, reread the worked example the exercise builds on. Then look at the solution, close it, and write the code again from memory.
4. **Change things.** After each worked example, change one value (a threshold, a colour, a column) and predict the result before you run it. This is the fastest way to understand what each piece does.
5. **Use the checkpoints in the projects.** They are the "answer key" that an instructor would otherwise give you.
6. **Pace yourself.** One lesson per sitting is plenty. Lessons 4 to 6 are the core of the track; do not rush them.

> **Tip:** Keep a file `notes.md` in your `r_course` folder. Each time you meet a new function, add one line: its name, what it does, and an example. By the end it is your own reference card.

## Studying in facilitated sessions

The course meets for two hours a week. A suggested plan:

| Session | Content | Between sessions |
|---------|---------|------------------|
| 1 | Lesson 1 (setup; make sure everyone's environment works), then Lesson 2 | Lesson 2 exercises |
| 2 | Lesson 3, then Lesson 4 Worked Examples 1 to 7 | Lesson 3 exercises |
| 3 | Lesson 4 Worked Examples 8 to 12 (joins and groups), then Lesson 5 Worked Examples 1 to 4 | Lesson 4 exercises |
| 4 | Lesson 5 Worked Examples 5 to 8, then Lesson 6 Part A (coverage) | Lesson 5 exercises |
| 5 | Lesson 6 Parts B and C (variants and BLAST) | Lesson 6 exercises |
| 6 | Lesson 7, then start Project 1 in pairs | Finish Project 1, and choose one more project |
| 7 | Project presentations (5 minutes each: one figure, one finding) and review | Remaining projects |

**Notes for facilitators**

- **Before session 1,** check that `conda create -n r-data -c conda-forge r-base r-tidyverse` works on TLJH. Consider installing it centrally, because the install is large and slow when 20 people run it at once. Make sure the GitHub download URL in Lesson 1 works from the server.
- **Live-code, do not present slides.** Type the worked examples in a shared terminal, with a large font, and make (and fix) mistakes in front of the class. Reading an error message out loud and fixing it is one of the most useful things learners can watch.
- **Use sticky notes or a chat signal** so that learners can show "done" or "stuck" without interrupting.
- **Pair programming works well for the projects:** one person types, one person reads the brief and checks the output, and they swap every 15 minutes.
- **The checkpoints in each project** make marking quick. The self-assessment checklist at the end of `Projects_R_Track.md` doubles as a marking rubric.
- Learners on the Python track (when it is written) use the same datasets. Pair an R learner with a Python learner for one project and ask them to compare their numbers.

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `R: command not found` or `Rscript: command not found` | The conda environment is not active | `conda activate r-data` |
| `there is no package called 'tidyverse'` | R is running from outside the environment | Quit R, run `conda activate r-data`, and start R again. Check with `which R`: the path should contain `envs/r-data` |
| `'data/....tsv' does not exist in current working directory` | R was started in a different folder, or the file name is misspelled | Run `getwd()` in R. Quit, `cd ~/Bioinformatic_Fridays/r_course`, and restart R |
| `could not find function "read_tsv"` (or `filter`, `ggplot`, and so on) | The tidyverse is not loaded in this session | `library(tidyverse)` |
| `object 'x' not found` | A typo, wrong capitals, or an object created in an earlier session that has since closed | Check the spelling; rerun the lines that create the object |
| The prompt shows `+` instead of `>` | An unfinished command: a missing `)`, `"`, or a line that ends with `%>%` or `+` | Finish the command, or press `Esc` (or `Ctrl+C`) and retype it |
| `unexpected symbol` | A missing comma or operator between two things, or Bash typed into R | Check the line carefully; check the prompt (`>` is R, `$` is Bash) |
| A table has the wrong column names, or one row too few | A file with no header was read as if it had one | Add `col_names = c(...)` (Lesson 3, Worked Example 9) |
| `Error in filter()` ... `Did you mean ... ==` | `=` was used instead of `==` inside `filter()` | Use `==` to compare |
| Columns full of `NA` after a join | The key values do not match exactly (case, spaces, extensions) | Compare `unique(table1$key)` with `unique(table2$key)` |
| A plot has a legend with one odd entry such as `"blue"` | A fixed colour was put inside `aes()` | Move it outside: `geom_col(fill = "blue")` |
| `ggsave()` error about the folder | The `figures/` folder does not exist, or R is in the wrong directory | `mkdir -p figures` in Bash; check `getwd()` |
| A saved figure does not change | The image viewer is showing an old copy | Close and reopen the image |
| `conda create` is very slow or fails with SSL errors | Network or proxy problems | Try again on a different network, or ask a facilitator; on TLJH, ask for a central install |
| Numbers differ slightly from the lesson | Different package versions can print values with different rounding | Differences in the last decimal place are fine; larger differences mean a step was missed |

> **Note:** If you are still stuck, write down three things before you ask for help: the exact command you ran, the full error message, and the output of `getwd()`. Most problems are solved by those three pieces of information.

## Where to go next

- **[R for Data Science (2nd edition)](https://r4ds.hadley.nz/)**, free online, is the standard next step for the tidyverse.
- **Bioconductor** (<https://bioconductor.org>) is a large collection of R packages for genomics, such as `DESeq2` for RNA-seq. With the skills from this track, you can follow its tutorials.
- The next module in the course is [Module 10, Phylogenetics](../../Module_10_Phylogenetics/README.md). Project 3's question of which ACMV isolate is in the cassava samples is a phylogenetics question.
