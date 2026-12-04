# Lesson 2 — Fundamentals and Basic Commands

## Learning Objectives
- Read the structure of a command: the program, its options, and its arguments
- Find out where you are and what is around you with `pwd` and `ls`
- Move between directories with `cd`
- Look inside files with `cat`, `head`, `tail`, `less`, and `wc`
- Search a file for a pattern with `grep`
- Create, copy, move, and delete files and directories with `mkdir`, `cp`, `mv`, and `rm`
- Use tab completion, command history, and `--help` to work faster and get unstuck

## Conceptual Overview

[Lesson 1](Lesson_1_How_Linux_Works.md) gave you the picture of how Linux is organised. This lesson is where you start typing. By the end you will be able to find your way around the course data, look inside sequencing files, and manage your own files.

### The shape of a command

Almost every command has the same three parts, separated by spaces:

```
ls   -l   Training/long_reads
|    |    |
|    |    `-- argument: what to act on (a file or a directory)
|    `------- option: changes how the command behaves
`------------ command: the program to run
```

A few rules apply everywhere:

- **Spaces separate the parts.** `ls -l` is two words. `ls-l` is one word, and Linux will not understand it.
- **Capital letters matter.** `ls` works; `LS` does not. `Training` and `training` are different names.
- **Options start with a dash.** A short option is one letter (`-l`) and a long one is a word (`--help`). Short options can be joined: `-lh` means `-l` and `-h`.
- **Silence means success.** Most commands print nothing when they work. You only hear about it when something goes wrong.

### Where these lessons start

Every lesson in this module starts from the folder you made in [Module 0](../Module_00_Getting_Ready/README.md): `~/Bioinformatic_Fridays`, with the course data in a folder called `Training` inside it. The `~` is shorthand for your home directory (see Lesson 1). Begin each session with:

```bash
cd ~/Bioinformatic_Fridays
```

Paths such as `Training/long_reads` are then read from that folder. [Lesson 3](Lesson_3_Absolute_and_Relative_Paths.md) explains exactly how that works. Until then, if a command says `No such file or directory`, the first thing to check is that you are in the right folder.

> **On WSL (your own machine):** Keep your data in your Linux home directory, as you did in Module 0, and not under `/mnt/c`. Linux reads files in its own home much faster. Remember that `/mnt/c` is your real Windows drive, so be careful with `rm` there.
>
> **On TLJH (shared server):** The commands are identical. The course data should be at `~/Bioinformatic_Fridays/Training`. If your facilitator put it somewhere else, use that location in place of `Training` in the examples.

### Shortcuts that save time

Learn these first. They make the command line far less tiring.

| Keys | What they do |
|------|--------------|
| **Tab** | Completes a file or directory name. Type `ls Tra` and press Tab to get `ls Training/`. Press Tab twice to see all the choices. It also prevents typos |
| **Up arrow** and **Down arrow** | Step back and forward through the commands you have already typed |
| `history` | Lists your recent commands |
| **Ctrl+C** | Stops a command that is running. Use it when something runs too long or prints too much |
| `q` | Quits programs that show a page at a time, such as `less` and `man` |
| `clear` or **Ctrl+L** | Clears the screen |
| **Ctrl+Shift+V** | Pastes text into most terminals. In Windows Terminal, right-clicking also pastes |

## Worked Examples

### 1) Where am I?

`cd` changes directory. `~` stands for your home, so this takes you to the course folder. `pwd` ("print working directory") shows where you are now.

```bash
cd ~/Bioinformatic_Fridays
pwd
```
Output (your username will differ):
```
/home/yourname/Bioinformatic_Fridays
```

`ls` lists what is in the current directory.

```bash
ls
```
Output:
```
Training  reference
```

You will always see `Training`. You will see `reference` if you did the download in Module 1, Lesson 4.

### 2) Look inside a directory

`ls` followed by a directory name lists that directory instead.

```bash
ls Training
```
Output:
```
long_reads  short_reads
```

The option `-l` gives a long listing, with one file per line and details about each. The `*` is a [**wildcard**](../GLOSSARY.md#wildcard): it matches any run of characters, so `*.fastq` means "every name that ends in `.fastq`".

```bash
ls -l Training/short_reads/paired/*.fastq
```
Output:
```
-rwxr-xr-x 1 yourname yourname 56113290 Jan 16  2026 Training/short_reads/paired/SRR1553607_1.fastq
-rwxr-xr-x 1 yourname yourname 56113290 Jan 16  2026 Training/short_reads/paired/SRR1553607_2.fastq
```

Reading across each line: the permissions (`-rwxr-xr-x`, explained in [Lesson 5](Lesson_5_Permissions.md)), the number of links, the owner, the group, the size **in bytes**, the date last changed, and the name.

Large byte counts are hard to read. Add `-h` ("human-readable") to show sizes in K, M, and G:

```bash
ls -lh Training/long_reads
```
Output:
```
total 57M
-rwxr-xr-x 1 yourname yourname  25M Jul 12  2024 barcode57.fastq
-rwxr-xr-x 1 yourname yourname  28M Jul 12  2024 barcode58.fastq
-rwxr-xr-x 1 yourname yourname 4.8M Jun 11  2025 sample3.fastq
```

> **Note:** The permissions you see on the course files may differ slightly from these (for example `-rw-r--r--`), depending on how your copy was unpacked. That does not matter for this lesson.

### 3) Move around with `cd`

Go down into a directory by giving its name:

```bash
cd Training/short_reads/paired
pwd
```
Output:
```
/home/yourname/Bioinformatic_Fridays/Training/short_reads/paired
```

`..` means "the directory above this one". Go up one level:

```bash
cd ..
pwd
```
Output:
```
/home/yourname/Bioinformatic_Fridays/Training/short_reads
```

`cd` with only `~` (or with nothing at all) takes you straight home from anywhere:

```bash
cd ~
pwd
```
Output:
```
/home/yourname
```

`cd -` takes you back to the directory you were in before. It prints where it took you:

```bash
cd -
```
Output:
```
/home/yourname/Bioinformatic_Fridays/Training/short_reads
```

Return to the course folder before the next example:

```bash
cd ~/Bioinformatic_Fridays
```
No output is expected when this command succeeds.

### 4) Look inside files

Sequencing files are far too big to open in an editor, so you look at pieces of them. `head` shows the start of a file, and `-n 8` asks for 8 lines. A FASTQ read is 4 lines, so this shows two reads:

```bash
head -n 8 Training/short_reads/paired/SRR1553607_1.fastq
```
Output:
```
@SRR1553607.1 1 length=101
GTTAGCGTTGTTGATCGCGACGCAACAACTGGTAAAGAATCTGGAAGAAGGATATCAGTTCAAACGCTCAAGCGAGATGATGGATATTTTTGAACGACTCA
+SRR1553607.1 1 length=101
BB@FFFFFHHHHHJJJJJJJJJJJJJJJJJJJGHIJJJJJJJJJHHHHHFFFFFEEEEEEEEEDDDDDDDDDDDDDDDDDEDDDDEDEEEDDDDDDDDDDD
@SRR1553607.2 2 length=101
GGTGTAAGCACAGTACTCGGCCCACATCGCCTTTGTGTTAATGAAGTTTGGGTATCAACTTTCATCCCCAATCTTCCGTGGAAGGAGTATGTTCCGTCAAT
+SRR1553607.2 2 length=101
?@;BDDDDFHFHFFFGIIGHIIJJGJIGIJIIIIGDGGGHEIGJIIIGIIHJ5@FGHJJIEGGEEHHFFFFFFEEDEDCBB?CCDDD?CDDDDECDCB@>C
```

`tail` shows the end of a file. This is the last read in the file:

```bash
tail -n 4 Training/short_reads/paired/SRR1553607_1.fastq
```
Output:
```
@SRR1553607.203445 203445 length=101
CTCGGGTTCCGCACGGTCACCACAACCTCGTTGCCCTCGCCCGCCGCGCGGGCCCACCTGAGCTGGCTGGCCGATTTCTCCGGCCCACCTGGCAGCATGGC
+SRR1553607.203445 203445 length=101
CCCFFFDDHHDFHIJIHHGIJJJJJIJJJIIJJJIJJJGJJJGIHFCD@B@BDDDDDBDDDDDDDDDDDDDDDBDDDCEDDDBDBDDDDDDBDDDDBDCDD
```

`cat` prints a whole file to the screen. Use it only on **small** files. This one is a short script of download commands:

```bash
cat Training/short_reads/unpaired/download.sh
```
Output:
```
#!/usr/bin/env bash
curl -L ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR112/009/SRR11282409/SRR11282409.fastq.gz -o SRR11282409_Healthy.fastq.gz
curl -L ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR112/007/SRR11282407/SRR11282407.fastq.gz -o SRR11282407_Case.fastq.gz
curl -L ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR112/008/SRR11282408/SRR11282408.fastq.gz -o SRR11282408_Healthy.fastq.gz
curl -L ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR112/013/SRR11282413/SRR11282413.fastq.gz -o SRR11282413_Healthy.fastq.gz
curl -L ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR112/012/SRR11282412/SRR11282412.fastq.gz -o SRR11282412_Case.fastq.gz
curl -L ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR112/010/SRR11282410/SRR11282410.fastq.gz -o SRR11282410_Case.fastq.gz
curl -L ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR112/011/SRR11282411/SRR11282411.fastq.gz -o SRR11282411_Healthy.fastq.gz
```

> **Warning:** Do not `cat` a FASTQ file. It would flood your screen with hundreds of thousands of lines. If that happens, press **Ctrl+C** to stop it.

`less` opens a file in a viewer that shows one screen at a time, which is the right tool for large files. It is interactive, so there is no output to show here:

```bash
less Training/long_reads/barcode57.fastq
```

Inside `less`: **Space** moves down a page, **b** moves back a page, `/` followed by a word searches for it (then **n** jumps to the next match), and **q** quits.

`wc -l` counts lines. FASTQ uses 4 lines per read, so divide by 4 to get the number of reads:

```bash
wc -l Training/short_reads/paired/SRR1553607_1.fastq
```
Output:
```
813780 Training/short_reads/paired/SRR1553607_1.fastq
```

813,780 lines divided by 4 is 203,445 reads.

### 5) Search inside a file with `grep`

`grep` prints the lines of a file that contain a pattern. Here `-m 2` stops after 2 matches, and `^` means "at the start of the line". The `\.` means a literal dot (a plain `.` would match any character).

```bash
grep -m 2 "^@SRR1553607\." Training/short_reads/paired/SRR1553607_1.fastq
```
Output:
```
@SRR1553607.1 1 length=101
@SRR1553607.2 2 length=101
```

With `-c`, `grep` counts the matching lines instead of printing them. This counts the reads:

```bash
grep -c "^@SRR1553607\." Training/short_reads/paired/SRR1553607_1.fastq
```
Output:
```
203445
```

Both methods agree. As you saw in [Module 1, Lesson 4](../Module_01_Bioinformatics_Foundations/Lesson_4_File_Formats.md), searching for `^@` alone would **over**-count, because quality lines can also start with `@`.

### 6) Make, copy, move, and delete files

Practise in a folder of your own so that you cannot damage the course data. `mkdir -p` makes a directory (the `-p` means "no error if it already exists").

```bash
mkdir -p workspace
```
No output is expected when this command succeeds.

`cp` copies a file: `cp source destination`.

```bash
cp Training/short_reads/unpaired/download.sh workspace/
ls workspace
```
Output:
```
download.sh
```

`mv` moves a file, or renames it if the destination is a new name in the same place:

```bash
mv workspace/download.sh workspace/download_script.sh
ls workspace
```
Output:
```
download_script.sh
```

`rm` removes a file:

```bash
rm workspace/download_script.sh
ls workspace
```
No output is expected from either command. The folder is now empty, so `ls` prints nothing.

> **Warning:** `rm` is permanent. There is no recycle bin and no undo, and it does not ask first. Check the name before you press Enter. To delete a whole directory and everything in it you need `rm -r`, which is even more dangerous. When in doubt, use `rm -i`, which asks before each deletion.

### 7) Get help

Every command can describe itself. `--help` prints a summary of its options. Here `| head -n 5` keeps only the first five lines (the `|` is explained in [Lesson 4](Lesson_4_Text_Processing_and_Pipes.md)):

```bash
ls --help | head -n 5
```
Output:
```
Usage: ls [OPTION]... [FILE]...
List information about the FILEs (the current directory by default).
Sort entries alphabetically if none of -cftuvSUX nor --sort is specified.

Mandatory arguments to long options are mandatory for short options too.
```

Many systems also have a full manual: `man ls` opens it (press **q** to leave). If it says `No manual entry` or `command not found`, use `--help` instead.

### Common problems

| What you see | What it usually means | What to do |
|--------------|----------------------|------------|
| `No such file or directory` | A typo in the name, or you are in the wrong folder | Run `pwd` to see where you are and `ls` to see what is there. Use Tab to complete names |
| `command not found` | A typo in the command name, or the tool is not installed | Check the spelling. Ubuntu may suggest the right command |
| The terminal seems frozen, or scrolls endlessly | A command is still running, or you printed a huge file | Press **Ctrl+C**. If you are in `less` or `man`, press **q** |
| `Permission denied` | The system is protecting a file | Read [Lesson 5](Lesson_5_Permissions.md) before trying again |
| The prompt shows `>` and nothing happens | You opened a quote and never closed it | Press **Ctrl+C** and retype the command |

## Exercises

1) Starting from your home directory, change to the course folder. Use `pwd` and `ls` to confirm where you are. What do you see?

2) List the files in `Training/long_reads` with human-readable sizes. Which file is the largest?

3) Use `head -n 1` on `Training/long_reads/barcode58.fastq`. What does the header line start with?

4) Use `tail -n 4` on `Training/short_reads/paired/SRR1553607_2.fastq`. Compare the last read's name with the last read in `SRR1553607_1.fastq` (Example 4). What do you notice?

5) Use `wc -l` on `Training/short_reads/paired/SRR1553607_2.fastq`. How many reads is that?

6) Use `grep -c` to count the read headers in `SRR1553607_2.fastq`. Use the pattern from Example 5.

7) In the `workspace` folder, make a copy of `Training/short_reads/unpaired/download.sh` called `my_download.sh`. Check that it is there with `ls`, then delete it.

8) Challenge: Work out the number of reads in each of the two paired files using only `wc -l` and the 4-lines-per-read rule. Are they the same? Why would you expect that?

## Solutions

### Solution 1
```bash
cd ~/Bioinformatic_Fridays
pwd
ls
```
Output (your username will differ). `workspace` appears once you have made it in Example 6:
```
/home/yourname/Bioinformatic_Fridays
Training  reference  workspace
```

### Solution 2
```bash
ls -lh Training/long_reads
```
Output:
```
total 57M
-rwxr-xr-x 1 yourname yourname  25M Jul 12  2024 barcode57.fastq
-rwxr-xr-x 1 yourname yourname  28M Jul 12  2024 barcode58.fastq
-rwxr-xr-x 1 yourname yourname 4.8M Jun 11  2025 sample3.fastq
```
`barcode58.fastq` is the largest, at 28M.

### Solution 3
```bash
head -n 1 Training/long_reads/barcode58.fastq
```
Output:
```
@e6485134-01fd-4a74-90a4-c696b4927296	st:Z:2024-06-27T02:52:41.739+00:00	RG:Z:fba2136ff67b57066e5c7e23383eba9e075ff2b2_dna_r10.4.1_e8.2_400bps_sup@v4.3.0
```
The header starts with `@`, followed by a long read identifier. Nanopore headers look quite different from the short Illumina ones.

### Solution 4
```bash
tail -n 4 Training/short_reads/paired/SRR1553607_2.fastq
```
Output:
```
@SRR1553607.203445 203445 length=101
GATCAAGATCTTCTATCGGCCTGCCATGCGGCCAGGTGGGCCGGAGAAATCGGCCAGCCAGCTCAGGTGGGCCCGCGCGGCGGGCGAGGGCAACGAGGTTG
+SRR1553607.203445 203445 length=101
B@@FFFFFFFGFHGGIJIJIJHIIJJIFG)?DHHGIJGGFHIIJFHFFFEFCCBBDB?@9<<@CCCD:>?;@?BD9<@BD<BDDB>BDD>0<?BB2>B02<
```
The last read has the same name, `@SRR1553607.203445`, in both files, but a different sequence. The two files hold the two mates of each fragment, and the read number links them.

### Solution 5
```bash
wc -l Training/short_reads/paired/SRR1553607_2.fastq
```
Output:
```
813780 Training/short_reads/paired/SRR1553607_2.fastq
```
813,780 / 4 = 203,445 reads.

### Solution 6
```bash
grep -c "^@SRR1553607\." Training/short_reads/paired/SRR1553607_2.fastq
```
Output:
```
203445
```

### Solution 7
```bash
mkdir -p workspace
cp Training/short_reads/unpaired/download.sh workspace/my_download.sh
ls workspace
rm workspace/my_download.sh
```
Output of `ls workspace` (the other commands print nothing):
```
my_download.sh
```

### Solution 8
```bash
wc -l Training/short_reads/paired/SRR1553607_1.fastq Training/short_reads/paired/SRR1553607_2.fastq
```
Output:
```
   813780 Training/short_reads/paired/SRR1553607_1.fastq
   813780 Training/short_reads/paired/SRR1553607_2.fastq
  1627560 total
```
Each file has 813,780 lines, so 203,445 reads. They are the same because every fragment is read from both ends, producing one read in each file.
