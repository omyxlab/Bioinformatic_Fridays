# Lesson 6 — Analysing Bioinformatics Tool Outputs in R

## Learning Objectives
- Calculate mean depth and the percentage of a genome covered at 10x from `samtools depth` output
- Plot coverage along a genome and find low-coverage regions with windowed averages
- Classify variants as transitions or transversions and calculate the Ts/Tv ratio
- Filter variants by quality and depth, and plot where they fall along the genome
- Read BLAST tabular output, keep the best hit per query, and summarise hits per sample
- Turn each analysis into a short, saved result: a table and a figure

## Conceptual Overview

The first five lessons taught the tools. This lesson applies them to the three kinds of output you meet most often in a sequencing project. Each one follows the same recipe:

```
read the file  ->  check it  ->  calculate a few key numbers  ->  plot  ->  save
(read_tsv,         (glimpse,       (mutate, filter,               (ggplot)   (write_csv,
 col_names)         nrow)           group_by, summarise)                       ggsave)
```

None of the three files has a header, so you supply the column names each time (Lesson 3).

### Part A: coverage

`samtools depth -a` reports, for every position in the reference, how many reads cover it. This is the [coverage](../../GLOSSARY.md#coverage), or depth, at that position. Two summary numbers matter:

- **Mean depth**: the average over all positions. It tells you how much data you have.
- **Breadth of coverage at 10x**: the percentage of positions covered by at least 10 reads. It tells you how much of the genome you can call variants on with confidence. A genome can have a good mean depth and still have gaps.

The data here come from mapping the Ebola reads of SRR1553607 to the 1976 Mayinga reference genome `AF086833.2`, which is 18,959 bases long.

### Part B: variants

A [SNP](../../GLOSSARY.md#snp) changes one base for another. There are two kinds of change:

```
Transition:   purine <-> purine      A <-> G
              pyrimidine <-> pyrimidine   C <-> T

Transversion: purine <-> pyrimidine  A <-> C, A <-> T, G <-> C, G <-> T
```

There are twice as many possible transversions as transitions. Mutation processes favour [transitions](../../GLOSSARY.md#transition), though, so in real data the **Ts/Tv ratio** (transitions divided by [transversions](../../GLOSSARY.md#transversion)) is usually well above 0.5. For human whole genomes it is about 2.0 to 2.1. A ratio near 0.5 suggests that many of the calls are random errors rather than real mutations. Ts/Tv is therefore a quick quality check on a set of variant calls.

The variants here are differences between the 2014 Sierra Leone sample and the 1976 reference: almost four decades of virus evolution.

### Part C: BLAST hits

BLAST tabular output (`-outfmt 6`) has one row per **hit**: a match between a query sequence and a database sequence. One query can hit several database sequences, so the usual first step is to keep each query's **best hit**, the one with the highest bit score.

Here, every Nanopore read from the three long-read files was searched against the two genome segments of African cassava mosaic virus (ACMV): DNA-A (`NC_001467.1`) and DNA-B (`NC_001468.1`). Most reads come from the cassava plant itself, so most reads have no hit at all. The question is how many reads come from the virus, and from which segment.

The 12 columns of `-outfmt 6` are:

| Column | Meaning |
|--------|---------|
| `qseqid` | Query (read) name |
| `sseqid` | Subject (database sequence) name |
| `pident` | [Percent identity](../../GLOSSARY.md#percent-identity) of the aligned part |
| `length` | Alignment length |
| `mismatch`, `gapopen` | Number of mismatches and gap openings |
| `qstart`, `qend` | Where the alignment starts and ends in the query |
| `sstart`, `send` | Where it starts and ends in the subject |
| `evalue` | [E-value](../../GLOSSARY.md#e-value): smaller is better |
| `bitscore` | Bit score: larger is better |

## Worked Examples

Start R in the project folder and load the tidyverse:

```bash
cd ~/Bioinformatic_Fridays/r_course
conda activate r-data
R
```
```r
library(tidyverse)
```

### Part A: Coverage

### 1) Read the depth file and summarise it

```r
depth <- read_tsv("data/ebola_depth.tsv",
                  col_names = c("chrom", "pos", "depth"),
                  show_col_types = FALSE)
depth %>%
  summarise(genome_length = n(),
            mean_depth = mean(depth),
            median_depth = median(depth),
            max_depth = max(depth))
```
Output:
```
# A tibble: 1 × 4
  genome_length mean_depth median_depth max_depth
          <int>      <dbl>        <dbl>     <dbl>
1         18959       23.1           23        58
```

### 2) Calculate breadth of coverage

`mean(depth >= 10)` uses the trick from Lesson 2: a TRUE/FALSE column averages to the **fraction** of TRUE values. Multiply by 100 to get a percentage.

```r
depth %>%
  summarise(pct_covered = 100 * mean(depth > 0),
            pct_10x = 100 * mean(depth >= 10))
```
Output:
```
# A tibble: 1 × 2
  pct_covered pct_10x
        <dbl>   <dbl>
1        99.0    90.8
```

So 99% of the genome has at least one read, and about 91% has at least 10.

### 3) Find where the zero-coverage positions are

Are the uncovered positions scattered, or in one place? Filter them and look at their range:

```r
depth %>%
  filter(depth == 0) %>%
  summarise(n_positions = n(),
            first = min(pos),
            last = max(pos))
```
Output:
```
# A tibble: 1 × 3
  n_positions first  last
        <int> <dbl> <dbl>
1         195     1 18959
```

That range covers the whole genome, which is not very informative on its own. Split the positions into the first and second halves of the genome:

```r
depth %>%
  filter(depth == 0) %>%
  mutate(half = if_else(pos < 9500, "first half", "second half")) %>%
  group_by(half) %>%
  summarise(n_positions = n(), from = min(pos), to = max(pos))
```
Output:
```
# A tibble: 2 × 4
  half        n_positions  from    to
  <chr>             <int> <dbl> <dbl>
1 first half           85     1    85
2 second half         110 18850 18959
```

All the zero-coverage positions are at the two **ends** of the genome: positions 1 to 85 and 18,850 to 18,959. That is normal. Reads struggle to map at the very ends of a reference, and the ends of a virus genome are often not well sequenced.

### 4) Plot coverage along the genome

`geom_line()` joins the depth values in order of position. `geom_hline()` adds a horizontal reference line at 10x.

```r
p <- ggplot(depth, aes(x = pos, y = depth)) +
  geom_line(linewidth = 0.3) +
  geom_hline(yintercept = 10, linetype = "dashed", colour = "red") +
  labs(title = "Coverage of SRR1553607 across the Ebola virus genome",
       subtitle = "Reference AF086833.2; dashed line marks 10x depth",
       x = "Genome position (bases)", y = "Read depth") +
  theme_bw()
ggsave("figures/ebola_coverage.png", p, width = 9, height = 4, dpi = 150)
```
No output is expected when this command succeeds.

![Coverage line plot along the Ebola genome with a dashed 10x line](images/ebola_coverage.png)

### 5) Average the depth in windows

A per-base plot is noisy. A common way to summarise it is to average the depth in fixed **windows**, here 500 bases each. `%/%` is whole-number division. `(pos - 1) %/% 500` gives 0 for positions 1 to 500, 1 for 501 to 1,000, and so on. Multiplying by 500 and adding 1 turns that into the start position of each window.

```r
windows <- depth %>%
  mutate(window_start = ((pos - 1) %/% 500) * 500 + 1) %>%
  group_by(window_start) %>%
  summarise(mean_depth = mean(depth))
windows
```
Output:
```
# A tibble: 38 × 2
   window_start mean_depth
          <dbl>      <dbl>
 1            1       13.8
 2          501       36.0
 3         1001       32.4
 4         1501       34.2
 5         2001       16.6
 6         2501       20.1
 7         3001       28.0
 8         3501       24.6
 9         4001       13.5
10         4501       25.8
# ℹ 28 more rows
```

Which three windows have the lowest coverage? `slice_min()` keeps the rows with the smallest values.

```r
windows %>% slice_min(mean_depth, n = 3)
```
Output:
```
# A tibble: 3 × 2
  window_start mean_depth
         <dbl>      <dbl>
1        18501       6.23
2         9501      11.0 
3        11001      11.7 
```

The last window, at the very end of the genome, is the weakest. Two internal windows also dip close to 10x. Any variant calls in those regions deserve a closer look.

### 6) Save the coverage summary

```r
write_csv(windows, "results/ebola_coverage_windows.csv")
```
No output is expected when this command succeeds.

### Part B: Variants

### 7) Read the variant table

```r
variants <- read_tsv("data/ebola_variants.tsv",
                     col_names = c("chrom", "pos", "ref", "alt", "qual", "depth"),
                     show_col_types = FALSE)
nrow(variants)
```
Output:
```
[1] 559
```

### 8) Count each kind of base change

`count()` with two columns counts each combination. `sort = TRUE` puts the most common first.

```r
variants %>% count(ref, alt, sort = TRUE)
```
Output:
```
# A tibble: 11 × 3
   ref   alt       n
   <chr> <chr> <int>
 1 T     C       132
 2 C     T       124
 3 A     G       107
 4 G     A       106
 5 A     C        22
 6 C     A        16
 7 A     T        13
 8 T     G        13
 9 T     A        12
10 G     T         9
11 G     C         5
```

The four most common changes (T>C, C>T, A>G, G>A) are all transitions.

### 9) Classify each variant and calculate Ts/Tv

Make a `change` column such as `A>G`, then label each change. `%in%` tests whether a value is in a list.

```r
variants <- variants %>%
  mutate(change = paste0(ref, ">", alt),
         type = if_else(change %in% c("A>G", "G>A", "C>T", "T>C"),
                        "transition", "transversion"))
variants %>% count(type)
```
Output:
```
# A tibble: 2 × 2
  type             n
  <chr>        <int>
1 transition     469
2 transversion    90
```

Now divide one count by the other. `sum(type == "transition")` counts the transitions, using the trick from Lesson 2.

```r
variants %>%
  summarise(ts = sum(type == "transition"),
            tv = sum(type == "transversion"),
            ts_tv = ts / tv)
```
Output:
```
# A tibble: 1 × 3
     ts    tv ts_tv
  <int> <int> <dbl>
1   469    90  5.21
```

A Ts/Tv of about 5 is high, and typical of comparisons between related RNA virus genomes. It is strong evidence that these are real mutations, not random sequencing errors, which would give a ratio near 0.5.

> **Note:** This simple classification assumes that every variant is a single-base change. That is true for this file. If your file contains [indels](../../GLOSSARY.md#indel), such as `ref = "AT"` and `alt = "A"`, filter them out first with `filter(nchar(ref) == 1, nchar(alt) == 1)`.

### 10) Filter to confident variants

Low-depth calls are less reliable. Keep variants with quality of at least 30 and depth of at least 10, and check that Ts/Tv stays high:

```r
good <- variants %>% filter(qual >= 30, depth >= 10)
good %>%
  summarise(n_variants = n(),
            ts_tv = sum(type == "transition") / sum(type == "transversion"))
```
Output:
```
# A tibble: 1 × 2
  n_variants ts_tv
       <int> <dbl>
1        437  5.83
```

### 11) Plot the variants along the genome

```r
p <- ggplot(variants, aes(x = pos, y = qual, colour = type)) +
  geom_point(alpha = 0.7) +
  labs(title = "SNPs in SRR1553607 compared with the 1976 Ebola reference",
       x = "Genome position (bases)", y = "Variant quality (QUAL)",
       colour = "Type") +
  theme_bw()
ggsave("figures/ebola_variants.png", p, width = 9, height = 4, dpi = 150)
```
No output is expected when this command succeeds.

![Variant quality along the Ebola genome, coloured by transition or transversion](images/ebola_variants.png)

Most variants sit along a ceiling of quality near 225, the highest value bcftools reports. The low-quality calls cluster near positions 4,300, 9,500, and 11,400. Those are the same regions where the windowed coverage dipped in Example 5. Low depth gives low confidence.

### 12) Plot the spectrum of base changes

```r
p <- ggplot(variants, aes(x = change, fill = type)) +
  geom_bar() +
  labs(title = "Base changes in SRR1553607",
       x = "Reference > alternative base", y = "Number of SNPs", fill = "Type") +
  theme_bw()
ggsave("figures/ebola_base_changes.png", p, width = 7, height = 4, dpi = 150)
write_csv(good, "results/ebola_good_variants.csv")
```
No output is expected when this command succeeds.

### Part C: BLAST hits

### 13) Read the BLAST table

```r
blast_cols <- c("qseqid", "sseqid", "pident", "length", "mismatch", "gapopen",
                "qstart", "qend", "sstart", "send", "evalue", "bitscore")
blast <- read_tsv("data/acmv_blast.tsv", col_names = blast_cols,
                  show_col_types = FALSE)
blast %>% select(qseqid, sseqid, pident, length, evalue, bitscore)
```
Output:
```
# A tibble: 81 × 6
   qseqid             sseqid      pident length   evalue bitscore
   <chr>              <chr>        <dbl>  <dbl>    <dbl>    <dbl>
 1 barcode57_read14   NC_001468.1   92.2    154 4.81e-60      219
 2 barcode57_read14   NC_001467.1   91.6    154 2.24e-58      213
 3 barcode57_read256  NC_001467.1   92.3    117 1.85e-43      163
 4 barcode57_read608  NC_001467.1   96.2    106 6.56e-47      172
 5 barcode57_read744  NC_001467.1   91.5    117 1.48e-41      158
 6 barcode57_read805  NC_001467.1   94.4    214 6.26e-92      327
 7 barcode57_read911  NC_001467.1   92.4    105 4.19e-39      147
 8 barcode57_read1002 NC_001467.1   93.1    116 4.19e-44      169
 9 barcode57_read1521 NC_001467.1   93.4    213 5.22e-88      315
10 barcode57_read1817 NC_001467.1   92.3    117 6.36e-43      163
# ℹ 71 more rows
```

The first read, `barcode57_read14`, hits **both** segments: `NC_001468.1` (DNA-B) and `NC_001467.1` (DNA-A). DNA-A and DNA-B share a short "common region" of nearly identical sequence, so a read from that region matches both.

### 14) Count hits and queries

`n_distinct()` counts unique values. There are more hits than reads, because some reads hit both segments.

```r
nrow(blast)
n_distinct(blast$qseqid)
```
Output:
```
[1] 81
[1] 76
```

### 15) Keep the best hit per read

Group by read, then keep the row with the highest bit score in each group. `with_ties = FALSE` keeps exactly one row even if two hits score the same. Always `ungroup()` after you have finished with the groups.

```r
best <- blast %>%
  group_by(qseqid) %>%
  slice_max(bitscore, n = 1, with_ties = FALSE) %>%
  ungroup()
nrow(best)
```
Output:
```
[1] 76
```

Now there is one row per read: 76 reads with a viral hit.

### 16) Add sample and segment names

The sample is the part of the read name before `_read`. The segment name is easier to read than the accession number.

```r
best <- best %>%
  mutate(sample = str_remove(qseqid, "_read.*"),
         segment = if_else(sseqid == "NC_001467.1", "DNA-A", "DNA-B"))
best %>% count(sample, segment)
```
Output:
```
# A tibble: 4 × 3
  sample    segment     n
  <chr>     <chr>   <int>
1 barcode57 DNA-A      26
2 barcode57 DNA-B       4
3 barcode58 DNA-A      21
4 barcode58 DNA-B      25
```

`sample3` does not appear at all: none of its reads hit ACMV.

### 17) Express viral reads as a percentage of all reads

Join the counts to the total read numbers from `read_stats.tsv`. The file names need `.fastq` removed to match the sample names.

```r
totals <- read_tsv("data/read_stats.tsv", show_col_types = FALSE) %>%
  filter(read_type == "nanopore") %>%
  mutate(sample = str_remove(file, ".fastq")) %>%
  select(sample, num_reads)
viral <- best %>%
  count(sample, name = "acmv_reads") %>%
  left_join(totals, by = "sample") %>%
  mutate(pct_acmv = round(100 * acmv_reads / num_reads, 2))
viral
```
Output:
```
# A tibble: 2 × 4
  sample    acmv_reads num_reads pct_acmv
  <chr>          <int>     <dbl>    <dbl>
1 barcode57         30      8567     0.35
2 barcode58         46      9196     0.5 
```

Less than 1% of the reads are viral. That is typical for an infected plant sample, and it is why [host contamination](../../GLOSSARY.md#host-contamination) removal matters in [Module 7](../../Module_07_Genome_Assembly/README.md).

### 18) Plot the identity of the best hits

```r
p <- ggplot(best, aes(x = pident)) +
  geom_histogram(binwidth = 1, boundary = 0) +
  facet_wrap(~ segment) +
  labs(title = "Percent identity of best BLAST hits to ACMV",
       x = "Percent identity", y = "Number of reads") +
  theme_bw()
ggsave("figures/acmv_identity.png", p, width = 7, height = 4, dpi = 150)
write_csv(viral, "results/acmv_reads_per_sample.csv")
```
No output is expected when this command succeeds.

Most hits are 90 to 95% identical to the reference. That is lower than you would expect if the sample virus were the reference strain itself (close to 100%, allowing for Nanopore errors). It suggests that the virus in these samples is a related ACMV isolate, not the exact Kenyan reference. Questions like this lead into phylogenetics in [Module 10](../../Module_10_Phylogenetics/README.md).

## Exercises

These exercises continue from the objects created in the worked examples (`depth`, `windows`, `variants`, `good`, `blast`, `best`).

1) What percentage of the Ebola genome is covered by at least **20** reads? And by at least **30**?

2) How many 500-base windows have a mean depth below 15? List their start positions.

3) How many variants have a depth below 10? What is their Ts/Tv ratio? Compare it with the ratio for `good`. What does the difference suggest?

4) Which ten variants have the highest depth? Show `pos`, `change`, `qual`, and `depth`.

5) Using `best`, find the mean, minimum, and maximum percent identity for each segment.

6) Challenge: Make a plot that shows **where** on the ACMV genome segments the reads align. Use `best`, put `sstart` on the x-axis, and use `facet_wrap(~ segment)`. A histogram with `binwidth = 100` works well. Are the hits spread evenly along the segments, or concentrated in certain regions?

## Solutions

### Solution 1
```r
depth %>%
  summarise(pct_20x = 100 * mean(depth >= 20),
            pct_30x = 100 * mean(depth >= 30))
```
Output:
```
# A tibble: 1 × 2
  pct_20x pct_30x
    <dbl>   <dbl>
1    62.1    27.4
```
About 62% of the genome reaches 20x, but only about 27% reaches 30x. Mean depth alone (23x) hides this.

### Solution 2
```r
windows %>%
  filter(mean_depth < 15)
```
Output:
```
# A tibble: 6 × 2
  window_start mean_depth
         <dbl>      <dbl>
1            1      13.8 
2         4001      13.5 
3         9501      11.0 
4        11001      11.7 
5        12501      14.2 
6        18501       6.23
```

### Solution 3
```r
variants %>%
  filter(depth < 10) %>%
  summarise(n_variants = n(),
            ts_tv = sum(type == "transition") / sum(type == "transversion"))
```
Output:
```
# A tibble: 1 × 2
  n_variants ts_tv
       <int> <dbl>
1        122  3.69
```
The low-depth variants have a lower Ts/Tv than the confident set. That suggests that some of them are errors. It is still well above 0.5, though, so many of them are probably real variants with too few reads to be confident about.

### Solution 4
```r
variants %>%
  arrange(desc(depth)) %>%
  select(pos, change, qual, depth) %>%
  head(10)
```
Output:
```
# A tibble: 10 × 4
     pos change  qual depth
   <dbl> <chr>  <dbl> <dbl>
 1  1094 C>T     225.    46
 2 15189 A>G     228.    43
 3  1108 C>T     225.    41
 4 16597 G>A     225.    39
 5  6161 C>T     225.    38
 6 13503 A>G     225.    38
 7  6500 T>C     225.    37
 8 15441 T>C     225.    36
 9  1141 G>A     228.    35
10  6476 G>A     225.    35
```
`slice_max(variants, depth, n = 10)` gives the same rows, but it may return more than ten if several rows tie on depth.

### Solution 5
```r
best %>%
  group_by(segment) %>%
  summarise(n_reads = n(),
            mean_pident = round(mean(pident), 1),
            min_pident = min(pident),
            max_pident = max(pident))
```
Output:
```
# A tibble: 2 × 5
  segment n_reads mean_pident min_pident max_pident
  <chr>     <int>       <dbl>      <dbl>      <dbl>
1 DNA-A        47        94.1       90.5       98.8
2 DNA-B        29        91.1       86.4       94.9
```

### Solution 6
```r
p <- ggplot(best, aes(x = sstart)) +
  geom_histogram(binwidth = 100, boundary = 0) +
  facet_wrap(~ segment) +
  labs(title = "Where reads align on the ACMV segments",
       x = "Start position of the hit on the segment (bases)",
       y = "Number of reads") +
  theme_bw()
ggsave("figures/acmv_hit_positions.png", p, width = 8, height = 4, dpi = 150)
```
No output is expected when this command succeeds.

![Histogram of hit start positions on ACMV DNA-A and DNA-B](images/acmv_hit_positions.png)

The hits are not spread evenly. They pile up in a few regions of each segment. With only a few dozen viral reads, coverage of a virus genome is patchy. Check the plot together with the identity values: a pile-up at one position can also come from a region shared with the host or with the other segment.
