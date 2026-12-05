# Lesson 4 — Filtering, Sorting, and Summarising Tables with dplyr

## Learning Objectives
- Choose columns with `select()` and rows with `filter()`
- Sort rows with `arrange()` and add new columns with `mutate()`
- Chain several steps together with the pipe `%>%`
- Summarise groups of rows with `group_by()` and `summarise()`, and count with `count()`
- Join two tables that share a column with `left_join()`
- Save a cleaned table for later use

## Conceptual Overview

### Five verbs cover most of the work

Once a table is in R, most questions about it come down to a few operations. The `dplyr` package gives each one a function, which it calls a **verb**:

| Verb | What it does | Linux equivalent you already know |
|------|--------------|-----------------------------------|
| `select()` | Keep some **columns** | `cut -f` |
| `filter()` | Keep the **rows** that meet a condition | `grep`, `awk '$3 > 10'` |
| `arrange()` | **Sort** rows by a column | `sort -k` |
| `mutate()` | **Add** a new column calculated from others | `awk '{print $2/$3}'` |
| `summarise()` | **Collapse** many rows into one summary row | `awk '{s+=$1} END {print s}'` |

Every verb works the same way: the **first argument is a table**, the other arguments say what to do, and the **result is a new table**. The original table is not changed unless you save the result with `<-`.

Inside a verb you refer to columns by their bare names, without quotes and without `table$`. For example, you write `filter(stats, num_reads > 5000)`, not `filter(stats, stats$num_reads > 5000)`.

### The pipe: one step after another

Real questions need several verbs in a row. The **pipe** `%>%` passes the table on its left into the verb on its right, exactly as the Linux [pipe](../../GLOSSARY.md#pipe) `|` passes text from one command to the next:

```
Linux:   cat read_stats.tsv | grep nanopore | cut -f1,3

R:       stats %>% filter(read_type == "nanopore") %>% select(file, num_reads)
```

Read `%>%` aloud as "then": "take `stats`, then keep the Nanopore rows, then keep two columns."

> **Note:** Recent versions of R also have a built-in pipe, `|>`, which works the same way in everything this module does. You will see both in other people's code. This module uses `%>%`.

> **Tip:** Typing `%>%` is awkward. Put a line break after each `%>%`, as the examples do, so each step sits on its own line. R knows that the command continues because the line ends with `%>%`.

### Grouping: summaries per category

`summarise()` on its own gives one row for the whole table. Put `group_by()` in front of it and you get **one row per group** instead: per condition, per sample, per read type. This "split, summarise, combine" pattern answers most comparison questions, such as "what is the mean read count in Case samples compared with Healthy samples?"

```
            group_by(condition)            summarise(mean_reads = mean(num_reads))

sample  condition  reads        Case:    7054, 9115, 9210        ->   Case     8460
407     Case       7054   --->                                 
408     Healthy    5392         Healthy: 5392, 3716, 4058, 8357  ->   Healthy  5381
...
```

### Joining: combining two tables

Information about the same samples is often split across files. Here, `read_stats.tsv` holds read counts and `sample_metadata.csv` holds conditions. A **join** lines the two tables up using a column they share, called the **key**, and puts their columns side by side. `left_join(x, y)` keeps every row of `x` and adds the matching columns from `y`.

## Worked Examples

Start R in your project folder, load the tidyverse, and read the two tables from Lesson 3:

```bash
cd ~/Bioinformatic_Fridays/r_course
conda activate r-data
R
```
```r
library(tidyverse)
stats <- read_tsv("data/read_stats.tsv", show_col_types = FALSE)
meta <- read_csv("data/sample_metadata.csv", show_col_types = FALSE)
```
No output is expected after the tidyverse start-up message.

### 1) Keep some columns with `select()`

List the columns you want, in the order you want them:

```r
select(stats, file, num_reads, mean_quality)
```
Output:
```
# A tibble: 12 × 3
   file                         num_reads mean_quality
   <chr>                            <dbl>        <dbl>
 1 SRR1553607_1.fastq              203445         33.4
 2 SRR1553607_2.fastq              203445         30.8
 3 SRR11282407_Case.fastq.gz         7054         43.9
 4 SRR11282408_Healthy.fastq.gz      5392         44.3
 5 SRR11282409_Healthy.fastq.gz      3716         44.7
 6 SRR11282410_Case.fastq.gz         9115         44  
 7 SRR11282411_Healthy.fastq.gz      4058         44.2
 8 SRR11282412_Case.fastq.gz         9210         44.9
 9 SRR11282413_Healthy.fastq.gz      8357         43.8
10 barcode57.fastq                   8567         30.9
11 barcode58.fastq                   9196         32.1
12 sample3.fastq                     2970         34.5
```

### 2) Keep some rows with `filter()`

`filter()` keeps the rows where the condition is TRUE. Use `==` (two equals signs) to test for equality, and put text in quotes.

```r
filter(stats, read_type == "nanopore")
```
Output:
```
# A tibble: 3 × 9
  file     read_type num_reads total_bases min_len mean_len max_len mean_quality
  <chr>    <chr>         <dbl>       <dbl>   <dbl>    <dbl>   <dbl>        <dbl>
1 barcode… nanopore       8567    12176650       3    1421.   34441         30.9
2 barcode… nanopore       9196    13567398      13    1475.   43663         32.1
3 sample3… nanopore       2970     2445251     200     823.    2182         34.5
# ℹ 1 more variable: gc_percent <dbl>
```

Separate several conditions with commas. A row must meet **all** of them to be kept:

```r
filter(stats, read_type == "illumina_single", num_reads > 5000)
```
Output:
```
# A tibble: 5 × 9
  file     read_type num_reads total_bases min_len mean_len max_len mean_quality
  <chr>    <chr>         <dbl>       <dbl>   <dbl>    <dbl>   <dbl>        <dbl>
1 SRR1128… illumina…      7054     3010248     402     427.     445         43.9
2 SRR1128… illumina…      5392     2212276     399     410.     476         44.3
3 SRR1128… illumina…      9115     3886746     338     426.     466         44  
4 SRR1128… illumina…      9210     3805060     335     413.     444         44.9
5 SRR1128… illumina…      8357     3567096     326     427.     444         43.8
# ℹ 1 more variable: gc_percent <dbl>
```

> **Tip:** To keep rows that meet **either** condition, join them with `|` ("or") inside one condition: `filter(stats, read_type == "nanopore" | num_reads > 100000)`. To keep rows whose value is in a list, use `%in%`: `filter(stats, read_type %in% c("nanopore", "illumina_paired"))`.

### 3) Chain steps with the pipe

Filter, then select, in one readable chain. Each line hands its result to the next.

```r
stats %>%
  filter(read_type == "illumina_single") %>%
  select(file, num_reads, gc_percent)
```
Output:
```
# A tibble: 7 × 3
  file                         num_reads gc_percent
  <chr>                            <dbl>      <dbl>
1 SRR11282407_Case.fastq.gz         7054       53.1
2 SRR11282408_Healthy.fastq.gz      5392       53.3
3 SRR11282409_Healthy.fastq.gz      3716       54  
4 SRR11282410_Case.fastq.gz         9115       50.8
5 SRR11282411_Healthy.fastq.gz      4058       52.9
6 SRR11282412_Case.fastq.gz         9210       53  
7 SRR11282413_Healthy.fastq.gz      8357       53.9
```

### 4) Sort rows with `arrange()`

`arrange()` sorts from smallest to largest. Wrap the column in `desc()` to sort from largest to smallest. `head(3)` keeps the first three rows.

```r
stats %>%
  arrange(num_reads) %>%
  select(file, num_reads)
```
Output:
```
# A tibble: 12 × 2
   file                         num_reads
   <chr>                            <dbl>
 1 sample3.fastq                     2970
 2 SRR11282409_Healthy.fastq.gz      3716
 3 SRR11282411_Healthy.fastq.gz      4058
 4 SRR11282408_Healthy.fastq.gz      5392
 5 SRR11282407_Case.fastq.gz         7054
 6 SRR11282413_Healthy.fastq.gz      8357
 7 barcode57.fastq                   8567
 8 SRR11282410_Case.fastq.gz         9115
 9 barcode58.fastq                   9196
10 SRR11282412_Case.fastq.gz         9210
11 SRR1553607_1.fastq              203445
12 SRR1553607_2.fastq              203445
```

Which three files have the highest mean quality?

```r
stats %>%
  arrange(desc(mean_quality)) %>%
  select(file, mean_quality) %>%
  head(3)
```
Output:
```
# A tibble: 3 × 2
  file                         mean_quality
  <chr>                               <dbl>
1 SRR11282412_Case.fastq.gz            44.9
2 SRR11282409_Healthy.fastq.gz         44.7
3 SRR11282408_Healthy.fastq.gz         44.3
```

### 5) Add a column with `mutate()`

`mutate()` adds a new column calculated from existing ones. The new name goes on the left of `=`. Here you convert total bases into megabases (millions of bases), rounded to one decimal place.

```r
stats %>%
  mutate(total_mb = round(total_bases / 1e6, 1)) %>%
  select(file, total_bases, total_mb)
```
Output:
```
# A tibble: 12 × 3
   file                         total_bases total_mb
   <chr>                              <dbl>    <dbl>
 1 SRR1553607_1.fastq              20547945     20.5
 2 SRR1553607_2.fastq              20547945     20.5
 3 SRR11282407_Case.fastq.gz        3010248      3  
 4 SRR11282408_Healthy.fastq.gz     2212276      2.2
 5 SRR11282409_Healthy.fastq.gz     1527935      1.5
 6 SRR11282410_Case.fastq.gz        3886746      3.9
 7 SRR11282411_Healthy.fastq.gz     1692143      1.7
 8 SRR11282412_Case.fastq.gz        3805060      3.8
 9 SRR11282413_Healthy.fastq.gz     3567096      3.6
10 barcode57.fastq                 12176650     12.2
11 barcode58.fastq                 13567398     13.6
12 sample3.fastq                    2445251      2.4
```

> **Note:** Inside `mutate()` you use a single `=`, because you are naming a new column. Inside `filter()` you use `==`, because you are testing whether two things are equal. Mixing them up is a common error. If you write `filter(stats, read_type = "nanopore")`, R stops and suggests that you meant `==`.

### 6) Summarise the whole table

`summarise()` collapses the table to one row. Name each summary you want:

```r
stats %>%
  summarise(n_files = n(),
            total_reads = sum(num_reads),
            mean_gc = mean(gc_percent))
```
Output:
```
# A tibble: 1 × 3
  n_files total_reads mean_gc
    <int>       <dbl>   <dbl>
1      12      474525    52.0
```

`n()` counts the rows. It only works inside verbs such as `summarise()`.

### 7) Summarise each group

Add `group_by()` before `summarise()` to get one row per read type:

```r
stats %>%
  group_by(read_type) %>%
  summarise(n_files = n(),
            total_reads = sum(num_reads),
            mean_gc = mean(gc_percent))
```
Output:
```
# A tibble: 3 × 4
  read_type       n_files total_reads mean_gc
  <chr>             <int>       <dbl>   <dbl>
1 illumina_paired       2      406890    59  
2 illumina_single       7       46902    53  
3 nanopore              3       20733    45.2
```

The Ebola reads have the highest GC content and the Nanopore reads the lowest. Different organisms have different GC content, so a GC value that does not match the expected organism is a common sign of contamination.

When you only want to count rows per group, `count()` is a shortcut for `group_by()` plus `summarise(n = n())`:

```r
stats %>% count(read_type)
```
Output:
```
# A tibble: 3 × 2
  read_type           n
  <chr>           <int>
1 illumina_paired     2
2 illumina_single     7
3 nanopore            3
```

### 8) Make a key column to join on

To join read counts to conditions, both tables need a column with the same values. `meta` has `sample_id`, such as `SRR11282407`. `stats` only has the file name, such as `SRR11282407_Case.fastq.gz`. Make a `sample_id` column by removing everything from the first underscore onwards. `str_remove()` (from `stringr`) removes the part of the text that matches a pattern. The pattern `"_.*"` means "an underscore followed by anything".

```r
amplicon <- stats %>%
  filter(read_type == "illumina_single") %>%
  mutate(sample_id = str_remove(file, "_.*"))
amplicon %>% select(file, sample_id)
```
Output:
```
# A tibble: 7 × 2
  file                         sample_id  
  <chr>                        <chr>      
1 SRR11282407_Case.fastq.gz    SRR11282407
2 SRR11282408_Healthy.fastq.gz SRR11282408
3 SRR11282409_Healthy.fastq.gz SRR11282409
4 SRR11282410_Case.fastq.gz    SRR11282410
5 SRR11282411_Healthy.fastq.gz SRR11282411
6 SRR11282412_Case.fastq.gz    SRR11282412
7 SRR11282413_Healthy.fastq.gz SRR11282413
```

### 9) Join the metadata

`left_join()` matches rows on `sample_id` and adds the `condition` and `read_file` columns from `meta`. Save the result back into `amplicon`.

```r
amplicon <- amplicon %>% left_join(meta, by = "sample_id")
amplicon %>% select(sample_id, condition, num_reads, gc_percent)
```
Output:
```
# A tibble: 7 × 4
  sample_id   condition num_reads gc_percent
  <chr>       <chr>         <dbl>      <dbl>
1 SRR11282407 Case           7054       53.1
2 SRR11282408 Healthy        5392       53.3
3 SRR11282409 Healthy        3716       54  
4 SRR11282410 Case           9115       50.8
5 SRR11282411 Healthy        4058       52.9
6 SRR11282412 Case           9210       53  
7 SRR11282413 Healthy        8357       53.9
```

> **Warning:** If a key value is missing from the second table, or spelled differently (for example `SRR11282407` compared with `srr11282407`), `left_join()` does not complain. It fills the new columns with `NA`. After every join, look for unexpected `NA` values.

### 10) Compare the groups

Now answer the question from the overview: how do Case and Healthy samples compare?

```r
amplicon %>%
  group_by(condition) %>%
  summarise(n_samples = n(),
            mean_reads = mean(num_reads),
            mean_gc = round(mean(gc_percent), 2))
```
Output:
```
# A tibble: 2 × 4
  condition n_samples mean_reads mean_gc
  <chr>         <int>      <dbl>   <dbl>
1 Case              3      8460.    52.3
2 Healthy           4      5381.    53.5
```

Case samples have more reads on average. With three and four samples, that is a description of these files, not evidence of a biological difference. Read depth depends mostly on how the library was pooled and sequenced.

### 11) Label rows with `if_else()`

`if_else(condition, value_if_true, value_if_false)` makes a column whose value depends on a test. Label each sample as `high` or `low` depth, using 7,000 reads as the cut-off:

```r
amplicon %>%
  mutate(depth_class = if_else(num_reads >= 7000, "high", "low")) %>%
  select(sample_id, num_reads, depth_class)
```
Output:
```
# A tibble: 7 × 3
  sample_id   num_reads depth_class
  <chr>           <dbl> <chr>      
1 SRR11282407      7054 high       
2 SRR11282408      5392 low        
3 SRR11282409      3716 low        
4 SRR11282410      9115 high       
5 SRR11282411      4058 low        
6 SRR11282412      9210 high       
7 SRR11282413      8357 high       
```

### 12) Save the joined table

Save the table so later lessons and scripts can use it:

```r
write_csv(amplicon, "results/amplicon_summary.csv")
```
No output is expected when this command succeeds.

## Exercises

These exercises use `stats`, `meta`, and `amplicon` from the worked examples. If you have restarted R, rerun the commands from the start of the Worked Examples, and Worked Examples 8 and 9, first.

1) Show the `file` and `min_len` columns for every file whose shortest read is under 100 bases. Which read type are they?

2) How many files have a mean quality of 40 or more? (Hint: `filter()`, then `nrow()`.)

3) Which single file has the longest read? Use `arrange()` and `head()`, or look up `slice_max()` with `?slice_max`.

4) Add a column `gb` that gives `total_bases` in gigabases (thousand millions, `1e9`), rounded to three decimal places. Show only `file` and `gb`, sorted from largest to smallest.

5) For the amplicon samples, find the minimum, maximum, and total number of reads for each condition.

6) Challenge: The Ebola reads come in two files, one per read of each pair (`_1` and `_2`). Using `stats`, show these two rows side by side with their `mean_quality`. Which read of the pair has lower quality? This pattern is common in Illumina paired-end data. (Hint: `str_detect(file, "SRR1553607")` is TRUE when the file name contains that text.)

## Solutions

### Solution 1
```r
stats %>%
  filter(min_len < 100) %>%
  select(file, min_len)
```
Output:
```
# A tibble: 2 × 2
  file            min_len
  <chr>             <dbl>
1 barcode57.fastq       3
2 barcode58.fastq      13
```
Both are Nanopore files. Long-read runs often contain a few very short fragments.

### Solution 2
```r
stats %>%
  filter(mean_quality >= 40) %>%
  nrow()
```
Output:
```
[1] 7
```
All seven are the merged 16S amplicon files.

### Solution 3
```r
stats %>%
  slice_max(max_len, n = 1) %>%
  select(file, max_len)
```
Output:
```
# A tibble: 1 × 2
  file            max_len
  <chr>             <dbl>
1 barcode58.fastq   43663
```
`stats %>% arrange(desc(max_len)) %>% head(1)` gives the same row.

### Solution 4
```r
stats %>%
  mutate(gb = round(total_bases / 1e9, 3)) %>%
  arrange(desc(gb)) %>%
  select(file, gb)
```
Output:
```
# A tibble: 12 × 2
   file                            gb
   <chr>                        <dbl>
 1 SRR1553607_1.fastq           0.021
 2 SRR1553607_2.fastq           0.021
 3 barcode58.fastq              0.014
 4 barcode57.fastq              0.012
 5 SRR11282410_Case.fastq.gz    0.004
 6 SRR11282412_Case.fastq.gz    0.004
 7 SRR11282413_Healthy.fastq.gz 0.004
 8 SRR11282407_Case.fastq.gz    0.003
 9 SRR11282408_Healthy.fastq.gz 0.002
10 SRR11282409_Healthy.fastq.gz 0.002
11 SRR11282411_Healthy.fastq.gz 0.002
12 sample3.fastq                0.002
```

### Solution 5
```r
amplicon %>%
  group_by(condition) %>%
  summarise(min_reads = min(num_reads),
            max_reads = max(num_reads),
            total_reads = sum(num_reads))
```
Output:
```
# A tibble: 2 × 4
  condition min_reads max_reads total_reads
  <chr>         <dbl>     <dbl>       <dbl>
1 Case           7054      9210       25379
2 Healthy        3716      8357       21523
```

### Solution 6
```r
stats %>%
  filter(str_detect(file, "SRR1553607")) %>%
  select(file, mean_quality)
```
Output:
```
# A tibble: 2 × 2
  file               mean_quality
  <chr>                     <dbl>
1 SRR1553607_1.fastq         33.4
2 SRR1553607_2.fastq         30.8
```
The second read of each pair (`_2`) has lower average quality. On Illumina instruments, the second read is sequenced later in the run, after more cycles of chemistry, so its quality is usually a little lower.
