# Module 9 R Track — Project Solutions

These are worked solutions to the four projects in [`Projects_R_Track.md`](Projects_R_Track.md). Each one is a complete script that you can run from `~/Bioinformatic_Fridays/r_course` with `Rscript`, followed by its output, its figures, and model answers to the interpretation questions.

> **Note:** There is more than one correct way to write each script. If your numbers match the checkpoints and your figures show the same patterns, your solution is correct, even if your code looks different. Compare your approach with these to learn other ways of doing things, not to copy them.

---

## Project 1 — Sequencing Run QC Report

### Script: `scripts/project1_qc_report.R`

```r
# project1_qc_report.R
# Project 1: a quality-control report for every FASTQ file in Training/.
# Run from the r_course folder with:  Rscript scripts/project1_qc_report.R

suppressPackageStartupMessages(library(tidyverse))

# ---- Settings ---------------------------------------------------------------
stats_file  <- "data/read_stats.tsv"
min_quality <- 32    # flag files whose mean base quality is below this
min_length  <- 50    # flag files that contain reads shorter than this

# ---- Read -------------------------------------------------------------------
stats <- read_tsv(stats_file, show_col_types = FALSE)

# ---- Wrangle ----------------------------------------------------------------
qc <- stats %>%
  mutate(sample = str_remove(file, "\\.fastq.*"),
         total_mb = round(total_bases / 1e6, 2),
         low_quality = mean_quality < min_quality,
         has_short_reads = min_len < min_length,
         flagged = low_quality | has_short_reads) %>%
  select(sample, read_type, num_reads, total_mb, mean_len,
         mean_quality, gc_percent, low_quality, has_short_reads, flagged)

by_type <- qc %>%
  group_by(read_type) %>%
  summarise(n_files = n(),
            total_reads = sum(num_reads),
            total_mb = sum(total_mb),
            mean_quality = round(mean(mean_quality), 1),
            mean_gc = round(mean(gc_percent), 1),
            n_flagged = sum(flagged))

# ---- Save -------------------------------------------------------------------
write_csv(qc, "results/project1_qc_per_file.csv")
write_csv(by_type, "results/project1_qc_by_type.csv")

p1 <- ggplot(qc, aes(x = reorder(sample, mean_quality), y = mean_quality,
                     fill = read_type)) +
  geom_col() +
  geom_hline(yintercept = min_quality, linetype = "dashed") +
  coord_flip() +
  labs(title = "Mean base quality per FASTQ file",
       subtitle = paste0("Dashed line: flagging threshold of Q", min_quality),
       x = NULL, y = "Mean Phred quality", fill = "Read type") +
  theme_bw()
ggsave("figures/project1_quality.png", p1, width = 8, height = 5, dpi = 150)

p2 <- ggplot(qc, aes(x = sample, y = gc_percent, fill = read_type)) +
  geom_col() +
  facet_wrap(~ read_type, scales = "free_x") +
  labs(title = "GC content per FASTQ file",
       x = NULL, y = "GC content (%)", fill = "Read type") +
  theme_bw() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1),
        legend.position = "none")
ggsave("figures/project1_gc.png", p2, width = 9, height = 4, dpi = 150)

# ---- Report -----------------------------------------------------------------
print(by_type)
cat("\nFlagged files:\n")
qc %>%
  filter(flagged) %>%
  select(sample, mean_quality, low_quality, has_short_reads) %>%
  print()
```

### Running it

```bash
Rscript scripts/project1_qc_report.R
```
Output:
```
# A tibble: 3 × 7
  read_type       n_files total_reads total_mb mean_quality mean_gc n_flagged
  <chr>             <int>       <dbl>    <dbl>        <dbl>   <dbl>     <int>
1 illumina_paired       2      406890     41.1         32.1    59           1
2 illumina_single       7       46902     19.7         44.3    53           0
3 nanopore              3       20733     28.2         32.5    45.2         2

Flagged files:
# A tibble: 3 × 4
  sample       mean_quality low_quality has_short_reads
  <chr>               <dbl> <lgl>       <lgl>          
1 SRR1553607_2         30.8 TRUE        FALSE          
2 barcode57            30.9 TRUE        TRUE           
3 barcode58            32.1 FALSE       TRUE           
```

![Mean base quality per file](images/project1_quality.png)

### Notes on the code

- `reorder(sample, mean_quality)` orders the bars by quality instead of alphabetically, so the files that need attention sit together at one end.
- `x = NULL` in `labs()` removes an axis title that adds nothing, because the file names explain themselves.
- `legend.position = "none"` removes the legend from the GC figure, because the panel titles already show the read type.

### Model answers

1. `SRR1553607_2` (mean Q30.8) is the second read of each pair. On Illumina instruments, the second read is sequenced after the first and its quality is usually lower. `SRR1553607_1` (Q33.4) is just above the threshold. A mean of Q30.8 is still good: Q30 means 1 error in 1,000 bases. This is a reason to look at the per-base quality plot in FastQC, and perhaps to trim the read ends, not to discard the file.
2. Yes. Reads of a few bases (the shortest is 3 bases in `barcode57`) carry no useful information for assembly and can cause problems. A length filter removes them: for short reads, `fastp --length_required` (see [Module 6](../../Module_06_Omics_QC_Trimming/README.md)), and for long reads, a long-read filter such as Filtlong or chopper. The cut-off for long reads is usually much higher than 50, for example 200 or 500 bases.
3. Each technology sequenced different material, and different organisms and genes have characteristic GC content. SRR1553607 comes from a clinical Ebola sample: only about 1.4% of its reads map to the Ebola genome, and most of the rest come from the human host. The 16S files are copies of one region of a bacterial gene. The Nanopore files are mostly cassava plant DNA. GC content is therefore a quick check that a file contains what you expect. Notice also that `barcode57` (49.1%) and `barcode58` (38.8%) differ by 10 points despite coming from the same kind of sample. That difference is worth investigating.

---

## Project 2 — Ebola Virus Gene Report

### Script: `scripts/project2_ebola_genes.R`

```r
# project2_ebola_genes.R
# Project 2: coverage and variants in each Ebola virus gene.
# Run from the r_course folder with:  Rscript scripts/project2_ebola_genes.R

suppressPackageStartupMessages(library(tidyverse))

# ---- Settings ---------------------------------------------------------------
depth_file   <- "data/ebola_depth.tsv"
variant_file <- "data/ebola_variants.tsv"
gene_file    <- "data/ebola_genes.tsv"
min_qual     <- 30
min_depth    <- 10

# ---- Read -------------------------------------------------------------------
genes <- read_tsv(gene_file, show_col_types = FALSE)
depth <- read_tsv(depth_file, col_names = c("chrom", "pos", "depth"),
                  show_col_types = FALSE)
variants <- read_tsv(variant_file,
                     col_names = c("chrom", "pos", "ref", "alt", "qual", "depth"),
                     show_col_types = FALSE)

# ---- A helper function: which gene is a position in? ------------------------
# Returns the gene name for each position, or "non-coding".
assign_gene <- function(pos) {
  case_when(
    between(pos, 470, 2689)   ~ "NP",
    between(pos, 3129, 4151)  ~ "VP35",
    between(pos, 4479, 5459)  ~ "VP40",
    between(pos, 6039, 8068)  ~ "GP",
    between(pos, 8509, 9375)  ~ "VP30",
    between(pos, 10345, 11100) ~ "VP24",
    between(pos, 11581, 18219) ~ "L",
    .default = "non-coding"
  )
}

# ---- Wrangle ----------------------------------------------------------------
variants <- variants %>%
  filter(qual >= min_qual, depth >= min_depth) %>%
  mutate(gene = assign_gene(pos),
         change = paste0(ref, ">", alt),
         type = if_else(change %in% c("A>G", "G>A", "C>T", "T>C"),
                        "transition", "transversion"))

depth_by_gene <- depth %>%
  mutate(gene = assign_gene(pos)) %>%
  group_by(gene) %>%
  summarise(mean_depth = round(mean(depth), 1),
            pct_10x = round(100 * mean(depth >= 10), 1))

variants_by_gene <- variants %>%
  group_by(gene) %>%
  summarise(n_snps = n(),
            n_ts = sum(type == "transition"),
            n_tv = sum(type == "transversion"))

gene_table <- genes %>%
  mutate(length = end - start + 1) %>%
  select(gene, product, length) %>%
  left_join(depth_by_gene, by = "gene") %>%
  left_join(variants_by_gene, by = "gene") %>%
  mutate(snps_per_kb = round(n_snps / length * 1000, 1)) %>%
  arrange(desc(snps_per_kb))

# ---- Save -------------------------------------------------------------------
write_csv(gene_table, "results/project2_ebola_genes.csv")

p1 <- ggplot(gene_table, aes(x = reorder(gene, snps_per_kb), y = snps_per_kb)) +
  geom_col(fill = "steelblue") +
  coord_flip() +
  labs(title = "SNP density in each Ebola virus gene",
       subtitle = "SRR1553607 compared with AF086833.2 (QUAL >= 30, depth >= 10)",
       x = "Gene", y = "SNPs per kb") +
  theme_bw()
ggsave("figures/project2_snp_density.png", p1, width = 7, height = 4, dpi = 150)

p2 <- ggplot(depth, aes(x = pos, y = depth)) +
  annotate("rect", xmin = genes$start, xmax = genes$end, ymin = -Inf, ymax = Inf,
           alpha = 0.15, fill = "steelblue") +
  annotate("text", x = (genes$start + genes$end) / 2, y = 60, label = genes$gene,
           size = 3) +
  geom_line(linewidth = 0.3) +
  geom_point(data = variants, aes(x = pos, y = 0), shape = 124, size = 3,
             colour = "red") +
  labs(title = "Coverage, genes, and SNPs along the Ebola virus genome",
       subtitle = "Shaded: coding regions. Red ticks: SNPs that passed the filters",
       x = "Genome position (bases)", y = "Read depth") +
  theme_bw()
ggsave("figures/project2_genome_overview.png", p2, width = 10, height = 4, dpi = 150)

# ---- Report -----------------------------------------------------------------
print(gene_table %>% select(-product))
cat("SNPs that passed the filters:", nrow(variants), "\n")
cat("Overall Ts/Tv:",
    round(sum(variants$type == "transition") / sum(variants$type == "transversion"), 2),
    "\n")
```

### Running it

```bash
Rscript scripts/project2_ebola_genes.R
```
Output:
```
# A tibble: 7 × 8
  gene  length mean_depth pct_10x n_snps  n_ts  n_tv snps_per_kb
  <chr>  <dbl>      <dbl>   <dbl>  <int> <int> <int>       <dbl>
1 NP      2220       29.5    93.8     56    47     9        25.2
2 GP      2030       28.3    96.4     51    45     6        25.1
3 VP24     756       32     100       17    14     3        22.5
4 L       6639       23      97.4    149   129    20        22.4
5 VP40     981       25.1    97.2     14    12     2        14.3
6 VP30     867       26.6   100       12     8     4        13.8
7 VP35    1023       26.5   100       12    12     0        11.7
SNPs that passed the filters: 437 
Overall Ts/Tv: 5.83 
```

![SNP density per Ebola gene](images/project2_snp_density.png)

![Coverage, genes, and SNPs along the Ebola genome](images/project2_genome_overview.png)

### Notes on the code

- `assign_gene()` is written once and used twice: on the depth table and on the variant table. This is exactly the kind of repetition that functions remove.
- `annotate()` adds shapes and text that do not come from a column of the main table. Here it draws one shaded rectangle and one label for each row of `genes`.
- `geom_point(data = variants, ...)` draws points from a **different table** from the one given to `ggplot()`. Each layer can have its own data.
- `shape = 124` is the vertical bar character `|`, which makes a neat tick mark.

### Model answers

1. NP (25.2 SNPs per kb) and GP (25.1) are the most variable; VP35 (11.7) is the least. GP is the only viral protein on the surface of the virus particle, so it is the main target of the host antibody response. Changes in GP can help the virus escape antibodies, so they are more likely to be kept by selection. (NP having a similar density is a reminder that with one sample and a few dozen SNPs per gene, small differences may not mean much.)
2. Most of the deepest coverage dips fall in the **gaps between genes** (for example, near 2,700 to 3,100, 4,200 to 4,400, 9,400 to 10,300, and 11,100 to 11,500). One dip, near 7,300, is inside GP. One likely reason: Ebola virus makes a separate mRNA for each gene, and an RNA-based sequencing library contains extra copies of those gene transcripts but not of the regions between them. Short intergenic regions can also be hard to map because they contain conserved signal sequences.
3. Yes for the coding regions. Every gene has at least 93.8% of its positions at 10x or more, and four genes have 100%. The lowest-coverage regions are outside the genes and at the genome ends. Some positions inside NP, VP40, GP, and L dip below 10x, so a SNP could be missed at those positions (a false negative).

---

## Project 3 — Cassava Virus Screen

### Script: `scripts/project3_acmv_screen.R`

```r
# project3_acmv_screen.R
# Project 3: screen the Nanopore samples for African cassava mosaic virus.
# Run from the r_course folder with:  Rscript scripts/project3_acmv_screen.R

suppressPackageStartupMessages(library(tidyverse))

# ---- Settings ---------------------------------------------------------------
blast_file <- "data/acmv_blast.tsv"
stats_file <- "data/read_stats.tsv"
min_length <- 100   # ignore alignments shorter than this many bases

blast_cols <- c("qseqid", "sseqid", "pident", "length", "mismatch", "gapopen",
                "qstart", "qend", "sstart", "send", "evalue", "bitscore")

# ---- Read -------------------------------------------------------------------
blast <- read_tsv(blast_file, col_names = blast_cols, show_col_types = FALSE)
stats <- read_tsv(stats_file, show_col_types = FALSE)

# ---- Wrangle ----------------------------------------------------------------
best <- blast %>%
  filter(length >= min_length) %>%
  group_by(qseqid) %>%
  slice_max(bitscore, n = 1, with_ties = FALSE) %>%
  ungroup() %>%
  mutate(sample = str_remove(qseqid, "_read.*"),
         segment = if_else(sseqid == "NC_001467.1", "DNA-A", "DNA-B"))

totals <- stats %>%
  filter(read_type == "nanopore") %>%
  mutate(sample = str_remove(file, "\\.fastq")) %>%
  select(sample, num_reads)

per_sample <- best %>%
  group_by(sample) %>%
  summarise(acmv_reads = n(),
            dna_a = sum(segment == "DNA-A"),
            dna_b = sum(segment == "DNA-B"),
            mean_pident = round(mean(pident), 1))

# Start from totals so that samples with no hits are kept (as NA), then
# replace the NA counts with 0.
screen <- totals %>%
  left_join(per_sample, by = "sample") %>%
  mutate(across(c(acmv_reads, dna_a, dna_b), ~ replace_na(.x, 0)),
         pct_acmv = round(100 * acmv_reads / num_reads, 2),
         call = if_else(acmv_reads >= 10, "ACMV detected", "not detected"))

# ---- Save -------------------------------------------------------------------
write_csv(screen, "results/project3_acmv_screen.csv")

p1 <- ggplot(best, aes(x = length, y = pident, colour = segment)) +
  geom_point(size = 2, alpha = 0.8) +
  facet_wrap(~ sample) +
  labs(title = "Best BLAST hits of Nanopore reads to ACMV",
       x = "Alignment length (bases)", y = "Percent identity",
       colour = "Segment") +
  theme_bw()
ggsave("figures/project3_hits.png", p1, width = 8, height = 4, dpi = 150)

p2 <- best %>%
  count(sample, segment) %>%
  ggplot(aes(x = sample, y = n, fill = segment)) +
  geom_col(position = "dodge") +
  labs(title = "Reads assigned to each ACMV segment",
       x = "Sample", y = "Number of reads", fill = "Segment") +
  theme_bw()
ggsave("figures/project3_segments.png", p2, width = 6, height = 4, dpi = 150)

# ---- Report -----------------------------------------------------------------
print(screen)
```

### Running it

```bash
Rscript scripts/project3_acmv_screen.R
```
Output:
```
# A tibble: 3 × 8
  sample    num_reads acmv_reads dna_a dna_b mean_pident pct_acmv call         
  <chr>         <dbl>      <int> <int> <int>       <dbl>    <dbl> <chr>        
1 barcode57      8567         26    23     3        93.5     0.3  ACMV detected
2 barcode58      9196         41    17    24        92.1     0.45 ACMV detected
3 sample3        2970          0     0     0        NA       0    not detected 
```

![Best BLAST hits to ACMV per sample](images/project3_hits.png)

### Notes on the code

- The join starts from `totals`, the table that contains **every** sample, and adds the counts onto it. If you start from `per_sample` instead, `sample3` silently disappears, because it has no hits.
- `across(c(acmv_reads, dna_a, dna_b), ~ replace_na(.x, 0))` applies the same function to several columns at once. `.x` stands for "the current column".
- `mean_pident` is left as `NA` for `sample3`. A mean of zero values does not exist, and writing 0 would wrongly suggest 0% identity.

### Model answers

1. `barcode57` (26 reads) and `barcode58` (41 reads) are positive; `sample3` is not. The viral fraction is small (0.3% and 0.45%), but the hits are long (100 to 900 bases), highly significant (E-values far below 1e-10), and spread over both genome segments, which chance matches would not be. Confidence would increase if the reads could be assembled into a near-complete genome, or if the result were confirmed by PCR.
2. Biologically, the two segments can occur at different copy numbers in a plant, and this can change with infection stage or co-infection with other viruses. Technically, with only a few dozen reads, random sampling alone can give quite different ratios, and library preparation can favour one segment.
3. If the virus were the reference isolate, identity would be close to the read accuracy, about 99%. An identity of 92 to 94% suggests that the virus in these samples is a different, related ACMV isolate, or possibly a related begomovirus species. Phylogenetics ([Module 10](../../Module_10_Phylogenetics/README.md)) is the way to place it.
4. A missing row is ambiguous: was the sample tested and negative, or was it never tested? A row with 0 reads states that the sample was screened and no virus was found. Every sample in a screening report must appear, with an explicit result.

---

## Project 4 — Long-Read Yield and N50

### Script: `scripts/project4_long_read_yield.R`

```r
# project4_long_read_yield.R
# Project 4: yield, N50, and length distribution of the Nanopore runs.
# Run from the r_course folder with:  Rscript scripts/project4_long_read_yield.R

suppressPackageStartupMessages(library(tidyverse))

# ---- Settings ---------------------------------------------------------------
lengths_file <- "data/long_read_lengths.tsv"
long_cutoff  <- 1000   # reads at least this long count as "long"

# ---- A function to calculate N50 --------------------------------------------
# Sort lengths from longest to shortest, add them up, and return the length
# at which the running total first reaches half of all bases.
n50 <- function(x) {
  x <- sort(x, decreasing = TRUE)
  x[cumsum(x) >= sum(x) / 2][1]
}

# ---- Read -------------------------------------------------------------------
lengths <- read_tsv(lengths_file, show_col_types = FALSE)

# ---- Wrangle ----------------------------------------------------------------
yield <- lengths %>%
  group_by(sample) %>%
  summarise(reads = n(),
            yield_mb = round(sum(read_length) / 1e6, 2),
            median_length = median(read_length),
            n50 = n50(read_length),
            longest = max(read_length),
            pct_reads_long = round(100 * mean(read_length >= long_cutoff), 1),
            median_quality = median(mean_quality))

cumulative <- lengths %>%
  group_by(sample) %>%
  arrange(desc(read_length), .by_group = TRUE) %>%
  mutate(cumulative_mb = cumsum(read_length) / 1e6) %>%
  ungroup()

# ---- Save -------------------------------------------------------------------
write_csv(yield, "results/project4_long_read_yield.csv")

p <- ggplot(cumulative, aes(x = read_length, y = cumulative_mb, colour = sample)) +
  geom_line(linewidth = 0.8) +
  geom_vline(data = yield, aes(xintercept = n50, colour = sample),
             linetype = "dashed") +
  scale_x_log10() +
  labs(title = "Cumulative yield of the Nanopore runs",
       subtitle = "Reads added from longest to shortest; dashed lines mark each N50",
       x = "Read length (bases, log scale)", y = "Cumulative yield (Mb)",
       colour = "Sample") +
  theme_bw()
ggsave("figures/project4_cumulative_yield.png", p, width = 8, height = 5, dpi = 150)

# ---- Report -----------------------------------------------------------------
print(yield, width = Inf)
```

### Running it

```bash
Rscript scripts/project4_long_read_yield.R
```
Output:
```
# A tibble: 3 × 8
  sample    reads yield_mb median_length   n50 longest pct_reads_long
  <chr>     <int>    <dbl>         <dbl> <dbl>   <dbl>          <dbl>
1 barcode57  8567    12.2           643   3068   34441           36.9
2 barcode58  9196    13.6           656.  3236   43663           36.9
3 sample3    2970     2.45          668.  1160    2182           32  
  median_quality
           <dbl>
1           31.8
2           32.9
3           34.6
```

`print(yield, width = Inf)` prints every column, wrapping the table onto a second block instead of hiding columns.

![Cumulative yield of the Nanopore runs, with N50 marked](images/project4_cumulative_yield.png)

### Notes on the code

- `n50()` is three steps in two lines. `cumsum(x) >= sum(x) / 2` is TRUE from the N50 read onwards, so `x[...]` keeps those reads, and `[1]` takes the first of them.
- `arrange(desc(read_length), .by_group = TRUE)` sorts within each sample, so the running total restarts for each one.
- The figure reads from right to left: each curve starts at the longest read and climbs as shorter reads are added. Where a curve crosses half of its final height, that is the N50.

### Model answers

1. The median counts **reads**; N50 counts **bases**. In `barcode57` and `barcode58`, most reads are short, so the median is about 650. But the few long reads (up to 43 kb) contain a large share of all the bases, which pushes N50 above 3,000. `sample3` has no reads above 2,182 bases, so its N50 (1,160) is close to its typical read length.
2. An assembler joins reads by their overlaps. Long reads can bridge repeats and connect distant regions, and it is the share of **bases** in long reads that determines how much of the genome can be spanned. N50 measures that; the median does not.
3. N50 is dominated by the longest reads. A handful of very long reads can raise N50 a lot without changing the bulk of the data. That is why N50 should be reported together with total yield and read count, not on its own.
4. `barcode58`: it has the highest yield (13.6 Mb), the highest N50 (3,236), and the longest reads. `barcode57` is a close second. `sample3` has much less data and no long reads, so it would give the most fragmented assembly.
