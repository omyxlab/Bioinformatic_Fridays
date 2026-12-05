# Lesson 5 — Making Figures with ggplot2

## Learning Objectives
- Describe the three parts of every ggplot: data, aesthetic mappings, and geoms
- Make bar charts, histograms, box plots, and scatter plots
- Colour or split a plot by a group, using `fill`, `colour`, and `facet_wrap()`
- Add clear titles and axis labels, and apply a clean theme
- Use a log scale for data that spans several orders of magnitude
- Save a figure to a PNG file with `ggsave()`

## Conceptual Overview

### Why a figure?

A table of numbers tells you the values. A figure tells you the **shape**: which sample is the outlier, whether read lengths are spread evenly or bunched together, where along a genome the coverage drops. Most quality problems are spotted by looking at a plot, not by reading a table.

### The grammar of graphics

`ggplot2` builds every plot from the same three parts, added together with `+`:

```
ggplot(amplicon, aes(x = sample_id, y = num_reads)) +   <- 1. data and 2. aesthetic mapping
  geom_col()                                            <- 3. geometry (what to draw)
```

1. **Data**: the table to plot. It must be a data frame, which is why you learned to read and wrangle tables first.
2. **Aesthetic mapping**, written inside `aes()`: which **column** goes to which visual property. The main properties are `x`, `y`, `colour` (outline or point colour), `fill` (inside colour), and `size`.
3. **Geom**: the kind of mark to draw. Each one is a function starting `geom_`.

| Geom | Draws | Use it for |
|------|-------|-----------|
| `geom_col()` | Bars whose height is a value in your table | One number per sample (read counts) |
| `geom_bar()` | Bars whose height is a **count** of rows | How many rows fall in each category |
| `geom_histogram()` | The distribution of one numeric column | Read lengths, percent identity |
| `geom_boxplot()` | Median, quartiles, and outliers per group | Comparing groups |
| `geom_point()` | One dot per row | Relationship between two numbers |
| `geom_line()` | Points joined in order of x | Values along a genome |

You then add more layers with `+`: `labs()` for titles and labels, `theme_bw()` for a clean look, `facet_wrap()` to split into panels, and scales such as `scale_x_log10()`.

### Mapping compared with setting

Inside `aes()`, a property follows a **column**: `aes(fill = condition)` colours each bar by its condition. Outside `aes()`, a property is **fixed**: `geom_col(fill = "grey40")` makes every bar grey. Putting a fixed colour inside `aes()` is a common mistake. R treats it as a one-value column and gives a strange legend.

### Always save to a file

In this course you work in a terminal, so plots are saved as image files with `ggsave()` and then opened (Lesson 1, Worked Example 10). That is also good practice in general: the saved file is what goes into your report or repository.

> **On WSL (your own machine):** Open your `figures/` folder in File Explorer with `explorer.exe "$(wslpath -w figures)"` from Bash. Leave the window open: after you save a figure again, double-click it to see the new version.
>
> **On TLJH (shared server):** Open `r_course/figures/` in the JupyterLab file browser and double-click a PNG. If you save over a figure, close its tab and open it again to see the new version.

## Worked Examples

Start R in the project folder and prepare the `amplicon` table from Lesson 4. The first command loads the packages. The second reads the read statistics. The third reads the metadata. The fourth builds `amplicon`.

```bash
cd ~/Bioinformatic_Fridays/r_course
conda activate r-data
R
```
```r
library(tidyverse)
stats <- read_tsv("data/read_stats.tsv", show_col_types = FALSE)
meta <- read_csv("data/sample_metadata.csv", show_col_types = FALSE)
amplicon <- stats %>%
  filter(read_type == "illumina_single") %>%
  mutate(sample_id = str_remove(file, "_.*")) %>%
  left_join(meta, by = "sample_id")
```
No output is expected after the tidyverse start-up message.

### 1) Your first plot: a bar chart

Store the plot in an object, `p`, then save it. `width` and `height` are in inches, and `dpi` (dots per inch) sets the resolution. 150 is good for screens and slides, and 300 is good for print.

```r
p <- ggplot(amplicon, aes(x = sample_id, y = num_reads)) +
  geom_col()
ggsave("figures/reads_per_sample_v1.png", p, width = 7, height = 4, dpi = 150)
```
No output is expected when this command succeeds.

Open `figures/reads_per_sample_v1.png`. You should see seven grey bars. It is correct, but it is not finished: the axis titles are column names, the sample names may overlap, and you cannot tell which bars are Case and which are Healthy.

### 2) Colour by group and add labels

Map `fill` to `condition`, add proper labels with `labs()`, use the plain `theme_bw()` theme, and tilt the x-axis text by 45 degrees so the names do not overlap.

```r
p <- ggplot(amplicon, aes(x = sample_id, y = num_reads, fill = condition)) +
  geom_col() +
  labs(title = "Reads per amplicon sample",
       x = "Sample", y = "Number of reads", fill = "Condition") +
  theme_bw() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("figures/reads_per_sample.png", p, width = 7, height = 4, dpi = 150)
```
No output is expected when this command succeeds.

Your figure should look like this:

![Bar chart of reads per amplicon sample, coloured by condition](images/reads_per_sample.png)

> **Tip:** Build a plot in small steps. Get a basic version to work, save it, look at it, then add one layer at a time. If a new layer causes an error, you know exactly which line to fix.

### 3) A histogram of read lengths

Read the per-read Nanopore table. Each row is one read, so a histogram shows how the read lengths are distributed. `bins` sets how many bars the range is divided into.

```r
lengths <- read_tsv("data/long_read_lengths.tsv", show_col_types = FALSE)
p <- ggplot(lengths, aes(x = read_length)) +
  geom_histogram(bins = 50) +
  labs(title = "Nanopore read lengths",
       x = "Read length (bases)", y = "Number of reads") +
  theme_bw()
ggsave("figures/read_lengths_linear.png", p, width = 7, height = 4, dpi = 150)
```
No output is expected when this command succeeds.

Open the figure. Almost all the reads are squashed into the first few bars on the left, and the x-axis stretches out to 40,000 bases. A few very long reads force the axis to be wide. The next example fixes this.

### 4) Use a log scale and split into panels

`scale_x_log10()` spaces the x-axis by powers of ten (100, 1,000, 10,000), so short and long reads both get room. `facet_wrap(~ sample, ncol = 1)` draws one panel per sample, stacked in one column. The `~` means "split by".

```r
p <- ggplot(lengths, aes(x = read_length)) +
  geom_histogram(bins = 50) +
  scale_x_log10() +
  facet_wrap(~ sample, ncol = 1) +
  labs(title = "Nanopore read lengths",
       x = "Read length (bases, log scale)", y = "Number of reads") +
  theme_bw()
ggsave("figures/read_lengths_log.png", p, width = 7, height = 6, dpi = 150)
```
No output is expected when this command succeeds.

![Histograms of Nanopore read lengths on a log scale, one panel per sample](images/read_lengths_log.png)

Now you can see the shape. `barcode57` and `barcode58` have a long tail of reads above 10,000 bases. `sample3` has a sharp upper limit near 2,000 bases, which suggests that its reads were filtered or size-selected differently.

> **Note:** A log scale changes how the axis is **drawn**, not the data. Always say so in the axis label, as above, so readers do not misread the values.

### 5) Compare groups with a box plot

A box plot shows the median (the thick line), the middle half of the values (the box), and the spread (the whiskers). Adding `geom_point()` on top shows the individual samples, which matters when a group has only three or four of them.

```r
p <- ggplot(amplicon, aes(x = condition, y = gc_percent)) +
  geom_boxplot() +
  geom_point(size = 3) +
  labs(title = "GC content by condition",
       x = "Condition", y = "GC content (%)") +
  theme_bw()
ggsave("figures/gc_by_condition.png", p, width = 5, height = 4, dpi = 150)
```
No output is expected when this command succeeds.

### 6) A scatter plot of two numeric columns

Does read quality depend on read length? Plot one dot per read. With more than 20,000 overlapping dots, `alpha = 0.3` makes each dot partly transparent, so dense areas look darker. `size` and `alpha` are outside `aes()` because they are fixed settings, not columns.

```r
p <- ggplot(lengths, aes(x = read_length, y = mean_quality, colour = sample)) +
  geom_point(alpha = 0.3, size = 0.8) +
  scale_x_log10() +
  labs(title = "Read length against read quality",
       x = "Read length (bases, log scale)", y = "Mean Phred quality",
       colour = "Sample") +
  theme_bw()
ggsave("figures/length_vs_quality.png", p, width = 7, height = 5, dpi = 150)
```
No output is expected when this command succeeds.

### 7) Count rows with `geom_bar()`

`geom_bar()` counts rows for you, so it needs only an `x`. This shows how many Nanopore reads each sample has. Compare it with `num_reads` in `stats`.

```r
p <- ggplot(lengths, aes(x = sample)) +
  geom_bar(fill = "steelblue") +
  labs(title = "Number of Nanopore reads per sample",
       x = "Sample", y = "Number of reads") +
  theme_bw()
ggsave("figures/nanopore_read_counts.png", p, width = 5, height = 4, dpi = 150)
```
No output is expected when this command succeeds.

Here `fill = "steelblue"` is outside `aes()`, so every bar gets the same colour. Run `colors()` in R to see all 657 colour names R knows.

### 8) Check what is behind a plot

A figure is only as good as the table behind it. Check the numbers that the histogram in Example 4 was showing:

```r
lengths %>%
  group_by(sample) %>%
  summarise(n_reads = n(),
            median_length = median(read_length),
            max_length = max(read_length))
```
Output:
```
# A tibble: 3 × 4
  sample    n_reads median_length max_length
  <chr>       <int>         <dbl>      <dbl>
1 barcode57    8567          643       34441
2 barcode58    9196          656.      43663
3 sample3      2970          668.       2182
```

The medians are similar, but the maximum lengths are very different. That matches the panels in Example 4.

## Exercises

1) Make a bar chart of `mean_quality` for **all 12 files** in `stats`, with `file` on the x-axis and the bars filled by `read_type`. Give it a title and axis labels, tilt the x-axis text, and save it as `figures/quality_per_file.png`.

2) Make a histogram of `mean_quality` from `lengths` (per-read quality of the Nanopore reads), with one panel per sample. Save it as `figures/nanopore_quality.png`. Which sample has the highest typical read quality?

3) Using `amplicon`, draw a box plot of `num_reads` by `condition` with the individual samples shown as points. Save it as `figures/reads_by_condition.png`.

4) In Example 3 you saw that a linear axis hides the shape of the read-length distribution. Instead of a log scale, try removing very long reads first: `filter()` `lengths` to reads of 5,000 bases or less, then plot the histogram. What do you lose by doing it this way?

5) Challenge: Make a scatter plot from `stats` with `num_reads` on the x-axis and `mean_len` on the y-axis, coloured by `read_type`. The values span very different ranges, so use log scales on both axes. Save it as `figures/reads_vs_length.png`. What does the plot show about the three sequencing technologies?

## Solutions

### Solution 1
```r
p <- ggplot(stats, aes(x = file, y = mean_quality, fill = read_type)) +
  geom_col() +
  labs(title = "Mean base quality per FASTQ file",
       x = "File", y = "Mean Phred quality", fill = "Read type") +
  theme_bw() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("figures/quality_per_file.png", p, width = 8, height = 5, dpi = 150)
```
No output is expected when this command succeeds.

![Bar chart of mean quality per file](images/quality_per_file.png)

### Solution 2
```r
p <- ggplot(lengths, aes(x = mean_quality)) +
  geom_histogram(bins = 40) +
  facet_wrap(~ sample, ncol = 1) +
  labs(title = "Per-read mean quality of Nanopore reads",
       x = "Mean Phred quality", y = "Number of reads") +
  theme_bw()
ggsave("figures/nanopore_quality.png", p, width = 7, height = 6, dpi = 150)
```
No output is expected when this command succeeds.

To check your reading of the plot, calculate the median per sample:

```r
lengths %>%
  group_by(sample) %>%
  summarise(median_quality = median(mean_quality))
```
Output:
```
# A tibble: 3 × 2
  sample    median_quality
  <chr>              <dbl>
1 barcode57           31.8
2 barcode58           32.9
3 sample3             34.6
```
`sample3` has the highest typical read quality. This matches its `mean_quality` in `stats`.

### Solution 3
```r
p <- ggplot(amplicon, aes(x = condition, y = num_reads)) +
  geom_boxplot() +
  geom_point(size = 3) +
  labs(title = "Reads per sample by condition",
       x = "Condition", y = "Number of reads") +
  theme_bw()
ggsave("figures/reads_by_condition.png", p, width = 5, height = 4, dpi = 150)
```
No output is expected when this command succeeds.

### Solution 4
```r
p <- lengths %>%
  filter(read_length <= 5000) %>%
  ggplot(aes(x = read_length)) +
  geom_histogram(bins = 50) +
  facet_wrap(~ sample, ncol = 1) +
  labs(title = "Nanopore reads up to 5,000 bases",
       x = "Read length (bases)", y = "Number of reads") +
  theme_bw()
ggsave("figures/read_lengths_under_5kb.png", p, width = 7, height = 6, dpi = 150)
```
No output is expected when this command succeeds.

You can pipe a table straight into `ggplot()`, as here. Then you leave the data argument out of `ggplot()`. The plot is easier to read, but it no longer shows the long reads at all. Count how many reads were dropped:

```r
sum(lengths$read_length > 5000)
```
Output:
```
[1] 1012
```
If you filter data for a plot, say so in the title or caption.

### Solution 5
```r
p <- ggplot(stats, aes(x = num_reads, y = mean_len, colour = read_type)) +
  geom_point(size = 3) +
  scale_x_log10() +
  scale_y_log10() +
  labs(title = "Number of reads against mean read length",
       x = "Number of reads (log scale)", y = "Mean read length (bases, log scale)",
       colour = "Read type") +
  theme_bw()
ggsave("figures/reads_vs_length.png", p, width = 8, height = 5, dpi = 150)
```
No output is expected when this command succeeds.

The three technologies form three separate clusters. The two Ebola Illumina files sit on top of each other in the bottom right, because both files of a pair have the same number and length of reads. They have many short reads (about 200,000 reads of 101 bases). The 16S amplicon files have a few thousand reads of about 420 bases. The Nanopore files have a few thousand reads that average 800 to 1,500 bases.
