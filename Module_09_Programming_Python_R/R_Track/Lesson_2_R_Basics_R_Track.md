# Lesson 2 — R Basics: Objects, Vectors, and Functions

## Learning Objectives
- Store a value in a named object with `<-` and use it in a calculation
- Tell apart the three basic types of value: numbers, text, and TRUE/FALSE
- Create a vector with `c()` and do arithmetic on every element at once
- Call functions with arguments, and find help on a function with `?`
- Select elements of a vector by position and by a condition
- Handle missing values (`NA`) and read the three most common error messages

## Conceptual Overview

This lesson teaches the handful of ideas that every later lesson relies on. There is no data file yet. You will type short pieces of code at the R console and see what they do. Allow time to experiment: change a number, run it again, and see what changes.

### Objects: giving a value a name

In [Module 5](../../Module_05_Bash_Scripting/README.md) you stored values in Bash [variables](../../GLOSSARY.md#variable) such as `SAMPLE="SRR1553607"`. R does the same thing, and calls the named thing an [object](../../GLOSSARY.md#object). You create one with the **assignment arrow** `<-`, read as "gets":

```
genome_length <- 18959
      |        |    |
   the name    |  the value
          "gets"
```

Unlike Bash, you use the name without a `$` in front of it, and spaces around `<-` are fine (and easier to read).

### Vectors: R's basic building block

A [vector](../../GLOSSARY.md#vector) is an ordered list of values of the same type, such as six read lengths or seven sample names. A single number is also a vector, of length one. That is why R prints `[1]` before every answer.

The key idea in R is that **most operations work on every element of a vector at once**. If `lengths` holds six read lengths, `lengths * 2` doubles all six. You do not write a loop. This is called vectorisation, and it is why R code for data is short.

### Functions: verbs that do the work

A [function](../../GLOSSARY.md#function) takes some input, does something, and returns a result. You call it by writing its name followed by brackets that contain its **arguments**:

```
round(3.14159, digits = 2)
  |      |          |
name  first      a named
      argument   argument
```

You will use dozens of functions in this module. You do not need to memorise them. You need to know how to call one and how to look up its help page.

### Types of value

| Type | Examples | R calls it |
|------|----------|------------|
| Number | `18959`, `33.4`, `-2` | `numeric` |
| Text | `"SRR1553607"`, `"Case"` | `character` |
| TRUE or FALSE | `TRUE`, `FALSE` | `logical` |

Text always goes inside quotes. Without quotes, R thinks the word is the name of an object and looks for it. `TRUE` and `FALSE` are written in capitals and without quotes.

## Worked Examples

Start in your project folder, activate the environment, and start R:

```bash
cd ~/Bioinformatic_Fridays/r_course
conda activate r-data
R
```

Type each block below at the R `>` prompt.

### 1) Store a value and use it

Create an object called `genome_length`. Assignment prints nothing. Type the name on its own to see the value.

```r
genome_length <- 18959
genome_length
```
Output:
```
[1] 18959
```

Use it in a calculation just as you would use the number:

```r
genome_length / 1000
```
Output:
```
[1] 18.959
```

### 2) Store text and TRUE/FALSE values

```r
sample_name <- "SRR1553607"
is_paired <- TRUE
sample_name
```
Output:
```
[1] "SRR1553607"
```

`class()` tells you the type of any object:

```r
class(genome_length)
class(sample_name)
class(is_paired)
```
Output:
```
[1] "numeric"
[1] "character"
[1] "logical"
```

> **Tip:** Use names that describe the contents, in lower case, with underscores between words: `read_lengths`, `mean_depth`, `sample_name`. Names cannot start with a number or contain spaces, and they are case sensitive, so `Sample` and `sample` are different objects.

### 3) Make a vector with `c()`

`c()` (for "combine") joins values into a vector. Here are six read lengths:

```r
read_lengths <- c(101, 98, 101, 75, 101, 88)
read_lengths
```
Output:
```
[1] 101  98 101  75 101  88
```

### 4) Summarise a vector with functions

Each of these functions takes the whole vector and returns one number:

```r
length(read_lengths)
sum(read_lengths)
mean(read_lengths)
max(read_lengths)
```
Output:
```
[1] 6
[1] 564
[1] 94
[1] 101
```

Others you will use often are `min()`, `median()`, and `sd()` (standard deviation).

### 5) Arithmetic works on every element

```r
read_lengths * 2
```
Output:
```
[1] 202 196 202 150 202 176
```

A comparison also works on every element, and gives one TRUE or FALSE per element:

```r
read_lengths >= 100
```
Output:
```
[1]  TRUE FALSE  TRUE FALSE  TRUE FALSE
```

The comparison operators are `==` (equal to; note the two equals signs), `!=` (not equal to), `<`, `>`, `<=`, and `>=`.

### 6) Pick out elements with square brackets

Square brackets select elements by position. Positions start at 1.

```r
read_lengths[1]
read_lengths[c(1, 3)]
```
Output:
```
[1] 101
[1] 101 101
```

You can also put a TRUE/FALSE condition inside the brackets. R keeps the elements where the condition is TRUE:

```r
read_lengths[read_lengths >= 100]
```
Output:
```
[1] 101 101 101
```

Because R counts TRUE as 1 and FALSE as 0, `sum()` of a condition counts how many elements pass it:

```r
sum(read_lengths >= 100)
```
Output:
```
[1] 3
```

This "sum of a condition" trick appears again and again when you analyse real data.

### 7) Count text values with `table()`

Here are the conditions of the seven 16S amplicon samples in the `Training/` data, in order. `table()` counts how many times each value appears.

```r
conditions <- c("Case", "Healthy", "Healthy", "Case", "Healthy", "Case", "Healthy")
table(conditions)
```
Output:
```
conditions
   Case Healthy 
      3       4 
```

This matches what you counted with `grep` and `wc -l` in [Module 2](../../Module_02_Linux/README.md).

### 8) Named arguments and nested functions

Many functions take more than one argument. `round()` takes a number and the number of `digits` to keep. Naming the argument makes the code easier to read.

```r
round(3.14159, digits = 2)
```
Output:
```
[1] 3.14
```

You can put one function inside another. R works from the inside out: first `mean()`, then `round()`.

```r
round(mean(c(12.25, 30.5, 25.75)), digits = 1)
```
Output:
```
[1] 22.8
```

### 9) Get help on a function

Put `?` in front of a function name to open its help page. The **Usage** section lists its arguments, and the **Examples** section at the bottom has code you can copy.

```r
?round
```

The help page opens inside the console. Use the arrow keys to scroll and press `q` to close it and get back to the `>` prompt.

> **Tip:** Help pages are terse. Read the **Arguments** and **Examples** sections first and skip the rest.

### 10) Missing values: `NA`

Real data has gaps. R marks a missing value as `NA` ("not available"). Any calculation that involves an `NA` gives `NA`, because R cannot know the answer:

```r
depths <- c(12, 30, NA, 25)
mean(depths)
```
Output:
```
[1] NA
```

To ignore missing values, add the argument `na.rm = TRUE` ("NA remove"):

```r
mean(depths, na.rm = TRUE)
```
Output:
```
[1] 22.33333
```

### 11) Work with text

These functions handle character values. A DNA sequence is just text to R.

```r
dna <- "ATGCGCGATTACA"
nchar(dna)
tolower(dna)
```
Output:
```
[1] 13
[1] "atgcgcgattaca"
```

`paste()` joins pieces of text with spaces between them, and `paste0()` joins them with nothing between:

```r
paste("Sample", sample_name, "has", genome_length, "positions")
paste0("SRR", 1553607)
```
Output:
```
[1] "Sample SRR1553607 has 18959 positions"
[1] "SRR1553607"
```

### 12) Read three common error messages

Errors are normal. The skill is reading them. Here are the three you will see most.

**Object not found.** You misspelled a name, or you never created the object. R names are case sensitive.

```r
Genome_length
```
Output:
```
Error: object 'Genome_length' not found
```

**Could not find function.** You misspelled a function, or its package is not loaded (run `library(tidyverse)`).

```r
maen(read_lengths)
```
Output:
```
Error in maen(read_lengths) : could not find function "maen"
```

**Unexpected symbol, or a `+` prompt.** You left out a quote, a comma, or a bracket. If you press Enter on an unfinished line, R shows a `+` prompt and waits for the rest. Finish the line, or press `Esc` (on TLJH or WSL you can also press `Ctrl+C`) to cancel and get the `>` prompt back.

```r
mean(read_lengths
```
Output:
```
+
```

> **Note:** Your objects live only as long as your R session. When you quit R, they are gone. That is fine: in Lesson 7 you will keep your work in scripts, which recreate every object when they run.

## Exercises

1) Create an object `num_reads` holding 203445, the number of reads in `SRR1553607_1.fastq`. Each read is 101 bases. Use the object to calculate the total number of bases.

2) The mean quality scores of four files are 33.4, 30.8, 43.9, and 44.3. Store them in a vector called `quals`. Find their mean, their minimum, and how many are 40 or above.

3) Using `quals` from Exercise 2, print only the values below 35.

4) The depths at five genome positions are 0, 14, NA, 22, and 9. Find the mean depth ignoring the missing value, and count how many positions have a depth below 10. (Hint: `sum()` also needs `na.rm = TRUE` here.)

5) Store the sequence `"GGCATTACGCGTAAT"` in an object. Use R to find its length, and use `paste()` to print `Sequence length: 15`.

6) Challenge: The GC count of a 101-base read is 59. Another read is 98 bases with 41 G or C bases. Put the GC counts in one vector and the lengths in another, and use **one line** of vector arithmetic to calculate both GC percentages, rounded to one decimal place.

## Solutions

### Solution 1
```r
num_reads <- 203445
num_reads * 101
```
Output:
```
[1] 20547945
```

### Solution 2
```r
quals <- c(33.4, 30.8, 43.9, 44.3)
mean(quals)
min(quals)
sum(quals >= 40)
```
Output:
```
[1] 38.1
[1] 30.8
[1] 2
```

### Solution 3
```r
quals[quals < 35]
```
Output:
```
[1] 33.4 30.8
```

### Solution 4
```r
depth5 <- c(0, 14, NA, 22, 9)
mean(depth5, na.rm = TRUE)
sum(depth5 < 10, na.rm = TRUE)
```
Output:
```
[1] 11.25
[1] 2
```
Without `na.rm = TRUE`, `sum()` returns `NA`, because the comparison `NA < 10` is itself `NA`.

### Solution 5
```r
my_seq <- "GGCATTACGCGTAAT"
nchar(my_seq)
paste("Sequence length:", nchar(my_seq))
```
Output:
```
[1] 15
[1] "Sequence length: 15"
```

### Solution 6
```r
gc_counts <- c(59, 41)
read_lens <- c(101, 98)
round(gc_counts / read_lens * 100, digits = 1)
```
Output:
```
[1] 58.4 41.8
```
R divides the first GC count by the first length, and the second by the second, in one step. This element-by-element behaviour is vectorisation.
