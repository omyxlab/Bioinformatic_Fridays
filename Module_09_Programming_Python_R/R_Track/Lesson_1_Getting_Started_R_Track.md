# Lesson 1 — Getting Started with R

## Learning Objectives
- Explain what R is and why bioinformaticians use it for tables and figures
- Create a conda environment that contains R and the tidyverse packages
- Set up a project folder and download the Module 9 practice data
- Start R, type commands at the R console, and quit cleanly
- Write a short R script and run it from the terminal with `Rscript`

## Conceptual Overview

### Why learn R after the command line?

So far in the course you have worked at the Linux command line. Tools such as FastQC, samtools, bcftools, and BLAST produce **tables**: one row per sample, per genome position, per variant, or per BLAST hit. The command line is good at running those tools and at quick checks with `grep`, `cut`, and `sort`. It is less good at questions like:

- What is the average read count for the Case samples compared with the Healthy samples?
- Which parts of the genome have less than 10x coverage?
- What does the distribution of read lengths look like?

Those questions need **calculations across columns** and **figures**. That is what [R](../../GLOSSARY.md#r) is for. R is a free programming language built for working with data and making plots. It is widely used in biology, so most methods papers, tutorials, and packages for omics data assume some R.

You do **not** need to become a programmer to use R well. In this module you will learn a small, useful set of commands that covers most day-to-day work: read a table, filter and summarise it, make a clean figure, and save the result.

### R, packages, and the tidyverse

R on its own is called **base R**. Extra features come in [packages](../../GLOSSARY.md#package): bundles of functions written by other people that you install once and then load when you need them. This module uses the **tidyverse**, a collection of packages designed to work together:

| Package | What you will use it for |
|---------|--------------------------|
| `readr` | Reading tables from files (`read_tsv`, `read_csv`) |
| `dplyr` | Filtering, sorting, and summarising tables |
| `ggplot2` | Making figures |
| `stringr` | Working with text, such as sample names |
| `tidyr` | Reshaping tables (used briefly) |

Loading the tidyverse loads all of these at once.

### Two ways to run R code

You will use R in two ways, and it helps to know the difference from the start.

```
1. Interactively, at the R console              2. As a script, from the terminal

   $ R                                             $ Rscript scripts/my_analysis.R
   > 2 + 3                                         (R runs every line in the file,
   [1] 5                                            prints any output, then exits)
   > q()

   Good for: trying things out,                    Good for: the final, repeatable
   exploring a new table                           version of an analysis
```

A sensible habit, which this module follows: **explore at the console, then copy the lines that worked into a script.** The script is your record of what you did, and you can run it again next month and get the same answer.

### How this track is organised

Every lesson in the R track uses the same project folder, `~/Bioinformatic_Fridays/r_course`, with four subfolders:

```
r_course/
├── data/      input tables (you download these in this lesson; never edit them)
├── scripts/   your R scripts (.R files)
├── figures/   plots you save
└── results/   tables you save
```

Keeping inputs, code, and outputs apart means you can always tell which files are raw data and which ones your code made.

> **Note:** The practice tables were made from the `Training/` data with the tools you met in earlier modules (FastQC-style read statistics, samtools, bcftools, BLAST). You do not need to rerun those tools for this module. The tables are ready-made, so every learner gets exactly the same numbers. [`data/README.md`](../data/README.md) explains how each table was made.

> **On WSL (your own machine):** You will create the R environment yourself in Worked Example 1. Plots are saved as PNG files, and you open them with Windows (Worked Example 9).
>
> **On TLJH (shared server):** Your facilitator may already have created the `r-data` environment. Check with `conda env list` before creating it. You open saved plots by double-clicking them in the JupyterLab file browser on the left.

## Worked Examples

### 1) Create the R environment

You learned in [Module 4](../../Module_04_Conda/README.md) to keep each project's software in its own conda environment. This command creates an environment called `r-data` that contains R (`r-base`) and the tidyverse (`r-tidyverse`). It is a large install: allow 5 to 15 minutes, and answer `y` if conda asks you to confirm.

```bash
conda create -n r-data -c conda-forge r-base r-tidyverse
```
Output (the end of a long listing; version numbers will vary):
```
Preparing transaction: done
Verifying transaction: done
Executing transaction: done
#
# To activate this environment, use
#
#     $ conda activate r-data
#
# To deactivate an active environment, use
#
#     $ conda deactivate
```

> **On WSL (your own machine):** Run the command above.
>
> **On TLJH (shared server):** Run `conda env list` first. If `r-data` is in the list, skip this step. If not, run the command above.

> **Tip:** R packages in conda start with `r-`. If you later need another R package, for example `patchwork`, install it with `conda install -n r-data -c conda-forge r-patchwork`.

### 2) Activate the environment and check R works

Activate the environment, then ask R for its version. `R --version` prints the version and exits without starting R.

```bash
conda activate r-data
R --version
```
Output (your version will be newer or older; any R 4.x is fine):
```
R version 4.5.3 (2026-03-11) -- "Reassured Reassurer"
Copyright (C) 2026 The R Foundation for Statistical Computing
Platform: x86_64-conda-linux-gnu

R is free software and comes with ABSOLUTELY NO WARRANTY.
```

> **Warning:** Every time you open a new terminal you must run `conda activate r-data` again before using R. If you see `R: command not found`, you forgot this step.

### 3) Create the project folder

Make the project folder and its four subfolders in one command. The `{data,scripts,figures,results}` part makes all four at once, and `-p` stops `mkdir` from complaining if a folder already exists.

```bash
mkdir -p ~/Bioinformatic_Fridays/r_course/{data,scripts,figures,results}
cd ~/Bioinformatic_Fridays/r_course
ls
```
Output:
```
data  figures  results  scripts
```

### 4) Download the practice data

The seven practice tables live in the course repository on GitHub. This loop downloads each one into `data/`. `curl -sSL -o <file> <web address>` saves a web address to a file quietly but still reports errors.

```bash
BASE=https://raw.githubusercontent.com/wave-cu/Bioinformatic_Fridays/main/Module_09_Programming_Python_R/data
for f in read_stats.tsv sample_metadata.csv long_read_lengths.tsv ebola_depth.tsv ebola_variants.tsv ebola_genes.tsv acmv_blast.tsv
do
    curl -sSL -o data/$f $BASE/$f
done
```
No output is expected when this command succeeds.

> **Tip:** If you have a clone of the course repository from [Module 3](../../Module_03_GitHub/README.md), you can copy the files instead of downloading them: `cp <path_to_your_clone>/Module_09_Programming_Python_R/data/*.{tsv,csv} data/`. Replace `<path_to_your_clone>` with the folder you cloned into.

### 5) Check the downloaded files

Count the lines in each file. Line counts are a fast way to check that a download is complete.

```bash
wc -l data/*
```
Output:
```
    81 data/acmv_blast.tsv
 18959 data/ebola_depth.tsv
     8 data/ebola_genes.tsv
   559 data/ebola_variants.tsv
 20734 data/long_read_lengths.tsv
    13 data/read_stats.tsv
     8 data/sample_metadata.csv
 40362 total
```

If any count is different, or a file contains the text `404: Not Found`, run the download loop again.

Here is what each table contains. You will meet each one properly in later lessons.

| File | One row per | Made from |
|------|-------------|-----------|
| `read_stats.tsv` | FASTQ file in `Training/` | All 12 FASTQ files |
| `sample_metadata.csv` | 16S amplicon sample | The Case and Healthy file names |
| `long_read_lengths.tsv` | Nanopore read | The three long-read files |
| `ebola_depth.tsv` | Position in the Ebola genome | `samtools depth` on SRR1553607 |
| `ebola_variants.tsv` | Variant | `bcftools call` then `bcftools query` |
| `ebola_genes.tsv` | Ebola virus gene | The GenBank record of the reference genome |
| `acmv_blast.tsv` | BLAST hit | `blastn` of Nanopore reads against cassava mosaic virus |

### 6) Start R and use it as a calculator

Type `R` (a capital R) and press Enter. The R console starts and shows a `>` prompt. That prompt means R, not Bash, is now listening.

```bash
R
```
Output (the first lines; version will vary):
```
R version 4.5.3 (2026-03-11) -- "Reassured Reassurer"
...
Type 'q()' to quit R.

>
```

Now type R code after the `>` prompt. Try some arithmetic. The Ebola genome is 18,959 bases long; how many kilobases is that?

```r
18959 / 1000
```
Output:
```
[1] 18.959
```

The `[1]` at the start of the answer is not part of the number. It means "this line starts with item 1 of the result". You will see why that is useful in Lesson 2.

> **Note:** From now on, a code block marked `r` is typed at the R console (the `>` prompt) or saved in an R script. A block marked `bash` is typed at the Linux terminal. Typing R code into Bash, or Bash commands into R, is the most common beginner mistake. Check the prompt: `$` means Bash and `>` means R.

### 7) Load the tidyverse

`library()` loads an installed package so you can use it. You load packages every time you start R.

```r
library(tidyverse)
```
Output (version numbers will vary):
```
── Attaching core tidyverse packages ──────────────────────── tidyverse 2.0.0 ──
✔ dplyr     1.2.1     ✔ readr     2.2.0
✔ forcats   1.0.1     ✔ stringr   1.6.0
✔ ggplot2   4.0.5     ✔ tibble    3.3.1
✔ lubridate 1.9.5     ✔ tidyr     1.3.2
✔ purrr     1.2.2
── Conflicts ────────────────────────────────────────── tidyverse_conflicts() ──
✖ dplyr::filter() masks stats::filter()
✖ dplyr::lag()    masks stats::lag()
ℹ Use the conflicted package (<http://conflicted.r-lib.org/>) to force all conflicts to become errors
```

This message is **not** an error. The ticks list the packages that loaded. The "Conflicts" lines say that the tidyverse's `filter()` replaces a base R function with the same name, which is what you want.

If you instead see `Error in library(tidyverse) : there is no package called 'tidyverse'`, you are not in the `r-data` environment. Quit R, run `conda activate r-data`, and start R again.

### 8) Check where R is working, then quit

R reads and writes files relative to its [working directory](../../GLOSSARY.md#working-directory), exactly as Bash does. `getwd()` ("get working directory") shows it. It should be your `r_course` folder, because that is where you started R.

```r
getwd()
```
Output (your username will differ):
```
[1] "/home/yourname/Bioinformatic_Fridays/r_course"
```

Now quit R with `q()`. R asks whether to save the "workspace", which means everything you created in this session. Answer `n`. Your scripts, not a saved workspace, are the record of your work.

```r
q()
```
Output:
```
Save workspace image? [y/n/c]: n
```

You are back at the Bash `$` prompt.

> **Tip:** Always start R from inside `~/Bioinformatic_Fridays/r_course`. Then the paths in these lessons, such as `data/read_stats.tsv`, work without changes. If R cannot find a file, check `getwd()` first.

### 9) Write and run your first R script

A script is a plain text file of R code, saved with the ending `.R`. Create one with `nano`:

```bash
nano scripts/hello.R
```

Type these lines into the file, then save with `Ctrl+O`, Enter, and exit with `Ctrl+X`. Lines that start with `#` are **comments**: R ignores them, and they explain the code to a human reader.

```r
# hello.R: my first R script
genome_kb <- 18959 / 1000
cat("The Ebola genome is", genome_kb, "kb long\n")
```

`cat()` prints text and values, and `\n` ends the line. Now run the script from Bash with `Rscript`:

```bash
Rscript scripts/hello.R
```
Output:
```
The Ebola genome is 18.959 kb long
```

> **On WSL (your own machine):** You can also write scripts in a graphical editor. If you use VS Code with the WSL extension, run `code scripts/hello.R` to open the file.
>
> **On TLJH (shared server):** You can also create and edit `.R` files in JupyterLab: right-click in the file browser, choose **New File**, and name it with `.R` at the end.

### 10) Open a saved file from the terminal

In later lessons you will save figures into `figures/`. Here is how to look at them.

> **On WSL (your own machine):** This command opens the `figures` folder in Windows File Explorer. `wslpath -w` turns the Linux path into a Windows path. Double-click any PNG to view it.
> ```bash
> explorer.exe "$(wslpath -w figures)"
> ```
>
> **On TLJH (shared server):** In the JupyterLab file browser, open `Bioinformatic_Fridays`, then `r_course`, then `figures`, and double-click the PNG file. It opens in a new tab.

## Exercises

1) Make sure you are in `~/Bioinformatic_Fridays/r_course` and the `r-data` environment is active. Start R and work out how many megabases (millions of bases) are in 20,547,945 bases, the total length of the reads in `SRR1553607_1.fastq`. Then quit R without saving the workspace.

2) At the R console, a read is 101 bases long and has 59 G or C bases. Calculate its GC percentage. (Percent = part divided by whole, times 100.)

3) Use `head` at the **Bash** prompt to look at the first three lines of `data/sample_metadata.csv`. How many columns does it have, and what character separates them?

4) Write a script `scripts/genome_sizes.R` that prints these two lines, with the numbers worked out by R from the genome lengths 18959 (Ebola) and 2779 (cassava mosaic virus DNA-A):
   ```
   Ebola genome: 18.959 kb
   ACMV DNA-A: 2.779 kb
   ```
   Run it with `Rscript`.

5) Challenge: What happens if you type `Rscript scripts/hello.R` at the **R** prompt instead of the Bash prompt? Try it, read the error, and explain in one sentence why it happens.

## Solutions

### Solution 1
```bash
cd ~/Bioinformatic_Fridays/r_course
conda activate r-data
R
```
Then, at the R prompt:
```r
20547945 / 1000000
```
Output:
```
[1] 20.54794
```
About 20.5 megabases. Quit with `q()` and answer `n`.

You can also write one million as `1e6`, which is R's short form for 1 × 10⁶: `20547945 / 1e6` gives the same answer.

### Solution 2
```r
59 / 101 * 100
```
Output:
```
[1] 58.41584
```

### Solution 3
```bash
head -3 data/sample_metadata.csv
```
Output:
```
sample_id,condition,read_file
SRR11282407,Case,SRR11282407_Case.fastq.gz
SRR11282408,Healthy,SRR11282408_Healthy.fastq.gz
```
It has three columns (`sample_id`, `condition`, `read_file`), separated by commas. That is what "CSV" means: comma-separated values. The `.tsv` files separate columns with tabs instead.

### Solution 4
```bash
nano scripts/genome_sizes.R
```
File contents:
```r
# genome_sizes.R: print two genome sizes in kilobases
cat("Ebola genome:", 18959 / 1000, "kb\n")
cat("ACMV DNA-A:", 2779 / 1000, "kb\n")
```
```bash
Rscript scripts/genome_sizes.R
```
Output:
```
Ebola genome: 18.959 kb
ACMV DNA-A: 2.779 kb
```

### Solution 5
```r
Rscript scripts/hello.R
```
Output:
```
Error: unexpected symbol in "Rscript scripts"
```
`Rscript` is a Linux command, not R code, so R cannot understand it. Quit R with `q()` and run the command at the Bash `$` prompt instead.
