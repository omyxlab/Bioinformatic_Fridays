# Lesson 6 — Writing Shell Scripts

## Learning Objectives
- Explain what a [script](../GLOSSARY.md#script) is and why you would write one
- Name the three parts of a script: the shebang, the header comments, and the commands
- Explain what the [shebang](../GLOSSARY.md#shebang) line does
- Create and edit a script with `nano`
- Run a script with `bash script.sh` and with `./script.sh`, and say why the second needs `./` and execute permission
- Give a script input with [arguments](../GLOSSARY.md#argument) (`$1`, `$2`)
- Explain why a script's file paths depend on where you run it from
- Recognise and fix the common script errors

## Conceptual Overview

### Why write a script

Everything you have typed so far was typed once and then gone. A **script** is a plain text file that contains commands, run one after another, as if you had typed them. Writing commands down in a file gives you three things:

- **Repeatability.** Counting the reads in a file takes a few commands. In a script it is one command, and you can run it on any file.
- **Fewer mistakes.** You type the commands once, correctly, and never retype them.
- **A record.** The script is an exact description of what you did. Six months later, or on a colleague's computer, it does the same thing. This is what "reproducible" means in practice.

This lesson covers the foundations: how a script is built, how to run it, and how to give it input. [Module 5](../Module_05_Bash_Scripting/README.md) builds on this with variables, loops, and log files, so you can run the same analysis over hundreds of samples.

### The anatomy of a script

Every script in this course has the same three parts. Here is a small one, labelled. (The arrows are notes for you, not part of the script. You will type the clean version in Example 1.)

```
#!/usr/bin/env bash                          <- 1. the shebang (always line 1)
#
# hello.sh                                   <- 2. the header: comments that
# Purpose : Say hello, and report who ran    <-    describe the script
#           it, when, and where.
# Usage   : ./hello.sh
# Author  : Your Name

echo "Hello from $(whoami)"                  <- 3. the commands, run top to bottom
echo "Today is $(date +%F)"
echo "I am running in: $(pwd)"
```

**1. The shebang.** The first line starts with the two characters `#!`, called "hash-bang" or *shebang*, followed by the program that should run the file. It tells Linux how to run the script. When you run a script directly, the kernel reads this line and starts the named program, handing it the script:

```
./hello.sh
   |
   v   the kernel reads line 1:  #!/usr/bin/env bash
   |
   v   so it runs:  /usr/bin/env bash ./hello.sh
   |
   v   `env` searches for a program called bash and starts it
   |
   v   bash reads hello.sh and runs the commands inside it
```

We write `#!/usr/bin/env bash` rather than `#!/bin/bash` because `env` finds `bash` wherever it is installed, which is more portable between systems. The shebang must be the very first line, with nothing before it. The same idea works for other languages: a Python script starts with `#!/usr/bin/env python3`, and runs the same way. You will see this in Module 9.

**2. The header.** Any line starting with `#` is a **comment**. Linux ignores it completely, but people do not. A header is the label on the jar: a few comment lines at the top that say what the script is for. Include at least:

| Line | What to put |
|------|-------------|
| the file name | `# hello.sh` |
| `Purpose` | One sentence on what it does |
| `Usage` | The exact way to run it, including any arguments |
| `Input` / `Output` | What it reads and what it produces (when it matters) |
| `Author` | Who wrote it |

Write the header for the person who opens the script in six months, who is probably you. You can also put a comment above any line that is not obvious, explaining *why* it is there.

**3. The commands.** Everything else is ordinary commands, one per line, run from top to bottom. The text `$(...)` means "run this command and put what it prints right here": `$(whoami)` becomes your username.

### Writing a script with `nano`

You need a text editor to write a script. `nano` runs inside the terminal and is the simplest one to start with. Open it with the name of the file you want to create:

```
  GNU nano                          hello.sh

 #!/usr/bin/env bash
 #
 # hello.sh
 ...

^G Help     ^O Write Out   ^W Where Is   ^K Cut
^X Exit     ^R Read File   ^\ Replace    ^U Paste
```

The `^` in the menu at the bottom stands for the **Ctrl** key. You cannot use the mouse to move around; use the arrow keys.

| Keys | What they do |
|------|--------------|
| **Ctrl+O**, then **Enter** | Saves the file ("Write Out"). Enter confirms the file name |
| **Ctrl+X** | Exits. If you have unsaved changes it asks whether to save |
| **Ctrl+K** | Cuts the current line |
| **Ctrl+U** | Pastes what you cut |
| **Ctrl+W** | Searches for text |
| **Ctrl+Shift+V** | Pastes text from outside nano (in Windows Terminal, right-click also pastes) |

> **On WSL (your own machine):** Write scripts with `nano` or another editor that runs in Linux. If you write one in a Windows editor such as Notepad, it may be saved with Windows line endings, which break the script (see Example 8).
>
> **On TLJH (shared server):** `nano` works in the terminal here too. The JupyterLab text editor also works, as long as you save the file in your home folder.

### Two ways to run a script

| How | What happens | What it needs |
|-----|--------------|---------------|
| `bash hello.sh` | You start `bash` yourself and tell it which file to read | Nothing special: not even a shebang or execute permission |
| `./hello.sh` | Linux runs the file as a program, using the shebang to choose the interpreter | The shebang line, and **execute permission** ([Lesson 5](Lesson_5_Permissions.md)) |

Why the `./`? When you type a command name, the shell does not search everywhere. It looks through a short list of directories called the **`PATH`**, such as `/usr/bin`, which is where `ls` lives. Your current directory is deliberately **not** on that list, so a bare `hello.sh` is not found. Writing `./hello.sh` gives the location explicitly: `.` is "the current directory" (Lesson 3).

```
You type:  ls          ->  the shell searches the PATH folders  ->  finds /usr/bin/ls  ->  runs it
You type:  hello.sh    ->  the shell searches the PATH folders  ->  not there           ->  "command not found"
You type:  ./hello.sh  ->  the path is given, so no search is needed                   ->  runs it
```

### Giving a script input: arguments

A script that always works on one fixed file is not very useful. Instead you can pass it information when you run it. The words after the script name are its **arguments**, and inside the script they are named `$1` (the first), `$2` (the second), and so on:

```
./read_summary.sh   ../Training/long_reads/barcode57.fastq
        |                         |
   the script                 argument 1, available inside the script as $1
```

A script that takes the file as an argument works on any file you give it. Here is one:

```bash
#!/usr/bin/env bash
#
# read_summary.sh
# Purpose : Summarise one FASTQ file: its line count, read count and first header.
# Usage   : ./read_summary.sh path/to/file.fastq
# Input   : one FASTQ file, given as the first argument
# Output  : four lines of text on the screen

FILE="$1"
LINES=$(wc -l < "$FILE")

echo "File         : $FILE"
echo "Lines        : $LINES"
echo "Reads        : $(( LINES / 4 ))"
echo "First header : $(head -n 1 "$FILE")"
```

Some new pieces, line by line:

- `FILE="$1"` stores the first argument in a [**variable**](../GLOSSARY.md#variable) called `FILE`. A variable is a named box for a piece of text. You put something in with `NAME=value` (no spaces around the `=`) and read it back with `$NAME`.
- `wc -l < "$FILE"` counts the lines in the file. The `<` feeds the file in as input, so `wc` prints just the number, without repeating the file name.
- `$(( LINES / 4 ))` does arithmetic. Inside `$(( ))` you can add (`+`), subtract (`-`), multiply (`*`), and divide (`/`, whole numbers only). Here it turns lines into reads.
- The **double quotes** around `"$1"` and `"$FILE"` matter. They keep a value together even if it contains spaces. Always quote your variables.

### Scripts and paths

A relative path in a script, or in an argument you give it, is read from where you **run** the script, not from where the script file happens to be stored (Lesson 3). A script that works from one folder can fail from another. Worse, a script does not stop when a command fails. It carries on, and can print an answer that looks plausible but is wrong, as Example 6 shows. Using absolute paths (or `~`) in arguments avoids the problem, and always check that the numbers look sensible.

## Worked Examples

Work in your `workspace` folder:

```bash
mkdir -p ~/Bioinformatic_Fridays/workspace
cd ~/Bioinformatic_Fridays/workspace
```
No output is expected when these commands succeed.

### 1) Write your first script

Open `nano` with the name of the new file:

```bash
nano hello.sh
```

Type the script into `nano` (or paste it with Ctrl+Shift+V), exactly as it appears here:

```bash
#!/usr/bin/env bash
#
# hello.sh
# Purpose : Say hello, and report who ran it, when, and where.
# Usage   : ./hello.sh
# Author  : Your Name

echo "Hello from $(whoami)"
echo "Today is $(date +%F)"
echo "I am running in: $(pwd)"
```

Save with **Ctrl+O** then **Enter**, and leave with **Ctrl+X**. Check the file exists:

```bash
ls -l hello.sh
```
Output (the size, date, and your username will differ):
```
-rw-r--r-- 1 yourname yourname 229 Dec  4 09:10 hello.sh
```

### 2) Run it with `bash`

```bash
bash hello.sh
```
Output (your username, the date, and the folder will differ):
```
Hello from yourname
Today is 2026-12-04
I am running in: /home/yourname/Bioinformatic_Fridays/workspace
```

`bash` accepted the file even though it is not executable, because you handed it to `bash` yourself.

### 3) Run it directly, and fix the error

Now try running it as a program:

```bash
./hello.sh
```
Output:
```
bash: ./hello.sh: Permission denied
```

Look at the `ls -l` line from Example 1: `-rw-r--r--` has no `x`. The file is not executable yet. Add execute permission (Lesson 5) and look again:

```bash
chmod +x hello.sh
ls -l hello.sh
```
Output:
```
-rwxr-xr-x 1 yourname yourname 229 Dec  4 09:10 hello.sh
```

The `x` characters are now present. Run it:

```bash
./hello.sh
```
Output:
```
Hello from yourname
Today is 2026-12-04
I am running in: /home/yourname/Bioinformatic_Fridays/workspace
```

### 4) Why `./` is needed

`which` shows where the shell finds a command, by searching the `PATH`:

```bash
which ls
```
Output:
```
/usr/bin/ls
```

Without the `./`, the shell searches the `PATH`, does not find your script, and gives up:

```bash
hello.sh
```
Output:
```
hello.sh: command not found
```

Some systems word this as `bash: hello.sh: command not found`. Both mean the same thing.

### 5) A script that takes an argument

Create the file with `nano`:

```bash
nano read_summary.sh
```

Type in the `read_summary.sh` script from the section above, then save and exit. Make it executable and run it on one of the Ebola read files. The path `../Training/...` goes up from `workspace` and then down to the data (Lesson 3):

```bash
chmod +x read_summary.sh
./read_summary.sh ../Training/short_reads/paired/SRR1553607_1.fastq
```
Output:
```
File         : ../Training/short_reads/paired/SRR1553607_1.fastq
Lines        : 813780
Reads        : 203445
First header : @SRR1553607.1 1 length=101
```

The same script works on a different file, just by changing the argument:

```bash
./read_summary.sh ../Training/long_reads/barcode57.fastq
```
Output (the header is long):
```
File         : ../Training/long_reads/barcode57.fastq
Lines        : 34268
Reads        : 8567
First header : @5832c8b6-696e-46cd-be8d-73b789952b4e	st:Z:2024-06-27T02:52:17.771+00:00	RG:Z:fba2136ff67b57066e5c7e23383eba9e075ff2b2_dna_r10.4.1_e8.2_400bps_sup@v4.3.0
```

### 6) The path problem

Go to your home directory and run the script again with the **same argument**. The script file is now reached from `~`, and the data path `../Training/...` no longer points anywhere:

```bash
cd ~
Bioinformatic_Fridays/workspace/read_summary.sh ../Training/long_reads/barcode57.fastq
```
Output:
```
Bioinformatic_Fridays/workspace/read_summary.sh: line 10: ../Training/long_reads/barcode57.fastq: No such file or directory
File         : ../Training/long_reads/barcode57.fastq
Lines        : 
Reads        : 0
head: cannot open '../Training/long_reads/barcode57.fastq' for reading: No such file or directory
First header : 
```

Read this output carefully. The script printed error messages, but **it did not stop**. It went on to print `Reads : 0`, which looks like an answer and is wrong. Never trust a number without checking that no errors came with it.

The fix is to give a path that is correct from where you are. An absolute path with `~` works from anywhere:

```bash
Bioinformatic_Fridays/workspace/read_summary.sh ~/Bioinformatic_Fridays/Training/long_reads/barcode57.fastq
```
Output (the header is long):
```
File         : /home/yourname/Bioinformatic_Fridays/Training/long_reads/barcode57.fastq
Lines        : 34268
Reads        : 8567
First header : @5832c8b6-696e-46cd-be8d-73b789952b4e	st:Z:2024-06-27T02:52:17.771+00:00	RG:Z:fba2136ff67b57066e5c7e23383eba9e075ff2b2_dna_r10.4.1_e8.2_400bps_sup@v4.3.0
```

Return to the workspace:

```bash
cd ~/Bioinformatic_Fridays/workspace
```
No output is expected when this command succeeds.

### 7) Save a script's output

A script prints to the screen like any command, so `>` and `>>` (Lesson 4) work on it. Run it on both mates and collect the results in one file:

```bash
./read_summary.sh ../Training/short_reads/paired/SRR1553607_1.fastq > summary.txt
./read_summary.sh ../Training/short_reads/paired/SRR1553607_2.fastq >> summary.txt
cat summary.txt
```
Output of `cat` (the first two commands print nothing):
```
File         : ../Training/short_reads/paired/SRR1553607_1.fastq
Lines        : 813780
Reads        : 203445
First header : @SRR1553607.1 1 length=101
File         : ../Training/short_reads/paired/SRR1553607_2.fastq
Lines        : 813780
Reads        : 203445
First header : @SRR1553607.1 1 length=101
```

### 8) A script from Windows can break

> **On WSL (your own machine):** This matters most to you, because you share files with Windows.
>
> **On TLJH (shared server):** You are unlikely to hit this, but it is worth knowing about.

Windows ends each line with two characters, a carriage return and a line feed. Linux uses only the line feed. A script saved with Windows line endings has an invisible extra character at the end of the shebang line, so Linux looks for a program called `bash` followed by that character. You can reproduce the problem. `\r` in `printf` means a carriage return:

```bash
printf '#!/usr/bin/env bash\r\necho "hi"\r\n' > crlf.sh
chmod +x crlf.sh
./crlf.sh
```
Output:
```
/usr/bin/env: ‘bash\r’: No such file or directory
```

The message is confusing, but the clue is `\r` in the program name. `sed` can strip the extra character from the end of every line. Then the script works:

```bash
sed -i 's/\r$//' crlf.sh
./crlf.sh
```
Output:
```
hi
```

The best prevention is to write scripts in Linux editors such as `nano`. If a script arrives from a Windows machine and fails like this, run the `sed` command on it.

### Common problems

| What you see | What it usually means | What to do |
|--------------|----------------------|------------|
| `bash: ./script.sh: Permission denied` | The file is not executable | `chmod +x script.sh` |
| `script.sh: command not found` | You left out `./`, so the shell searched the `PATH` | Type `./script.sh` |
| `bash: ./script.sh: No such file or directory` | A typo, or you are in the wrong folder | `pwd` and `ls`. Use Tab to complete the name |
| `/usr/bin/env: ‘bash\r’: No such file or directory` | Windows line endings | `sed -i 's/\r$//' script.sh` |
| `line 3: wcc: command not found` inside a script | A typo in a command **inside** the script. Lines before and after still run | Fix the typo and run it again |
| `Reads : 0` or blank values, with error messages above | The path in an argument is wrong from where you are | `pwd`. Use a full path or `~` |

## Exercises

1) Write a script `about_me.sh` with a proper header. It should print your username, today's date (use `date +%F`), and the folder you ran it from. Make it executable and run it.

2) Run `hello.sh` once with `bash hello.sh` and once with `./hello.sh`. Which of the two needs execute permission?

3) Write `count_reads.sh`. It takes a FASTQ file as its first argument and prints `Reads: ` followed by the number of reads. Run it on `Training/long_reads/barcode57.fastq`.

4) From your **home directory**, run `count_reads.sh` on `SRR1553607_2.fastq` and on `barcode58.fastq`, using `~` paths for the data.

5) Save the results of the two runs in Exercise 4 into one file, `workspace/read_counts.txt`, using `>` and then `>>`. Show the file.

6) Challenge: Write `compare.sh`, which takes **two** FASTQ files (`$1` and `$2`). It should print the number of reads in each and the difference between them. Run it on `barcode57.fastq` and `barcode58.fastq`.

## Solutions

### Solution 1
```bash
nano about_me.sh
```
Contents:
```bash
#!/usr/bin/env bash
#
# about_me.sh
# Purpose : Print my username, today's date, and the folder I ran it from.
# Usage   : ./about_me.sh
# Author  : Your Name

echo "User      : $(whoami)"
echo "Date      : $(date +%F)"
echo "Folder    : $(pwd)"
```
Then:
```bash
chmod +x about_me.sh
./about_me.sh
```
Output (yours will differ):
```
User      : yourname
Date      : 2026-12-04
Folder    : /home/yourname/Bioinformatic_Fridays/workspace
```

### Solution 2
`./hello.sh` needs execute permission (and the shebang). `bash hello.sh` does not, because you are telling `bash` to read the file yourself.

### Solution 3
```bash
nano count_reads.sh
```
Contents:
```bash
#!/usr/bin/env bash
#
# count_reads.sh
# Purpose : Print the number of reads in a FASTQ file.
# Usage   : ./count_reads.sh path/to/file.fastq
# Input   : one FASTQ file, given as the first argument

LINES=$(wc -l < "$1")
echo "Reads: $(( LINES / 4 ))"
```
Then, from the `workspace` folder:
```bash
chmod +x count_reads.sh
./count_reads.sh ../Training/long_reads/barcode57.fastq
```
Output:
```
Reads: 8567
```

### Solution 4
```bash
cd ~
Bioinformatic_Fridays/workspace/count_reads.sh ~/Bioinformatic_Fridays/Training/short_reads/paired/SRR1553607_2.fastq
Bioinformatic_Fridays/workspace/count_reads.sh ~/Bioinformatic_Fridays/Training/long_reads/barcode58.fastq
```
Output:
```
Reads: 203445
Reads: 9196
```
The `~` paths work from any directory, so it does not matter that you are in your home.

### Solution 5
```bash
cd ~/Bioinformatic_Fridays/workspace
./count_reads.sh ~/Bioinformatic_Fridays/Training/short_reads/paired/SRR1553607_2.fastq > read_counts.txt
./count_reads.sh ~/Bioinformatic_Fridays/Training/long_reads/barcode58.fastq >> read_counts.txt
cat read_counts.txt
```
Output of `cat`:
```
Reads: 203445
Reads: 9196
```
The first command uses `>` to start the file, and the second uses `>>` to add to it.

### Solution 6
```bash
nano compare.sh
```
Contents:
```bash
#!/usr/bin/env bash
#
# compare.sh
# Purpose : Compare the number of reads in two FASTQ files.
# Usage   : ./compare.sh first.fastq second.fastq

A=$(( $(wc -l < "$1") / 4 ))
B=$(( $(wc -l < "$2") / 4 ))

echo "$1 : $A reads"
echo "$2 : $B reads"
echo "Difference (first minus second): $(( A - B ))"
```
Then:
```bash
chmod +x compare.sh
./compare.sh ../Training/long_reads/barcode57.fastq ../Training/long_reads/barcode58.fastq
```
Output:
```
../Training/long_reads/barcode57.fastq : 8567 reads
../Training/long_reads/barcode58.fastq : 9196 reads
Difference (first minus second): -629
```
