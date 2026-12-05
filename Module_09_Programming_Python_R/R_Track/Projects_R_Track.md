# Module 9 R Track — Projects

The exercises in each lesson practise one skill at a time. These projects ask you to **combine** them: to plan an analysis, write it as a script, produce tables and figures, and explain what they show. That is what real analysis work looks like.

Do the projects after you finish Lesson 7. Each project produces one R script that runs from start to finish with `Rscript`. Worked solutions are in [`Project_Solutions_R_Track.md`](Project_Solutions_R_Track.md). Try each project properly before you look at them.

## How to work on a project

1. **Read the whole brief first**, including the deliverables and the checklist at the end.
2. **Explore at the console.** Start R in `~/Bioinformatic_Fridays/r_course`, load the tidyverse, read the data, and try each step.
3. **Copy the lines that work into a script** in `scripts/`, using the layout from [Lesson 7](Lesson_7_Reusable_Scripts_and_Git_R_Track.md): header, packages, settings, read, wrangle, save, report.
4. **Run the script from a clean start** with `Rscript scripts/<name>.R`, and compare your numbers with the **checkpoints** in the brief.
5. **Answer the interpretation questions** in a short text file, `results/<project>_notes.md`. Write in full sentences, as you would in a lab report.
6. **Commit** the script, results, figures, and notes to your Git repository.

> **Note:** The checkpoints give a few key numbers so that you can check your work without an instructor. Your tables may have other columns, or be in a different order. That is fine, as long as the checkpoint numbers match.

| Project | Data | Main skills | Suggested time |
|---------|------|-------------|----------------|
| 1. Sequencing run QC report | `read_stats.tsv` | `mutate`, logical flags, `group_by`, bar charts | 1 to 1.5 hours |
| 2. Ebola virus gene report | `ebola_depth.tsv`, `ebola_variants.tsv`, `ebola_genes.tsv` | functions, `case_when`, joins, annotated plots | 2 to 3 hours |
| 3. Cassava virus screen | `acmv_blast.tsv`, `read_stats.tsv` | best hit per query, joins that keep zero counts | 1.5 to 2 hours |
| 4. Long-read yield and N50 | `long_read_lengths.tsv` | writing a function, cumulative sums, line plots | 1.5 to 2 hours |

> **Note:** Project 2 uses `data/ebola_genes.tsv`, which you downloaded in Lesson 1. If it is missing, rerun the download loop from [Lesson 1](Lesson_1_Getting_Started_R_Track.md), Worked Example 4.

---

## Project 1 — Sequencing Run QC Report

### Scenario

Your lab has received the 12 FASTQ files in `Training/`. Before anyone starts an analysis, your supervisor wants a one-page QC report: how much data there is for each file and each sequencing technology, and which files need a closer look.

### Data

`data/read_stats.tsv` (Lesson 3).

### Tasks

1. Read the table. Add these columns:
   - `sample`: the file name without `.fastq` or `.fastq.gz`. (Hint: `str_remove(file, "\\.fastq.*")`. The `\\.` means a literal dot.)
   - `total_mb`: total bases in megabases, rounded to two decimal places.
   - `low_quality`: TRUE when `mean_quality` is below 32.
   - `has_short_reads`: TRUE when `min_len` is below 50.
   - `flagged`: TRUE when **either** flag is TRUE. (Hint: `|` means "or".)
2. Put the two thresholds (32 and 50) in the settings section of your script, not inside the code further down.
3. Make a summary table with one row per `read_type`: number of files, total reads, total megabases, mean quality, mean GC, and the number of flagged files.
4. Make a horizontal bar chart of mean quality per file, coloured by read type, sorted from lowest to highest quality, with a dashed line at the quality threshold. (Hints: `reorder(sample, mean_quality)` sorts the bars; `coord_flip()` turns the chart sideways; `geom_hline()` draws the line.)
5. Make a second figure of GC content per file, with one panel per read type. (Hint: `facet_wrap(~ read_type, scales = "free_x")` lets each panel show only its own files.)
6. Save both tables to `results/` and both figures to `figures/`, with names that start with `project1_`.

### Deliverables

- `scripts/project1_qc_report.R`
- `results/project1_qc_per_file.csv` and `results/project1_qc_by_type.csv`
- `figures/project1_quality.png` and `figures/project1_gc.png`
- `results/project1_notes.md` with your answers to the questions below

### Checkpoints

- Total reads: 406,890 for `illumina_paired`, 46,902 for `illumina_single`, and 20,733 for `nanopore`.
- Total megabases: about 41.1, 19.7, and 28.2.
- Exactly **3** files are flagged: `SRR1553607_2`, `barcode57`, and `barcode58`.

### Interpretation questions

1. Why is `SRR1553607_2` flagged but `SRR1553607_1` is not? Is this a reason to discard the file? (Think about Lesson 4, Exercise 6.)
2. The two Nanopore barcodes are flagged for short reads. Would you remove reads below 50 bases before assembly? What tool from [Module 6](../../Module_06_Omics_QC_Trimming/README.md) could do that?
3. The GC content of the three technologies is very different (about 59%, 53%, and 45%). Give a biological reason.

### Stretch goals

- Change the thresholds to 30 and 100 and rerun. Which flags change?
- Add a column that ranks files by yield within each read type. (Hint: `group_by(read_type)` then `mutate(rank = rank(-total_mb))`.)

---

## Project 2 — Ebola Virus Gene Report

### Scenario

A collaborator wants to know which genes of the 2014 Sierra Leone Ebola virus (SRR1553607) have changed most since the 1976 reference (AF086833.2), and whether the sequencing depth was good enough across every gene to trust the calls.

### Data

- `data/ebola_depth.tsv` and `data/ebola_variants.tsv` (Lesson 6)
- `data/ebola_genes.tsv`: the coding region of each of the seven Ebola genes, taken from the GenBank record of AF086833.2. It has a header.

```bash
cat data/ebola_genes.tsv
```
Output:
```
gene	start	end	product
NP	470	2689	nucleoprotein
VP35	3129	4151	polymerase cofactor VP35
VP40	4479	5459	matrix protein VP40
GP	6039	8068	spike glycoprotein
VP30	8509	9375	minor nucleoprotein VP30
VP24	10345	11100	membrane-associated protein VP24
L	11581	18219	RNA polymerase L
```

### New tool: `case_when()`

`if_else()` chooses between two values. `case_when()` chooses among many. Each line is `condition ~ value`. R checks the lines in order and uses the first one that is TRUE. `.default` is the value when no line is TRUE. `between(x, a, b)` is TRUE when x is from a to b, inclusive.

```r
library(tidyverse)
size_class <- function(len) {
  case_when(
    len < 1000 ~ "short",
    between(len, 1000, 5000) ~ "medium",
    .default = "long"
  )
}
size_class(c(500, 2220, 6639))
```
Output:
```
[1] "short"  "medium" "long"
```

### Tasks

1. Write a function `assign_gene(pos)` that uses `case_when()` and the coordinates in `ebola_genes.tsv` to return the gene name for any genome position, or `"non-coding"` if the position is outside all seven genes.
2. Keep only variants with `qual >= 30` and `depth >= 10`. Add `gene`, `change`, and `type` (transition or transversion) columns.
3. Using `assign_gene()` on the depth table, calculate the mean depth and the percentage of positions at 10x or more for each gene.
4. Count the SNPs, transitions, and transversions for each gene.
5. Join everything onto the gene table. Add `length` (end minus start plus one) and `snps_per_kb` (SNPs divided by length, times 1,000). Sort by `snps_per_kb`.
6. Make a bar chart of SNPs per kb for each gene.
7. Make a genome overview figure: the coverage line, with the coding regions shaded and the SNPs marked. (Hints: `annotate("rect", xmin = genes$start, xmax = genes$end, ymin = -Inf, ymax = Inf, alpha = 0.15)` shades regions. `geom_point(data = variants, aes(x = pos, y = 0), shape = 124)` draws a small vertical tick for each SNP. A layer can use a different table from the rest of the plot through its `data` argument.)

### Deliverables

- `scripts/project2_ebola_genes.R`
- `results/project2_ebola_genes.csv`
- `figures/project2_snp_density.png` and `figures/project2_genome_overview.png`
- `results/project2_notes.md`

### Checkpoints

- 437 SNPs pass the filters, with an overall Ts/Tv of 5.83.
- L has the most SNPs (149). NP has the highest density (about 25.2 SNPs per kb), closely followed by GP (about 25.1).
- VP35 has 12 SNPs, all of them transitions.
- Every gene has at least 93% of its positions at 10x or more.

### Interpretation questions

1. Which genes are the most and the least variable per kb? GP encodes the surface glycoprotein that antibodies target. Why might it be expected to change faster?
2. Look at the genome overview figure. Where do the coverage dips fall, relative to the shaded genes? Suggest a reason. (Ebola virus makes a separate mRNA for each gene.)
3. Is the depth good enough to trust the variant calls in every gene? Use your `pct_10x` column in your answer.

### Stretch goals

- Instead of typing the coordinates into `case_when()`, make `assign_gene()` use the `genes` table, so it still works if the table changes. (Hint: loop over the rows of `genes` with `for (i in seq_len(nrow(genes)))`.)
- Calculate Ts/Tv for each gene. Which genes have too few transversions for the ratio to mean much?

---

## Project 3 — Cassava Virus Screen

### Scenario

Three cassava leaf samples were sequenced on a Nanopore device. The plant pathologist wants to know which samples contain African cassava mosaic virus (ACMV), how much viral sequence each has, and whether both genome segments (DNA-A and DNA-B) are present.

### Data

`data/acmv_blast.tsv` (BLAST `-outfmt 6`, no header; Lesson 6) and `data/read_stats.tsv`.

### Tasks

1. Read the BLAST table with the 12 standard column names.
2. Remove alignments shorter than 100 bases. Short alignments are more likely to be chance matches. Put the cut-off in your settings section.
3. Keep the best hit per read. Add `sample` and `segment` columns.
4. Make a table with **one row per Nanopore sample**, including samples with **no** hits. It should show: total reads, ACMV reads, DNA-A reads, DNA-B reads, mean percent identity, and the percentage of reads that are viral.
   - Hint: start from the table of totals (from `read_stats.tsv`) and `left_join()` the per-sample counts onto it. Samples with no hits get `NA`. Turn those `NA` counts into 0 with `replace_na()`: `mutate(across(c(acmv_reads, dna_a, dna_b), ~ replace_na(.x, 0)))`.
5. Add a `call` column: `"ACMV detected"` if a sample has at least 10 viral reads, otherwise `"not detected"`.
6. Make a scatter plot of alignment length against percent identity for the best hits, coloured by segment, with one panel per sample.
7. Make a bar chart of the number of reads per segment for each sample. (Hint: `geom_col(position = "dodge")` puts the bars side by side instead of stacking them.)

### Deliverables

- `scripts/project3_acmv_screen.R`
- `results/project3_acmv_screen.csv`
- `figures/project3_hits.png` and `figures/project3_segments.png`
- `results/project3_notes.md`

### Checkpoints

- After the length filter and best-hit step, 67 reads remain: 26 from `barcode57` and 41 from `barcode58`.
- `barcode57`: 23 DNA-A and 3 DNA-B reads. `barcode58`: 17 DNA-A and 24 DNA-B reads.
- `sample3` appears in your table with 0 ACMV reads and `call` = `"not detected"`.

### Interpretation questions

1. Which samples would you report as ACMV-positive? How confident are you, given that fewer than 0.5% of reads are viral?
2. The two positive samples have very different DNA-A to DNA-B ratios. Suggest two possible reasons, one biological and one technical.
3. The mean identity to the reference is about 92 to 94%. Reads from current Nanopore chemistry and basecallers, like these, are typically about 99% accurate. What does that suggest about the virus in these samples compared with the Kenyan reference isolate?
4. Why is it important that `sample3` appears in the table with a zero, rather than being missing?

### Stretch goals

- Rerun with a minimum length of 200. How do the counts change? Is the "detected" call robust?
- Add a column with the best (highest) percent identity in each sample.

---

## Project 4 — Long-Read Yield and N50

### Scenario

Before assembling the Nanopore data (as in [Module 7](../../Module_07_Genome_Assembly/README.md)), you want to compare the three runs: how many bases each produced, and how long the reads are. The standard summary for long-read length is [N50](../../GLOSSARY.md#n50).

### What N50 means

Sort all reads from longest to shortest and add up their lengths as you go. N50 is the length of the read at which the running total first reaches **half** of all the bases. Half of all sequenced bases are in reads this long or longer.

For example, take seven reads of lengths 2, 3, 4, 5, 6, 8, and 10 (38 bases in total). Sorted from longest: 10, 8, 6, and so on. The running total is 10, 18, then 24. The total first reaches half (19) at the read of length 6, so N50 = 6.

### Data

`data/long_read_lengths.tsv` (Lesson 3; one row per read).

### Tasks

1. Write a function `n50(x)` that returns the N50 of a numeric vector `x`. You need three steps: sort `x` from largest to smallest (`sort(x, decreasing = TRUE)`); find where the running total (`cumsum()`) reaches half the total (`sum(x) / 2`); return the first such length. Test it: `n50(c(2, 3, 4, 5, 6, 8, 10))` must return 6.
2. For each sample, calculate: number of reads, yield in megabases, median read length, N50, longest read, the percentage of reads at least 1,000 bases long, and median read quality.
3. Make a **cumulative yield** plot. For each sample, sort reads from longest to shortest and calculate the running total of bases in megabases. Plot it against read length (log scale), with one line per sample and a dashed vertical line at each sample's N50. (Hints: `arrange(desc(read_length), .by_group = TRUE)` after `group_by(sample)`; `mutate(cumulative_mb = cumsum(read_length) / 1e6)`; `geom_vline(data = <your summary table>, aes(xintercept = n50, colour = sample))`.)
4. Save the summary table and the figure.

### Deliverables

- `scripts/project4_long_read_yield.R`
- `results/project4_long_read_yield.csv`
- `figures/project4_cumulative_yield.png`
- `results/project4_notes.md`

### Checkpoints

- `n50(c(2, 3, 4, 5, 6, 8, 10))` returns 6, and `n50(c(100, 100, 100, 100, 1000))` returns 1000.
- N50: 3,068 for `barcode57`, 3,236 for `barcode58`, and 1,160 for `sample3`.
- Yield: about 12.2, 13.6, and 2.45 Mb.

### Interpretation questions

1. All three samples have a median read length near 650 bases, but very different N50 values. Explain how that can happen.
2. Why do long-read assemblers care more about N50 than about the median read length?
3. In the second checkpoint example, one read of 1,000 bases holds more than half of all the bases. What does that tell you about how N50 behaves when a run has a few very long reads?
4. Which run would you choose for a de novo assembly, and why?

### Stretch goals

- Calculate N90 as well (the length at which the running total reaches 90%). Generalise your function to `nxx(x, fraction)`, so that `nxx(x, 0.5)` is N50.
- Compare your N50 values with the output of a dedicated tool, such as `seqkit stats -a` or NanoStat, if one is installed in your conda environment.

---

## Self-assessment checklist

Use this list for every project before you call it finished. In a facilitated course, your facilitator will use the same list.

- [ ] The script runs from start to finish with `Rscript scripts/<name>.R` in a fresh terminal, with no errors.
- [ ] The script has a header comment that says what it does and how to run it.
- [ ] All file names and thresholds are in a settings section near the top.
- [ ] Every checkpoint number matches.
- [ ] Every figure has a title, axis labels with units, and a legend title, and log scales are labelled as such.
- [ ] Nothing in `data/` was changed, and all outputs are in `results/` or `figures/`.
- [ ] The notes file answers every interpretation question in full sentences, using numbers from your results.
- [ ] Everything is committed to Git with a clear commit message.
