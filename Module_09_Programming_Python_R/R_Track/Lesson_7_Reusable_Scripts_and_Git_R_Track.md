# Lesson 7 — Reusable R Scripts and Version Control

## Learning Objectives
- Organise an analysis as an R script with a clear, standard layout
- Run a script with `Rscript` and pass it file names as command-line arguments
- Write a small function to avoid repeating code
- Repeat a step over several files with a `for` loop
- Record the R and package versions you used, so others can reproduce your results
- Commit your scripts, results, and figures to a Git repository

## Conceptual Overview

### From typing to a script

In Lessons 3 to 6 you typed commands at the console. That is the right way to explore. But when you close R, the commands are gone, and so is any record of how you made a figure. Three months later, a reviewer asks: "Which samples did you exclude, and what cut-off did you use?" The only good answer is a script.

A script is better than a console session because it is:

- **Repeatable.** Run it again and you get the same tables and figures.
- **Reviewable.** Someone else can read exactly what you did.
- **Reusable.** Change one file name and run the same analysis on a new sample.

### A standard layout

Every script in this lesson uses the same layout. When all your scripts look alike, any one of them is quick to read:

```
# 1. Header comment   what the script does and how to run it
# 2. Packages         library() calls
# 3. Settings         file names and cut-offs, all in one place near the top
# 4. Read             read_tsv(), read_csv()
# 5. Wrangle          filter(), mutate(), summarise(), joins
# 6. Save             write_csv(), ggsave()
# 7. Report           a few lines printed to the screen
```

Putting the settings near the top matters. If a reviewer asks you to use 3,000 reads as the cut-off instead of 5,000, you change one line, not five.

### Scripts as pipeline steps

In [Module 5](../../Module_05_Bash_Scripting/README.md) you wrote Bash scripts that took a file name as an [argument](../../GLOSSARY.md#argument) (`$1`). An R script can do the same. Then it can sit inside a Bash loop or pipeline next to samtools and bcftools. That is how R is most often used in bioinformatics workflows: the command-line tools make the tables, and an R script turns them into summaries and figures.

### Reproducibility

The same script can give different results with different package versions. To let someone else reproduce your work, record:

1. The **script** itself (in Git).
2. The **R and package versions** (with `sessionInfo()` and a conda environment file).
3. The **input data** (here, the files in `data/` and how they were made).

## Worked Examples

All the examples run from the Bash prompt in your project folder:

```bash
cd ~/Bioinformatic_Fridays/r_course
conda activate r-data
```
No output is expected when these commands succeed.

### 1) Write a complete analysis script

This script brings together Lessons 3 to 5. It reads the amplicon statistics, joins the metadata, flags samples below a read cut-off, and saves a table and a figure. Create it with `nano`:

```bash
nano scripts/amplicon_report.R
```

Type or paste the following, then save and exit.

```r
# amplicon_report.R
# Summarise read counts for the 16S amplicon samples and plot them.
# Run from the r_course folder with:  Rscript scripts/amplicon_report.R

suppressPackageStartupMessages(library(tidyverse))

# ---- Settings ---------------------------------------------------------------
stats_file <- "data/read_stats.tsv"
meta_file  <- "data/sample_metadata.csv"
min_reads  <- 5000

# ---- Read the data ----------------------------------------------------------
stats <- read_tsv(stats_file, show_col_types = FALSE)
meta  <- read_csv(meta_file, show_col_types = FALSE)

# ---- Wrangle ----------------------------------------------------------------
amplicon <- stats %>%
  filter(read_type == "illumina_single") %>%
  mutate(sample_id = str_remove(file, "_.*"),
         passes = num_reads >= min_reads) %>%
  left_join(meta, by = "sample_id")

summary_table <- amplicon %>%
  group_by(condition) %>%
  summarise(n_samples = n(),
            n_passing = sum(passes),
            mean_reads = round(mean(num_reads)))

# ---- Save outputs -----------------------------------------------------------
write_csv(summary_table, "results/amplicon_by_condition.csv")

p <- ggplot(amplicon, aes(x = sample_id, y = num_reads, fill = condition)) +
  geom_col() +
  geom_hline(yintercept = min_reads, linetype = "dashed") +
  labs(title = "Reads per amplicon sample",
       subtitle = paste("Dashed line:", min_reads, "reads"),
       x = "Sample", y = "Number of reads", fill = "Condition") +
  theme_bw() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("figures/amplicon_reads.png", p, width = 7, height = 4, dpi = 150)

# ---- Report -----------------------------------------------------------------
print(summary_table)
cat("Samples below", min_reads, "reads:", sum(!amplicon$passes), "\n")
cat("Saved results/amplicon_by_condition.csv and figures/amplicon_reads.png\n")
```

`suppressPackageStartupMessages()` hides the tidyverse start-up message, so the script's output shows only your results. In a script, a table is only printed if you call `print()` on it.

### 2) Run the script

```bash
Rscript scripts/amplicon_report.R
```
Output:
```
# A tibble: 2 × 4
  condition n_samples n_passing mean_reads
  <chr>         <int>     <int>      <dbl>
1 Case              3         3       8460
2 Healthy           4         2       5381
Samples below 5000 reads: 2 
Saved results/amplicon_by_condition.csv and figures/amplicon_reads.png
```

Now change `min_reads <- 5000` to `min_reads <- 4000` in the script, save, and run it again. The table, the count, and the dashed line on the figure all update from that one change.

> **Tip:** Develop a script in two windows: the script open in an editor, and R running in a terminal. Copy a few lines into R, check they work, and then go on to the next few. When the whole script is written, run it from the start with `Rscript` to make sure it works on its own, without anything left over in your R session.

### 3) Take file names as command-line arguments

This script works on **any** `samtools depth -a` file, not only the Ebola one. `commandArgs(trailingOnly = TRUE)` returns the words typed after the script name, as a character vector. `args[1]` is the first word, like `$1` in Bash. The `if` block stops the script with a helpful message if the user does not give exactly two arguments.

```bash
nano scripts/coverage_report.R
```

```r
# coverage_report.R
# Summarise a samtools depth -a file and plot coverage along the genome.
#
# Usage (from the r_course folder):
#   Rscript scripts/coverage_report.R <depth_file> <output_prefix>
# Example:
#   Rscript scripts/coverage_report.R data/ebola_depth.tsv results/ebola

suppressPackageStartupMessages(library(tidyverse))

# ---- Read the command-line arguments ----------------------------------------
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2) {
  stop("Usage: Rscript scripts/coverage_report.R <depth_file> <output_prefix>")
}
depth_file <- args[1]
prefix     <- args[2]

# ---- Read and summarise -----------------------------------------------------
depth <- read_tsv(depth_file, col_names = c("chrom", "pos", "depth"),
                  show_col_types = FALSE)

summary_table <- depth %>%
  summarise(positions = n(),
            mean_depth = round(mean(depth), 1),
            pct_10x = round(100 * mean(depth >= 10), 1))

# ---- Plot -------------------------------------------------------------------
p <- ggplot(depth, aes(x = pos, y = depth)) +
  geom_line(linewidth = 0.3) +
  geom_hline(yintercept = 10, linetype = "dashed", colour = "red") +
  labs(title = paste("Coverage:", basename(depth_file)),
       x = "Genome position (bases)", y = "Read depth") +
  theme_bw()

# ---- Save -------------------------------------------------------------------
write_csv(summary_table, paste0(prefix, "_coverage_summary.csv"))
ggsave(paste0(prefix, "_coverage.png"), p, width = 9, height = 4, dpi = 150)

print(summary_table)
cat("Wrote", paste0(prefix, "_coverage_summary.csv"), "and",
    paste0(prefix, "_coverage.png"), "\n")
```

Run it with a depth file and an output prefix:

```bash
Rscript scripts/coverage_report.R data/ebola_depth.tsv results/ebola
```
Output:
```
# A tibble: 1 × 3
  positions mean_depth pct_10x
      <int>      <dbl>   <dbl>
1     18959       23.1    90.8
Wrote results/ebola_coverage_summary.csv and results/ebola_coverage.png 
```

Now run it without the prefix, to see the safety check:

```bash
Rscript scripts/coverage_report.R data/ebola_depth.tsv
```
Output:
```
Error: Usage: Rscript scripts/coverage_report.R <depth_file> <output_prefix>
Execution halted
```

> **Note:** Because the script takes its input as an argument, you can call it from a Bash loop like the ones in [Module 5](../../Module_05_Bash_Scripting/README.md): `for f in depth/*.tsv; do Rscript scripts/coverage_report.R $f results/$(basename $f .tsv); done`. Here, `depth/` stands for any folder of `samtools depth -a` files.

### 4) Write your own function

When you find yourself copying the same lines several times, turn them into a [function](../../GLOSSARY.md#function). You did exactly this with the 12 BLAST column names in Lessons 3 and 6. Start R for this example and the next:

```bash
R
```

A function is created with `function()`. The arguments go in the brackets, and the code goes in curly braces `{ }`. The value of the last line is what the function returns.

```r
library(tidyverse)
read_blast <- function(path) {
  cols <- c("qseqid", "sseqid", "pident", "length", "mismatch", "gapopen",
            "qstart", "qend", "sstart", "send", "evalue", "bitscore")
  read_tsv(path, col_names = cols, show_col_types = FALSE)
}
blast <- read_blast("data/acmv_blast.tsv")
dim(blast)
```
Output (after the tidyverse start-up message):
```
[1] 81 12
```

Here is a second example that works on text. It calculates the GC percentage of a sequence. `strsplit(x, "")[[1]]` splits the text into single letters.

```r
gc_percent <- function(seq) {
  bases <- strsplit(toupper(seq), "")[[1]]
  100 * sum(bases %in% c("G", "C")) / length(bases)
}
gc_percent("ATGCGCGATTACA")
gc_percent("gggccc")
```
Output:
```
[1] 46.15385
[1] 100
```

### 5) Repeat a step with a `for` loop

Most of the time, R's vectorised functions and `group_by()` save you from writing loops. A `for` loop is still useful for repeating a step over files. It reads just like the Bash loop from [Module 5](../../Module_05_Bash_Scripting/README.md):

```r
for (f in c("data/read_stats.tsv", "data/long_read_lengths.tsv")) {
  tab <- read_tsv(f, show_col_types = FALSE)
  cat(f, "has", nrow(tab), "rows\n")
}
```
Output:
```
data/read_stats.tsv has 12 rows
data/long_read_lengths.tsv has 20733 rows
```

### 6) Record the R and package versions

`sessionInfo()` lists the R version and every loaded package with its version. Save it next to your results. `capture.output()` catches what a function prints, and `writeLines()` writes it to a file.

```r
writeLines(capture.output(sessionInfo()), "results/session_info.txt")
```
No output is expected when this command succeeds.

Quit R with `q()` and answer `n`. Then, in Bash, look at the top of the file:

```bash
head -3 results/session_info.txt
```
Output (versions and system will vary):
```
R version 4.5.3 (2026-03-11)
Platform: x86_64-conda-linux-gnu
Running under: Ubuntu 22.04.5 LTS
```

Also export the conda environment, as you learned in [Module 4](../../Module_04_Conda/README.md). Anyone can rebuild the same environment from this file:

```bash
conda env export -n r-data > environment.yml
```
No output is expected when this command succeeds.

### 7) Put the project under version control

You learned Git in [Module 3](../../Module_03_GitHub/README.md). Turn `r_course` into a repository and commit your work. First, initialise the repository:

```bash
git init
```
Output (your path will differ; you may also see some hint lines about branch names):
```
Initialized empty Git repository in /home/yourname/Bioinformatic_Fridays/r_course/.git/
```

Create a `.gitignore` file so that R's temporary files are never committed. The `.Rhistory` and `.RData` files are created when you use R interactively or save a workspace.

```bash
printf ".Rhistory\n.RData\n" > .gitignore
```
No output is expected when this command succeeds.

Add everything else and commit:

```bash
git add .gitignore environment.yml scripts/ results/ figures/ data/
git commit -m "R track: analysis scripts, results, and figures"
```
Output (the identifier and the numbers will differ; your branch may be called `main` or `master`):
```
[main (root-commit) 3f2a1c9] R track: analysis scripts, results, and figures
 37 files changed, 40977 insertions(+)
 ...
```

> **Note:** The practice data are small, so committing `data/` here is fine. In a real project, raw sequencing data are far too large for Git. Commit the scripts that download or make them, and a `README` that says where they came from, as [`data/README.md`](../data/README.md) does for this module.

> **Tip:** If your course work already lives in a GitHub repository from Module 3, you can copy `scripts/`, `results/`, and `figures/` into it instead, and push them as you learned there.

### 8) Check that the project reproduces from scratch

The real test of a script is whether it works on a clean start. Delete one output and regenerate it:

```bash
rm results/amplicon_by_condition.csv
Rscript scripts/amplicon_report.R
ls results/amplicon_by_condition.csv
```
Output (the script's report is printed first, as in Example 2):
```
results/amplicon_by_condition.csv
```

> **Warning:** `rm` deletes files permanently; there is no recycle bin. Only delete files your scripts can remake, never files in `data/`. Because the analysis is in a committed script, a deleted result is never a loss: you run the script again.

## Exercises

1) Edit `scripts/amplicon_report.R` so that the cut-off is 8,000 reads. Run it. How many samples are below the cut-off now?

2) Write a script `scripts/variant_report.R` that reads `data/ebola_variants.tsv`, labels transitions and transversions (Lesson 6), and prints the number of variants and the Ts/Tv ratio. Run it with `Rscript`.

3) Change `scripts/variant_report.R` so that it takes the variant file as a command-line argument, with the same safety check used in `coverage_report.R`. Test it with and without the argument.

4) Write a function `to_mb(bases)` that converts a number of bases to megabases, rounded to two decimal places. Test it on 20547945. Then use it inside `mutate()` on `stats`.

5) Challenge: Write a function `summarise_blast(path, min_pident)` that reads a BLAST `-outfmt 6` file, keeps hits with percent identity of at least `min_pident`, keeps the best hit per query, and returns the number of reads hitting each subject sequence. Test it on `data/acmv_blast.tsv` with `min_pident = 90` and `min_pident = 95`.

## Solutions

### Solution 1
Change the settings line to:
```r
min_reads  <- 8000
```
```bash
Rscript scripts/amplicon_report.R
```
Output:
```
# A tibble: 2 × 4
  condition n_samples n_passing mean_reads
  <chr>         <int>     <int>      <dbl>
1 Case              3         2       8460
2 Healthy           4         1       5381
Samples below 8000 reads: 4 
Saved results/amplicon_by_condition.csv and figures/amplicon_reads.png
```
Four samples are below 8,000 reads.

### Solution 2
```bash
nano scripts/variant_report.R
```
```r
# variant_report.R
# Count SNPs and calculate the transition/transversion ratio.
# Run from the r_course folder with:  Rscript scripts/variant_report.R

suppressPackageStartupMessages(library(tidyverse))

variant_file <- "data/ebola_variants.tsv"

variants <- read_tsv(variant_file,
                     col_names = c("chrom", "pos", "ref", "alt", "qual", "depth"),
                     show_col_types = FALSE) %>%
  mutate(change = paste0(ref, ">", alt),
         type = if_else(change %in% c("A>G", "G>A", "C>T", "T>C"),
                        "transition", "transversion"))

n_ts <- sum(variants$type == "transition")
n_tv <- sum(variants$type == "transversion")

cat("File:", variant_file, "\n")
cat("Variants:", nrow(variants), "\n")
cat("Ts/Tv:", round(n_ts / n_tv, 2), "\n")
```
```bash
Rscript scripts/variant_report.R
```
Output:
```
File: data/ebola_variants.tsv 
Variants: 559 
Ts/Tv: 5.21 
```

### Solution 3
Replace the `variant_file <- ...` line with:
```r
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1) {
  stop("Usage: Rscript scripts/variant_report.R <variant_file>")
}
variant_file <- args[1]
```
```bash
Rscript scripts/variant_report.R data/ebola_variants.tsv
Rscript scripts/variant_report.R
```
Output:
```
File: data/ebola_variants.tsv 
Variants: 559 
Ts/Tv: 5.21 
Error: Usage: Rscript scripts/variant_report.R <variant_file>
Execution halted
```

### Solution 4
In R:
```r
library(tidyverse)
to_mb <- function(bases) {
  round(bases / 1e6, 2)
}
to_mb(20547945)
stats <- read_tsv("data/read_stats.tsv", show_col_types = FALSE)
stats %>%
  mutate(total_mb = to_mb(total_bases)) %>%
  select(file, total_mb) %>%
  head(3)
```
Output (after the tidyverse start-up message):
```
[1] 20.55
# A tibble: 3 × 2
  file                      total_mb
  <chr>                        <dbl>
1 SRR1553607_1.fastq           20.6 
2 SRR1553607_2.fastq           20.6 
3 SRR11282407_Case.fastq.gz     3.01
```
The function works on a whole column at once, because the code inside it (`/` and `round()`) is vectorised. The tibble shows `20.6` because it rounds to three significant figures for display only; the stored value is still 20.55.

### Solution 5
```r
summarise_blast <- function(path, min_pident) {
  cols <- c("qseqid", "sseqid", "pident", "length", "mismatch", "gapopen",
            "qstart", "qend", "sstart", "send", "evalue", "bitscore")
  read_tsv(path, col_names = cols, show_col_types = FALSE) %>%
    filter(pident >= min_pident) %>%
    group_by(qseqid) %>%
    slice_max(bitscore, n = 1, with_ties = FALSE) %>%
    ungroup() %>%
    count(sseqid, name = "n_reads")
}
summarise_blast("data/acmv_blast.tsv", min_pident = 90)
summarise_blast("data/acmv_blast.tsv", min_pident = 95)
```
Output:
```
# A tibble: 2 × 2
  sseqid      n_reads
  <chr>         <int>
1 NC_001467.1      47
2 NC_001468.1      19
# A tibble: 1 × 2
  sseqid      n_reads
  <chr>         <int>
1 NC_001467.1      12
```
At 95% identity, every DNA-B read disappears, and only 12 DNA-A reads remain. The cut-off changes the answer a lot, so always report the cut-off you used. Notice also that `count()` drops a subject with no reads instead of reporting a zero.
