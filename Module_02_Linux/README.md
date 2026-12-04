# Module 2: Linux for Bioinformatics

This module teaches the Linux command line for bioinformatics. You will learn how Linux is organised, how to move around and manage files, how to search and summarise the text files that sequencing data comes in, how to control who can do what with a file, how to write your own scripts, and how to work on a remote server and bring your results back.

Linux is essential in bioinformatics because most tools run on the command line and expect a Unix-like environment. Understanding the basics lets you work efficiently on your own machine and on remote servers.

## Learning objectives

By the end of this module, you will be able to:

- Explain what an operating system, a kernel, and a shell are, and how Linux organises its files
- Navigate directories and manage files using core commands
- Write absolute and relative paths, and explain why one works where the other fails
- Use pipes and redirection to build small workflows that summarise a table or a FASTQ file
- Read and change file permissions
- Write, run, and debug a simple shell script that takes an argument
- Connect to a remote server with SSH, and move files to and from it with `scp` and `rsync`

## Lessons

| Lesson | Title | What it covers |
|--------|-------|----------------|
| 1 | [How Linux works](Lesson_1_How_Linux_Works.md) | Operating systems, the kernel, distributions, the filesystem tree and what each main directory holds, "everything is a file" |
| 2 | [Fundamentals and basic commands](Lesson_2_Fundamentals_and_Basic_Commands.md) | `pwd`, `ls`, `cd`, `head`, `tail`, `cat`, `less`, `wc`, `grep`, `mkdir`, `cp`, `mv`, `rm`, plus tab completion and getting help |
| 3 | [Absolute and relative paths](Lesson_3_Absolute_and_Relative_Paths.md) | Writing paths with `/`, `.`, `..`, and `~`; why relative paths depend on where you are |
| 4 | [Text processing, pipes, and redirection](Lesson_4_Text_Processing_and_Pipes.md) | `>`, `>>`, `\|`, `cut`, `sort`, `uniq -c`, and building a summary from a table |
| 5 | [Permissions](Lesson_5_Permissions.md) | Owner, group, and others; `r`, `w`, `x`; `chmod` in symbolic and numeric form |
| 6 | [Writing shell scripts](Lesson_6_Writing_Shell_Scripts.md) | The shebang, the header, `nano`, running a script, arguments, and common errors |
| 7 | [SSH and remote work](Lesson_7_SSH_and_Remote_Work.md) | Connecting to a server, practising there, copying files with `scp` and `rsync` (and when to use which), and checking copies with a checksum |

A suggested split across three sessions: Lessons 1 to 3, then Lessons 4 and 5, then Lessons 6 and 7.

## Before you start

You need the setup from [Module 0](../Module_00_Getting_Ready/README.md): a working Linux terminal, and the course data in `~/Bioinformatic_Fridays/Training`. Begin each session with:

```bash
cd ~/Bioinformatic_Fridays
```

The lessons use two practice folders. Lessons 2 to 6 use a `workspace` folder inside `~/Bioinformatic_Fridays` for the files you create. Lesson 7 uses a separate `practice` folder, on the class server and again on your own machine, for the work you carry home.

> Note: Lesson 7 needs the class server provided by your facilitator. If you are working through the course alone, you can read it and skip the hands-on parts.

> Note: In [Module 1](../Module_01_Bioinformatics_Foundations/README.md) you used `head`, `grep`, and `wc` to look inside sequence files. Lesson 2 explains those commands properly.
