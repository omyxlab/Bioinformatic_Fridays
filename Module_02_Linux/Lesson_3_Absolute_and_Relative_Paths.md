# Lesson 3 — Absolute and Relative Paths

## Learning Objectives
- Describe the location of any file as a [path](../GLOSSARY.md#absolute-path) through the directory tree
- Write an absolute path, which starts at the root directory `/`
- Write a [relative path](../GLOSSARY.md#relative-path) using `.`, `..`, and `~`
- Explain why the same relative path works from one directory and fails from another
- Choose between an absolute and a relative path
- Find the absolute path of a file with `realpath`
- Handle file names that contain spaces

## Conceptual Overview

Every command that touches a file needs to be told where the file is. That location is a **path**. Paths are the single most common reason a command fails with `No such file or directory`, and almost every later lesson depends on them, including the one on SSH, where you copy files between two machines.

There are two ways to write a path, and they are like two ways of giving directions. An **absolute path** is a full street address: it works wherever you are standing. A **relative path** is "second door on the left": it only makes sense from where you are now.

### The tree you are working in

Here is the part of the filesystem you use in this course. It is a branch of the single Linux tree from [Lesson 1](Lesson_1_How_Linux_Works.md):

```
/                                      <- the root directory
`-- home
    `-- yourname                       <- your home directory, also written ~
        `-- Bioinformatic_Fridays      <- the course folder
            |-- Training
            |   |-- long_reads
            |   |   |-- barcode57.fastq
            |   |   |-- barcode58.fastq
            |   |   `-- sample3.fastq
            |   `-- short_reads
            |       |-- paired
            |       `-- unpaired
            `-- reference
```

### Absolute paths

An **absolute path** starts at the root, so it **always begins with a `/`**. It points to exactly one place on the machine, no matter where you are when you use it.

```
/home/yourname/Bioinformatic_Fridays/Training/long_reads/barcode57.fastq
```

Read it from left to right: start at the root `/`, go into `home`, then `yourname`, then `Bioinformatic_Fridays`, and so on down to the file. Each `/` after the first separates one level from the next.

The shell also gives you a shortcut. A path that starts with `~` means "start in my home directory", so these two are the same place:

```
/home/yourname/Bioinformatic_Fridays
~/Bioinformatic_Fridays
```

A path starting with `~` still counts as absolute in practice, because it points to the same place from anywhere.

### Relative paths

A **relative path** does **not** start with `/`. It is read from your [**working directory**](../GLOSSARY.md#working-directory): the directory you are in right now, which `pwd` prints. Three special names help you write them:

| Name | Meaning |
|------|---------|
| `.` | The current directory |
| `..` | The directory above (the "parent") |
| `~` | Your home directory |

`..` is the one to learn well. Each `..` takes you up one level, and you can chain them:

```
You are in:  Training/short_reads/paired

   ..            ->  Training/short_reads
   ../..         ->  Training
   ../../long_reads   ->  Training/long_reads    (up two levels, then down into long_reads)
```

```
              Training
              /      \
       long_reads   short_reads
                     /      \
                 paired   unpaired
                    ^
               you are here
```

### The important consequence

A relative path depends entirely on where you are. `Training/long_reads` is correct when you are in `~/Bioinformatic_Fridays` and wrong from nearly anywhere else. This is why a command that worked a minute ago suddenly says `No such file or directory` after you have moved. An absolute path never has this problem.

| Use | When |
|-----|------|
| A relative path | Typing at the terminal, working inside one project. It is shorter |
| An absolute path (or `~`) | In a script, in a tool's configuration, or when you will run the command from different places. It always means the same thing |

### Paths on WSL

> **On WSL (your own machine):** Your Windows drives appear inside Linux under `/mnt`, with the drive letter in lowercase. The Windows path `C:\Users\Ada\Documents` becomes `/mnt/c/Users/Ada/Documents`. Notice the slashes lean the other way, and that Linux paths are case-sensitive. The command `wslpath` converts for you (see Example 8). Your Linux home, `/home/yourname`, is separate from your Windows user folder.
>
> **On TLJH (shared server):** There is no Windows underneath, so there is no `/mnt/c`. Your home directory is on the server. Everything else in this lesson is the same.

## Worked Examples

Start every example in the course folder unless it says otherwise:

```bash
cd ~/Bioinformatic_Fridays
```
No output is expected when this command succeeds.

### 1) Three ways to name the same directory

A relative path, a path starting with `~`, and an absolute path all list the same directory. Replace `yourname` in the third with your own username (run `echo "$HOME"` if you are unsure).

```bash
ls Training/long_reads
```
Output:
```
barcode57.fastq  barcode58.fastq  sample3.fastq
```

```bash
ls ~/Bioinformatic_Fridays/Training/long_reads
```
Output:
```
barcode57.fastq  barcode58.fastq  sample3.fastq
```

```bash
ls /home/yourname/Bioinformatic_Fridays/Training/long_reads
```
Output:
```
barcode57.fastq  barcode58.fastq  sample3.fastq
```

### 2) The names `.` and `..` exist in every directory

`ls -a` shows all entries, including ones whose names begin with a dot. Every directory contains `.` (itself) and `..` (its parent).

```bash
ls -a
```
Output (you may also see `workspace`):
```
.  ..  Training  reference
```

### 3) Move with `..`

Go down into the paired reads, then look around using only relative paths:

```bash
cd Training/short_reads/paired
pwd
```
Output:
```
/home/yourname/Bioinformatic_Fridays/Training/short_reads/paired
```

`..` is the directory above, `short_reads`:

```bash
ls ..
```
Output:
```
paired  unpaired
```

`../..` is two levels up, `Training`:

```bash
ls ../..
```
Output:
```
long_reads  short_reads
```

Go up two levels and then down into `long_reads`:

```bash
ls ../../long_reads
```
Output:
```
barcode57.fastq  barcode58.fastq  sample3.fastq
```

Chain three `..` to return to the course folder:

```bash
cd ../../..
pwd
```
Output:
```
/home/yourname/Bioinformatic_Fridays
```

### 4) Use `.` for "here"

`.` is most useful as a destination. This copies a file into the directory you are standing in. First move to your `workspace` folder (make it with `mkdir -p workspace` if you have not):

```bash
mkdir -p workspace
cd workspace
cp ../Training/short_reads/unpaired/download.sh .
ls
```
Output:
```
download.sh
```

Remove the copy and go back:

```bash
rm download.sh
cd ~/Bioinformatic_Fridays
```
No output is expected from either command.

### 5) A relative path stops working when you move

From the course folder, a relative path works. Now move to a different directory and try the very same command:

```bash
cd /tmp
head -n 1 Training/long_reads/barcode57.fastq
```
Output:
```
head: cannot open 'Training/long_reads/barcode57.fastq' for reading: No such file or directory
```

There is no `Training` inside `/tmp`, so the relative path points nowhere. The `~` path works from anywhere:

```bash
head -n 1 ~/Bioinformatic_Fridays/Training/long_reads/barcode57.fastq
```
Output:
```
@5832c8b6-696e-46cd-be8d-73b789952b4e	st:Z:2024-06-27T02:52:17.771+00:00	RG:Z:fba2136ff67b57066e5c7e23383eba9e075ff2b2_dna_r10.4.1_e8.2_400bps_sup@v4.3.0
```

When a file "disappears", the first thing to check is `pwd`: you are probably not where you think you are.

### 6) Find the absolute path of a file

`realpath` turns any relative path into the full absolute path. This is a quick way to get the address to paste into a script.

```bash
cd ~/Bioinformatic_Fridays/Training/short_reads
realpath ../long_reads/barcode57.fastq
```
Output:
```
/home/yourname/Bioinformatic_Fridays/Training/long_reads/barcode57.fastq
```

### 7) Keep a long path in a variable

In Module 0 you stored the data location in a variable. A variable holds text that you can reuse; `$TRAINING` means "whatever is stored in TRAINING". It makes long absolute paths short, and it works from any directory:

```bash
TRAINING=~/Bioinformatic_Fridays/Training
cd /tmp
ls "$TRAINING/long_reads"
```
Output:
```
barcode57.fastq  barcode58.fastq  sample3.fastq
```

The quotes protect the value if it ever contains a space. A variable like this is forgotten when you close the terminal, so set it again each session.

### 8) File names with spaces

Spaces are a trap, because the shell uses a space to separate arguments. Make a directory whose name has a space, to see the problem:

```bash
cd ~/Bioinformatic_Fridays
mkdir -p "workspace/my notes"
ls workspace
```
Output:
```
'my notes'
```

Trying to enter it without quotes fails, because the shell sees two arguments, `workspace/my` and `notes`:

```bash
cd workspace/my notes
```
Output:
```
bash: cd: too many arguments
```

Put the whole path in quotes (or put a backslash before the space, `workspace/my\ notes`):

```bash
cd "workspace/my notes"
pwd
```
Output:
```
/home/yourname/Bioinformatic_Fridays/workspace/my notes
```

Clean up:

```bash
cd ~/Bioinformatic_Fridays
rmdir "workspace/my notes"
```
No output is expected from either command.

> **Tip:** Avoid spaces in names you create. Use underscores (`my_notes`) or hyphens. Many bioinformatics tools break on spaces.

### 9) On WSL: convert a Windows path

> **On WSL (your own machine):** Run the command below.
>
> **On TLJH (shared server):** Skip this example. It does not apply.

`wslpath` converts a Windows path to its Linux equivalent. The single quotes stop the shell from treating the backslash specially.

```bash
wslpath 'C:\Users'
```
Output:
```
/mnt/c/Users
```

## Exercises

1) From your home directory, write three commands that list `Training/short_reads`: one using a relative path, one using `~`, and one using the full absolute path. What do they print?

2) Change into `Training/short_reads/unpaired`. Without using `cd` again, list the `long_reads` directory using only `..`.

3) You are in `Training/long_reads`. What is the relative path to `SRR1553607_1.fastq`? Check it with `ls`.

4) While in `Training/long_reads`, use `realpath` to print the absolute path of `sample3.fastq`.

5) From `/tmp`, count the lines in `barcode57.fastq` without changing directory.

6) Why does `cd Training` work from `~/Bioinformatic_Fridays` but fail from your home directory?

7) Challenge: You are in `Training/short_reads/paired` and want to go to `Training/long_reads` with a single `cd`. Write the command, then return to where you were with one short command.

## Solutions

### Solution 1
```bash
cd ~
ls Bioinformatic_Fridays/Training/short_reads
ls ~/Bioinformatic_Fridays/Training/short_reads
ls /home/yourname/Bioinformatic_Fridays/Training/short_reads
```
Each prints:
```
paired  unpaired
```
The first is relative to your home. The other two do not depend on where you are. Use your own username in the last one.

### Solution 2
```bash
cd ~/Bioinformatic_Fridays/Training/short_reads/unpaired
ls ../../long_reads
```
Output:
```
barcode57.fastq  barcode58.fastq  sample3.fastq
```
The first `..` goes up to `short_reads`, the second to `Training`, and then `long_reads` goes down.

### Solution 3
```bash
cd ~/Bioinformatic_Fridays/Training/long_reads
ls ../short_reads/paired/SRR1553607_1.fastq
```
Output:
```
../short_reads/paired/SRR1553607_1.fastq
```
The path is `../short_reads/paired/SRR1553607_1.fastq`: up one level to `Training`, then down. `ls` prints the path back when the file exists, and gives an error when it does not.

### Solution 4
```bash
realpath sample3.fastq
```
Output:
```
/home/yourname/Bioinformatic_Fridays/Training/long_reads/sample3.fastq
```

### Solution 5
```bash
cd /tmp
wc -l ~/Bioinformatic_Fridays/Training/long_reads/barcode57.fastq
```
Output:
```
34268 /home/yourname/Bioinformatic_Fridays/Training/long_reads/barcode57.fastq
```
A path that starts with `~` (or `/`) works from any directory.

### Solution 6
`Training` is a relative path, so it is read from your working directory. `Training` is inside `Bioinformatic_Fridays`, so `cd Training` works from there. Your home directory has no `Training` in it, so the same command fails with `No such file or directory`. From home you would need `cd Bioinformatic_Fridays/Training`.

### Solution 7
```bash
cd ../../long_reads
cd -
```
Output of `cd -`:
```
/home/yourname/Bioinformatic_Fridays/Training/short_reads/paired
```
`cd -` returns to the previous directory and prints where it went.
