# Lesson 3 — Reading Tables into R

## Learning Objectives
- Explain what a data frame (tibble) is and how it relates to a table file
- Read tab-separated and comma-separated files with `read_tsv()` and `read_csv()`
- Inspect a new table with `glimpse()`, `dim()`, `colnames()`, and `summary()`
- Pull out a single column with `$` and summarise it
- Read a file that has no header line by supplying the column names yourself
- Save a table to a file with `write_csv()`

## Conceptual Overview

### From a text file to a data frame

Almost every bioinformatics tool can write its results as a plain text table: one line per row, with a separator between columns. You have met two separators already:

| Format | Separator | Typical file ending |
|--------|-----------|---------------------|
| TSV (tab-separated values) | a tab | `.tsv`, `.txt`, `.tab` |
| CSV (comma-separated values) | a comma | `.csv` |

When R reads such a file, it turns it into a [data frame](../../GLOSSARY.md#data-frame): a table held in memory, where every column is a vector (Lesson 2) and all columns have the same length. The tidyverse version of a data frame is called a [tibble](../../GLOSSARY.md#tibble). It behaves the same way but prints more neatly. In this module, "data frame", "tibble", and "table" all mean the same thing.

```
data/read_stats.tsv  (text file)             stats  (tibble in R)

file<TAB>read_type<TAB>num_reads   ---->     # A tibble: 12 × 9
SRR1553607_1.fastq<TAB>illumina...  read_tsv()   file       read_type   num_reads
SRR1553607_2.fastq<TAB>illumina...               <chr>      <chr>           <dbl>
...                                            1 SRR155…    illumina…      203445
```

Each column has one type. The tibble shows it under the column name: `<chr>` for character (text), `<dbl>` for a number with decimals ("double"), `<int>` for a whole number, and `<lgl>` for TRUE/FALSE.

### Tidy data

The tidyverse works best when a table is [tidy](../../GLOSSARY.md#tidy-data):

1. Each **row** is one observation (one sample, one position, one hit).
2. Each **column** is one variable (sample name, read count, depth).
3. Each **cell** holds one value.

All the tables in this module are already tidy. When you build your own tables, for example a sample sheet in a spreadsheet, keep to these three rules and R will be easy to use. In particular, do not merge cells, do not put two values in one cell such as `Case/Female`, and do not leave notes or colour coding in the sheet.

### Files with and without a header

Most files start with a **header** line that names the columns. Many command-line tools do not write one. `samtools depth`, `bcftools query`, and BLAST tabular output (`-outfmt 6`) all write bare numbers. R cannot guess column names, so you supply them. Worked Example 7 shows what goes wrong if you forget.

## Worked Examples

Start R from the project folder, then load the tidyverse:

```bash
cd ~/Bioinformatic_Fridays/r_course
conda activate r-data
R
```
```r
library(tidyverse)
```

The tidyverse start-up message is shown in Lesson 1. It is left out from here on.

### 1) Read a TSV file

`read_tsv()` reads a tab-separated file. Store the result in an object, here called `stats`, so you can use it afterwards.

```r
stats <- read_tsv("data/read_stats.tsv")
```
Output:
```
Rows: 12 Columns: 9
── Column specification ────────────────────────────────────────────────────────
Delimiter: "\t"
chr (2): file, read_type
dbl (7): num_reads, total_bases, min_len, mean_len, max_len, mean_quality, g...

ℹ Use `spec()` to retrieve the full column specification for this data.
ℹ Specify the column types or set `show_col_types = FALSE` to quiet this message.
```

This message is a report, not an error. Read it every time you load a new file: it says how many rows and columns R found and which type it gave each column. Here, two columns are text and seven are numbers, which is what you expect.

### 2) Print the table

Type the object name to print it:

```r
stats
```
Output:
```
# A tibble: 12 × 9
   file    read_type num_reads total_bases min_len mean_len max_len mean_quality
   <chr>   <chr>         <dbl>       <dbl>   <dbl>    <dbl>   <dbl>        <dbl>
 1 SRR155… illumina…    203445    20547945     101     101      101         33.4
 2 SRR155… illumina…    203445    20547945     101     101      101         30.8
 3 SRR112… illumina…      7054     3010248     402     427.     445         43.9
 4 SRR112… illumina…      5392     2212276     399     410.     476         44.3
 5 SRR112… illumina…      3716     1527935     354     411.     453         44.7
 6 SRR112… illumina…      9115     3886746     338     426.     466         44  
 7 SRR112… illumina…      4058     1692143     373     417      445         44.2
 8 SRR112… illumina…      9210     3805060     335     413.     444         44.9
 9 SRR112… illumina…      8357     3567096     326     427.     444         43.8
10 barcod… nanopore       8567    12176650       3    1421.   34441         30.9
11 barcod… nanopore       9196    13567398      13    1475.   43663         32.1
12 sample… nanopore       2970     2445251     200     823.    2182         34.5
# ℹ 1 more variable: gc_percent <dbl>
```

A tibble fits itself to the width of your screen. It shortens long text with `…`, rounds numbers for display only (the full values are still stored), and lists any columns that did not fit at the bottom. Here `gc_percent` did not fit. A wider terminal window shows more.

Each row is one FASTQ file from `Training/`. The columns are:

| Column | Meaning |
|--------|---------|
| `file` | FASTQ file name |
| `read_type` | `illumina_paired` (Ebola, SRR1553607), `illumina_single` (16S amplicon samples), or `nanopore` (long reads) |
| `num_reads` | Number of reads |
| `total_bases` | Sum of all read lengths |
| `min_len`, `mean_len`, `max_len` | Shortest, average, and longest read |
| `mean_quality` | Average [Phred score](../../GLOSSARY.md#phred-score) over all bases |
| `gc_percent` | Percentage of bases that are G or C |

> **Note:** You calculated some of these numbers by hand in [Module 2](../../Module_02_Linux/README.md). For example, `wc -l` gave 813,780 lines for `SRR1553607_1.fastq`, and 813,780 / 4 = 203,445 reads, the same as `num_reads` here.

### 3) Get an overview with `glimpse()`

`glimpse()` turns the table on its side: one line per column, showing its type and its first few values. It is the best first look at any new table, because nothing is hidden.

```r
glimpse(stats)
```
Output:
```
Rows: 12
Columns: 9
$ file         <chr> "SRR1553607_1.fastq", "SRR1553607_2.fastq", "SRR11282407_…
$ read_type    <chr> "illumina_paired", "illumina_paired", "illumina_single", …
$ num_reads    <dbl> 203445, 203445, 7054, 5392, 3716, 9115, 4058, 9210, 8357,…
$ total_bases  <dbl> 20547945, 20547945, 3010248, 2212276, 1527935, 3886746, 1…
$ min_len      <dbl> 101, 101, 402, 399, 354, 338, 373, 335, 326, 3, 13, 200
$ mean_len     <dbl> 101.0, 101.0, 426.7, 410.3, 411.2, 426.4, 417.0, 413.1, 4…
$ max_len      <dbl> 101, 101, 445, 476, 453, 466, 445, 444, 444, 34441, 43663…
$ mean_quality <dbl> 33.4, 30.8, 43.9, 44.3, 44.7, 44.0, 44.2, 44.9, 43.8, 30.…
$ gc_percent   <dbl> 58.8, 59.2, 53.1, 53.3, 54.0, 50.8, 52.9, 53.0, 53.9, 49.…
```

### 4) Check the size and the column names

```r
dim(stats)
colnames(stats)
```
Output:
```
[1] 12  9
[1] "file"         "read_type"    "num_reads"    "total_bases"  "min_len"     
[6] "mean_len"     "max_len"      "mean_quality" "gc_percent"  
```

`dim()` gives rows then columns. `nrow()` and `ncol()` give each one on its own. Notice the `[6]` on the second line of names: it means that line starts with the 6th name.

### 5) Work with one column using `$`

`table$column` pulls one column out as a plain vector. Then every function from Lesson 2 works on it.

```r
stats$num_reads
```
Output:
```
 [1] 203445 203445   7054   5392   3716   9115   4058   9210   8357   8567
[11]   9196   2970
```

```r
mean(stats$gc_percent)
table(stats$read_type)
```
Output:
```
[1] 52.05

illumina_paired illumina_single        nanopore 
              2               7               3 
```

### 6) Summarise a numeric column

`summary()` gives the minimum, quartiles, median, mean, and maximum in one go:

```r
summary(stats$mean_quality)
```
Output:
```
   Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
  30.80   33.08   43.85   39.29   44.23   44.90 
```

> **Note:** The 16S amplicon files show mean qualities near 44. That is higher than a normal Illumina run gives, because these reads were made by merging overlapping read pairs, and the merging software raises the quality where both reads agree. When a number surprises you, look into it before you trust it.

### 7) Read a CSV file

`read_csv()` does the same job for comma-separated files. This time, turn off the column report with `show_col_types = FALSE` once you have checked it.

```r
meta <- read_csv("data/sample_metadata.csv", show_col_types = FALSE)
meta
```
Output:
```
# A tibble: 7 × 3
  sample_id   condition read_file                   
  <chr>       <chr>     <chr>                       
1 SRR11282407 Case      SRR11282407_Case.fastq.gz   
2 SRR11282408 Healthy   SRR11282408_Healthy.fastq.gz
3 SRR11282409 Healthy   SRR11282409_Healthy.fastq.gz
4 SRR11282410 Case      SRR11282410_Case.fastq.gz   
5 SRR11282411 Healthy   SRR11282411_Healthy.fastq.gz
6 SRR11282412 Case      SRR11282412_Case.fastq.gz   
7 SRR11282413 Healthy   SRR11282413_Healthy.fastq.gz
```

This is a **metadata** table: information about the samples rather than measurements from them. In Lesson 4 you will join it to `stats`.

### 8) See what goes wrong with a file that has no header

`ebola_variants.tsv` is the output of `bcftools query` from the Ebola variant calls. It has no header line. Read it the normal way and look carefully:

```r
variants <- read_tsv("data/ebola_variants.tsv", show_col_types = FALSE)
variants
```
Output:
```
# A tibble: 558 × 6
   AF086833.2 `108` G     T     `37.4152`   `2`
   <chr>      <dbl> <chr> <chr>     <dbl> <dbl>
 1 AF086833.2   109 A     C          37.4     2
 2 AF086833.2   127 C     T          67.4     3
 3 AF086833.2   149 C     T         109.      5
 4 AF086833.2   155 A     C         113.      6
 5 AF086833.2   182 A     G         131.      7
 6 AF086833.2   187 A     G         129.      8
 7 AF086833.2   230 C     T         225.     14
 8 AF086833.2   236 T     C         225.     18
 9 AF086833.2   257 A     G         225.     17
10 AF086833.2   261 C     T         225.     16
# ℹ 548 more rows
```

Two things are wrong. The column names are the values of the first variant, and there are 558 rows, but `wc -l` in Lesson 1 counted 559 lines. R used the first variant as a header, so that variant has disappeared from the data. There is no error message, so this mistake is easy to miss.

### 9) Supply the column names yourself

Give `col_names` a vector of names, one per column, in order. The columns follow the format string used with `bcftools query`: chromosome, position, reference base, alternative base, variant quality, and read depth.

```r
variants <- read_tsv("data/ebola_variants.tsv",
                     col_names = c("chrom", "pos", "ref", "alt", "qual", "depth"),
                     show_col_types = FALSE)
variants
```
Output:
```
# A tibble: 559 × 6
   chrom        pos ref   alt    qual depth
   <chr>      <dbl> <chr> <chr> <dbl> <dbl>
 1 AF086833.2   108 G     T      37.4     2
 2 AF086833.2   109 A     C      37.4     2
 3 AF086833.2   127 C     T      67.4     3
 4 AF086833.2   149 C     T     109.      5
 5 AF086833.2   155 A     C     113.      6
 6 AF086833.2   182 A     G     131.      7
 7 AF086833.2   187 A     G     129.      8
 8 AF086833.2   230 C     T     225.     14
 9 AF086833.2   236 T     C     225.     18
10 AF086833.2   257 A     G     225.     17
# ℹ 549 more rows
```

Now there are 559 rows, and the first variant at position 108 is back. These variants were called by mapping the Ebola reads from SRR1553607 (Sierra Leone, 2014) to the 1976 Mayinga [reference](../../GLOSSARY.md#reference) genome, `AF086833.2`. In [VCF](../../File_Formats_Reference.md#vcf) terms, each row is one line of the VCF, reduced to six columns.

> **Tip:** Before reading any file in R, look at its first lines in Bash with `head -3 <file>`. Ask yourself: is there a header? What is the separator? That five-second check prevents the silent error above.

### 10) Read the depth file

`ebola_depth.tsv` is `samtools depth -a` output: the chromosome, the position, and the number of reads covering that position, for every one of the 18,959 positions in the genome.

```r
depth <- read_tsv("data/ebola_depth.tsv",
                  col_names = c("chrom", "pos", "depth"),
                  show_col_types = FALSE)
depth
```
Output:
```
# A tibble: 18,959 × 3
   chrom        pos depth
   <chr>      <dbl> <dbl>
 1 AF086833.2     1     0
 2 AF086833.2     2     0
 3 AF086833.2     3     0
 4 AF086833.2     4     0
 5 AF086833.2     5     0
 6 AF086833.2     6     0
 7 AF086833.2     7     0
 8 AF086833.2     8     0
 9 AF086833.2     9     0
10 AF086833.2    10     0
# ℹ 18,949 more rows
```

The first positions have zero depth: no reads cover the very start of the genome. You will see the whole picture in Lesson 6.

### 11) Save a table

`write_csv()` writes a tibble to a CSV file. Save outputs into `results/`, never into `data/`.

```r
write_csv(meta, "results/sample_metadata_copy.csv")
```
No output is expected when this command succeeds.

Use `write_tsv()` instead if you want a tab-separated file.

> **Warning:** `write_csv()` replaces an existing file with the same name without asking. Never write to a file in `data/`: if you overwrite an input table, you will have to download it again.

### 12) When a file cannot be found

If the path is wrong, R tells you, and it also tells you which folder it was looking in:

```r
oops <- read_tsv("data/read_stat.tsv")
```
Output (your path will differ):
```
Error:
! 'data/read_stat.tsv' does not exist in current working directory:
  '/home/yourname/Bioinformatic_Fridays/r_course'.
Run `rlang::last_trace()` to see where the error occurred.
```

The `!` line is the important one. The last line offers more technical detail, which you can ignore.

Check two things: the spelling of the file name (here, `read_stat` instead of `read_stats`), and the working directory. If the working directory is wrong, quit R, `cd ~/Bioinformatic_Fridays/r_course` in Bash, and start R again.

## Exercises

1) Read `data/long_read_lengths.tsv` into an object called `lengths`. How many rows and columns does it have, and what are the column names? Does it have a header line?

2) Use `glimpse()` on `lengths`. What types are its three columns?

3) What is the longest Nanopore read in `lengths`, and what is the median read length? (Use the `read_length` column.)

4) How many of the reads in `lengths` are shorter than 200 bases? (Hint: the "sum of a condition" trick from Lesson 2.)

5) The BLAST file `data/acmv_blast.tsv` was made with `blastn -outfmt 6`, which writes these 12 columns in this order: `qseqid`, `sseqid`, `pident`, `length`, `mismatch`, `gapopen`, `qstart`, `qend`, `sstart`, `send`, `evalue`, `bitscore`. Read it into an object called `blast` with the correct column names. How many hits are there?

6) Challenge: Read the depth file into `depth` as in Worked Example 10. Use `$` and the functions from Lesson 2 to find the mean depth, the maximum depth, and how many positions have a depth of zero.

## Solutions

### Solution 1
```r
lengths <- read_tsv("data/long_read_lengths.tsv", show_col_types = FALSE)
dim(lengths)
colnames(lengths)
```
Output:
```
[1] 20733     3
[1] "sample"       "read_length"  "mean_quality"
```
It has 20,733 rows (one per Nanopore read) and 3 columns. It does have a header: `wc -l` counted 20,734 lines, which is one header line plus 20,733 reads.

### Solution 2
```r
glimpse(lengths)
```
Output:
```
Rows: 20,733
Columns: 3
$ sample       <chr> "barcode57", "barcode57", "barcode57", "barcode57", "barc…
$ read_length  <dbl> 306, 267, 519, 361, 12054, 355, 3554, 310, 470, 472, 317,…
$ mean_quality <dbl> 32.0, 33.9, 25.0, 35.7, 26.8, 39.7, 22.9, 33.8, 32.8, 35.…
```
`sample` is character; `read_length` and `mean_quality` are numbers (double).

### Solution 3
```r
max(lengths$read_length)
median(lengths$read_length)
```
Output:
```
[1] 43663
[1] 653
```
The longest read is 43,663 bases. The median is only 653 bases, so most reads are far shorter than the longest. That is typical of Nanopore data.

### Solution 4
```r
sum(lengths$read_length < 200)
```
Output:
```
[1] 1774
```

### Solution 5
```r
blast_cols <- c("qseqid", "sseqid", "pident", "length", "mismatch", "gapopen",
                "qstart", "qend", "sstart", "send", "evalue", "bitscore")
blast <- read_tsv("data/acmv_blast.tsv", col_names = blast_cols,
                  show_col_types = FALSE)
nrow(blast)
```
Output:
```
[1] 81
```
Storing the names in their own object (`blast_cols`) keeps the `read_tsv()` line short and lets you reuse the names later.

### Solution 6
```r
depth <- read_tsv("data/ebola_depth.tsv",
                  col_names = c("chrom", "pos", "depth"),
                  show_col_types = FALSE)
mean(depth$depth)
max(depth$depth)
sum(depth$depth == 0)
```
Output:
```
[1] 23.13387
[1] 58
[1] 195
```
The mean depth is about 23x, the highest is 58x, and 195 positions have no reads at all.
