# Lesson 4 — Text Processing, Pipes, and Redirection

## Learning Objectives
- Explain what standard output is, and send it to a file with [redirection](../GLOSSARY.md#redirection) (`>` and `>>`)
- Connect commands into a pipeline with the [pipe](../GLOSSARY.md#pipe) `|`
- Count and filter lines with `wc` and `grep`
- Pull out a column from a table with `cut`
- Count how often each value occurs with `sort` and `uniq -c`
- Explain why `uniq` needs sorted input
- Build and save a small summary from a table

## Conceptual Overview

Bioinformatics files are text, and most questions about them are small: how many reads are there, which sample names are repeated, how many are cases and how many are healthy? Linux answers these with a collection of small tools that each do one job. The skill is joining them together.

### Where output goes

When a command prints something, it sends it to a place called **standard output**. By default that is your screen. You can send it somewhere else:

```
command  ----------------------->  your screen            (the default)

command  --- > ---------------->  a file                  (redirection)

command  --- | --->  command  -->  your screen or a file   (a pipe)
```

| Symbol | Name | What it does |
|--------|------|--------------|
| `>` | redirect | Sends output into a file. **Replaces** the file if it already exists |
| `>>` | append | Adds output to the **end** of a file, keeping what is there |
| `\|` | pipe | Hands the output of the command on its left to the command on its right as its input |

A pipe is what lets you build up an answer in steps. Each command does one small thing to the text it receives, and passes the result on:

```
ls Training/short_reads/unpaired | grep Case | wc -l
        |                            |            |
  list every file name       keep only the lines   count the lines
                             containing "Case"     that are left
```

### The tools you will use

| Command | What it does |
|---------|--------------|
| `wc -l` | Counts lines |
| `grep pattern` | Keeps only the lines that contain the pattern. `-c` counts them instead, `-v` keeps the lines that do **not** match, `-i` ignores upper and lower case |
| `cut -d, -f2` | Extracts one column from a table. `-d,` says the columns are separated by commas, and `-f2` picks the second column |
| `tail -n +2` | Prints from line 2 onwards, which skips a header line |
| `sort` | Puts lines in alphabetical order. `-r` reverses the order and `-n` sorts numbers by value |
| `uniq` | Removes **neighbouring** repeated lines. `-c` also counts them |

## Worked Examples

Start in the course folder:

```bash
cd ~/Bioinformatic_Fridays
```
No output is expected when this command succeeds.

### 1) Count lines in several files at once

`wc -l` accepts many files and adds a total. The `*` matches every name ending in `.fastq`. Divide each line count by 4 to get reads.

```bash
wc -l Training/short_reads/paired/*.fastq
```
Output:
```
   813780 Training/short_reads/paired/SRR1553607_1.fastq
   813780 Training/short_reads/paired/SRR1553607_2.fastq
  1627560 total
```

```bash
wc -l Training/long_reads/*.fastq
```
Output:
```
   34268 Training/long_reads/barcode57.fastq
   36784 Training/long_reads/barcode58.fastq
   11880 Training/long_reads/sample3.fastq
   82932 total
```

### 2) Your first pipe

Which of the unpaired samples are Healthy? `grep` keeps only the matching lines. First, see the list it produces:

```bash
ls Training/short_reads/unpaired | grep Healthy
```
Output:
```
SRR11282408_Healthy.fastq.gz
SRR11282409_Healthy.fastq.gz
SRR11282411_Healthy.fastq.gz
SRR11282413_Healthy.fastq.gz
```

Now add `wc -l` to count them, and do the same for `Case`:

```bash
ls Training/short_reads/unpaired | grep Healthy | wc -l
ls Training/short_reads/unpaired | grep Case | wc -l
```
Output:
```
4
3
```

There are 4 healthy and 3 case samples.

### 3) Save output to a file

`>` sends the output into a file instead of the screen, so nothing appears on screen. First make sure your `workspace` folder exists:

```bash
mkdir -p workspace
ls Training/short_reads/unpaired | grep Healthy > workspace/sample_files.txt
cat workspace/sample_files.txt
```
Output of `cat` (the first two commands print nothing):
```
SRR11282408_Healthy.fastq.gz
SRR11282409_Healthy.fastq.gz
SRR11282411_Healthy.fastq.gz
SRR11282413_Healthy.fastq.gz
```

`>>` **adds** to the end of the file. Append the Case files and check:

```bash
ls Training/short_reads/unpaired | grep Case >> workspace/sample_files.txt
cat workspace/sample_files.txt
wc -l workspace/sample_files.txt
```
Output:
```
SRR11282408_Healthy.fastq.gz
SRR11282409_Healthy.fastq.gz
SRR11282411_Healthy.fastq.gz
SRR11282413_Healthy.fastq.gz
SRR11282407_Case.fastq.gz
SRR11282410_Case.fastq.gz
SRR11282412_Case.fastq.gz
7 workspace/sample_files.txt
```

> **Warning:** A single `>` **replaces** the file. If you had used `>` instead of `>>` in the step above, the Healthy names would be gone. A mistyped `>` is one of the easiest ways to lose your own work. When you want to keep what is already there, use `>>`.

### 4) Make a small table to practise on

Real tables are often long. A tiny one you can see in full is better for learning. This `printf` command writes text to a file, and each `\n` means "start a new line". This sample sheet lists a barcode and a group for each of six sequencing runs:

```bash
printf 'barcode,group\nbarcode57,Case\nbarcode58,Healthy\nbarcode57,Case\nsample3,Healthy\nbarcode58,Healthy\nbarcode57,Case\n' > workspace/sample_sheet.csv
cat workspace/sample_sheet.csv
```
Output of `cat`:
```
barcode,group
barcode57,Case
barcode58,Healthy
barcode57,Case
sample3,Healthy
barcode58,Healthy
barcode57,Case
```

This is a CSV file, which stands for comma-separated values. Notice that `barcode57` is listed three times. Repeated IDs in a sample sheet are a classic mistake, so a good first question is "which IDs repeat, and how often?"

### 5) Pick out a column

`cut -d, -f1` takes the first column (fields are separated by commas):

```bash
cut -d, -f1 workspace/sample_sheet.csv
```
Output:
```
barcode
barcode57
barcode58
barcode57
sample3
barcode58
barcode57
```

The header (`barcode`) came out too. `tail -n +2` starts printing from line 2, which drops it. Pipe the two together:

```bash
cut -d, -f1 workspace/sample_sheet.csv | tail -n +2
```
Output:
```
barcode57
barcode58
barcode57
sample3
barcode58
barcode57
```

### 6) Sort, and then remove repeats

`sort` puts the lines in order, which brings identical lines next to each other:

```bash
cut -d, -f1 workspace/sample_sheet.csv | tail -n +2 | sort
```
Output:
```
barcode57
barcode57
barcode57
barcode58
barcode58
sample3
```

`uniq` removes repeated lines, but **only when they are neighbours**. See what happens if you forget to sort first:

```bash
cut -d, -f1 workspace/sample_sheet.csv | tail -n +2 | uniq
```
Output:
```
barcode57
barcode58
barcode57
sample3
barcode58
barcode57
```

Nothing was removed, because no two identical lines were next to each other. With `sort` first, it works:

```bash
cut -d, -f1 workspace/sample_sheet.csv | tail -n +2 | sort | uniq
```
Output:
```
barcode57
barcode58
sample3
```

`sort -u` does the sorting and the removing in one step and gives the same result:

```bash
cut -d, -f1 workspace/sample_sheet.csv | tail -n +2 | sort -u
```
Output:
```
barcode57
barcode58
sample3
```

### 7) Count how often each value appears

Add `-c` to `uniq` to put a count in front of each value:

```bash
cut -d, -f1 workspace/sample_sheet.csv | tail -n +2 | sort | uniq -c
```
Output:
```
      3 barcode57
      2 barcode58
      1 sample3
```

`barcode57` appears three times. To list the most common first, sort the counts again. `-n` sorts by number rather than alphabetically, and `-r` puts the largest first:

```bash
cut -d, -f1 workspace/sample_sheet.csv | tail -n +2 | sort | uniq -c | sort -rn
```
Output:
```
      3 barcode57
      2 barcode58
      1 sample3
```

The same pattern works on any column. Change `-f1` to `-f2` to count the groups:

```bash
cut -d, -f2 workspace/sample_sheet.csv | tail -n +2 | sort | uniq -c
```
Output:
```
      3 Case
      3 Healthy
```

The pattern **`cut | sort | uniq -c`** answers "how many of each?" for any column of any table. You will use it constantly.

### 8) Save a summary

Put a `>` at the end of a pipeline to keep its result:

```bash
cut -d, -f1 workspace/sample_sheet.csv | tail -n +2 | sort | uniq -c | sort -rn > workspace/barcode_counts.txt
cat workspace/barcode_counts.txt
```
Output of `cat`:
```
      3 barcode57
      2 barcode58
      1 sample3
```

### 9) Pull one read out of a huge file

`head` then `tail` selects a block of lines from the middle of a file. To get read number 100 (each read is 4 lines, so it is lines 397 to 400), take the first 400 lines and keep the last 4:

```bash
head -n 400 Training/short_reads/paired/SRR1553607_1.fastq | tail -n 4
```
Output:
```
@SRR1553607.100 100 length=101
GCATCACCCCCCTCCTCGAAATCCCCCCGGTCGGGTTCGACTTCGAGACGCAGCGGAACAAGGAGAGCGCAGACGACCACCTGGGCGACTTCGGCAAGCGC
+SRR1553607.100 100 length=101
<;?DADBEHHHHAEBHIIEHEFD@GGGIB<;BE>D65;=A?B?@BAA<8<BB88@BCCCCCCBBBCCCCCCCCCCCCCCCCCCBCCCCCCCCBCBCCCCCC
```

### Common problems

| What you see | What it usually means | What to do |
|--------------|----------------------|------------|
| `uniq` still shows repeated lines | The repeats were not neighbours | Put `sort` before `uniq` |
| Counts are off by one | The header line was counted | Skip it with `tail -n +2` |
| Numbers sort as 1, 10, 2 | `sort` is comparing them as text | Add `-n` |
| A file you wanted is empty or gone | You used `>` where you meant `>>` | Check the symbol before pressing Enter |
| `grep` prints nothing | Nothing matched. Matching is case-sensitive | Check the spelling, or add `-i` to ignore case |

## Exercises

1) Use `wc -l` on `Training/short_reads/paired/SRR1553607_2.fastq`. How many reads does that give?

2) Use a pipe to count how many files in `Training/short_reads/unpaired` have `Healthy` in the name. The answer should be 4.

3) List the files in `Training/long_reads` in reverse alphabetical order, and show only the first two.

4) Save the names of the Case files in `Training/short_reads/unpaired` into `workspace/case_files.txt`, then count the lines in that file.

5) Using `workspace/sample_sheet.csv`, work out how many **different** barcodes it contains.

6) Challenge: Print the four lines of read number 10 from `SRR1553607_1.fastq`.

## Solutions

### Solution 1
```bash
wc -l Training/short_reads/paired/SRR1553607_2.fastq
```
Output:
```
813780 Training/short_reads/paired/SRR1553607_2.fastq
```
813,780 / 4 = 203,445 reads.

### Solution 2
```bash
ls Training/short_reads/unpaired | grep Healthy | wc -l
```
Output:
```
4
```

### Solution 3
```bash
ls Training/long_reads | sort -r | head -n 2
```
Output:
```
sample3.fastq
barcode58.fastq
```
`sort -r` reverses the order, and `head -n 2` keeps the first two lines.

### Solution 4
```bash
ls Training/short_reads/unpaired | grep Case > workspace/case_files.txt
cat workspace/case_files.txt
wc -l workspace/case_files.txt
```
Output (the first command prints nothing):
```
SRR11282407_Case.fastq.gz
SRR11282410_Case.fastq.gz
SRR11282412_Case.fastq.gz
3 workspace/case_files.txt
```

### Solution 5
```bash
cut -d, -f1 workspace/sample_sheet.csv | tail -n +2 | sort -u | wc -l
```
Output:
```
3
```
Take the first column, drop the header, keep one of each value, and count them: `barcode57`, `barcode58`, and `sample3`.

### Solution 6
Read 10 is lines 37 to 40, so take the first 40 lines and keep the last 4:
```bash
head -n 40 Training/short_reads/paired/SRR1553607_1.fastq | tail -n 4
```
Output:
```
@SRR1553607.10 10 length=101
ATGCTATGCAATAGATCGAAGGCCGTCAACGGCTGCATGGCGGCGGGCTCATACGGGTTTGCAATCAACGTGATAACAAGGCGCGAAGCCGCAGACAGTGC
+SRR1553607.10 10 length=101
CCCFFFFFHHHHHJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJHDDDDDDDDDDDDDBDDDDEDDDDDDDBDDDEDDDDDDDDDDDDDDDDDDDDDDDDDD
```
