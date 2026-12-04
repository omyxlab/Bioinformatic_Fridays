# Lesson 5 — Permissions

## Learning Objectives
- Read the permission string that `ls -l` prints
- Explain what read, write, and execute mean for a file and for a directory
- Explain the three classes of user: the owner, the group, and everyone else
- Change permissions with `chmod`, in both symbolic (`u+x`) and numeric (`644`) form
- Explain why some files should be private, and why scripts must be made executable
- Understand a `Permission denied` message and what to do about it

## Conceptual Overview

Linux is a multi-user system, even on a laptop where you are the only person. Several accounts can share one machine, so every file records who may do what with it. This is what keeps the system safe, because it stops an ordinary user from damaging system files or reading other people's data. It is also the reason you will meet `Permission denied` often enough that it is worth understanding.

[Lesson 1](Lesson_1_How_Linux_Works.md) introduced the idea. This lesson shows how to read permissions, and how to change them for your own files.

### Owner, group, and everyone else

Every file has an **owner** (a user) and a **group**. Permissions are set separately for three classes of people:

| Class | Letter | Who it is |
|-------|--------|-----------|
| The owner | `u` (user) | The account that owns the file, usually whoever created it |
| The group | `g` | Other accounts that belong to the file's group |
| Everyone else | `o` (others) | Every other account on the machine |

On Ubuntu, each person normally gets a personal group with the same name as their username, which is why you will often see your name twice in `ls -l`.

### Read, write, and execute

For each class there are three permissions:

| Letter | For a file | For a directory |
|--------|-----------|-----------------|
| `r` read | Read the contents | List the names inside |
| `w` write | Change the contents | Add, rename, or delete files inside |
| `x` execute | Run the file as a program | Enter the directory (`cd` into it) |

Notice that `x` on a directory is not about running anything. It means "you may go in". A directory you can list but not enter, or enter but not list, behaves in surprising ways.

### Reading the permission string

`ls -l` shows the permissions as ten characters at the start of each line:

```
-rw-r--r--  1  yourname  yourname  14  Dec  4 09:10  notes.txt
|\_/\_/\_/
| |  |  |
| |  |  `-- everyone else (o):  r--   can read
| |  `----- the group (g):      r--   can read
| `-------- the owner (u):      rw-   can read and write
`---------- the type: - is an ordinary file, d is a directory, l is a link
```

A dash in a slot means "not allowed". So `rw-` means read and write but not execute.

### Changing permissions with `chmod`

`chmod` ("change mode") changes permissions. Only the owner of a file (or the administrator) may do so. It has two styles.

**Symbolic mode** says who, then add or remove, then what:

```
chmod  u+x  script.sh
       | ||
       | |`-- the permission: r, w or x
       | `--- + adds it, - removes it, = sets exactly it
       `----- who: u (owner), g (group), o (others), a (all)
```

| Command | Meaning |
|---------|---------|
| `chmod u+x file` | Let the owner execute it |
| `chmod u-w file` | Take write permission away from the owner |
| `chmod g+w file` | Let the group write to it |
| `chmod o-r file` | Stop everyone else reading it |
| `chmod a-w file` | Take write permission from everyone (all) |
| `chmod +x file` | Add execute for everyone |

**Numeric mode** gives each class one digit. Each permission has a value, and you add up the ones you want:

```
r = 4     w = 2     x = 1

rw-  =  4 + 2 + 0  =  6
r--  =  4 + 0 + 0  =  4
rwx  =  4 + 2 + 1  =  7
```

So `rw-r--r--` is the digits 6, 4, 4, and `chmod 644 file` sets it. The ones you will use most:

| Number | Letters | Typical use |
|--------|---------|-------------|
| `644` | `rw-r--r--` | An ordinary file: you can edit it, everyone can read it |
| `755` | `rwxr-xr-x` | A script or a program: everyone can run it, only you can change it |
| `600` | `rw-------` | A private file that only you can read or write, such as an SSH key |
| `700` | `rwx------` | A private directory |
| `444` | `r--r--r--` | A file that nobody can change by accident |

### Why this matters in bioinformatics

- **Scripts must be made executable** before you can run them by name (Lesson 6).
- **Private keys must be private.** SSH refuses to use a key file that other people can read, and says `WARNING: UNPROTECTED PRIVATE KEY FILE!`. The fix is `chmod 600` (Lesson 7).
- **Raw data should be protected.** Making your original sequencing files read-only means no command can overwrite them by accident.
- **Shared servers rely on it.** On a class or lab server, your home directory is typically closed to other users.

### Permissions on WSL

> **On WSL (your own machine):** Files stored in your Linux home behave exactly as described here. Files under `/mnt/c` are your Windows files, and they usually show as `rwxrwxrwx` with `chmod` having no real effect. That is one more reason to keep your work in your Linux home.
>
> **On TLJH (shared server):** You are an ordinary user, so you can only change permissions on files you own, which is what you want.

### What `sudo` is

The administrator account, `root`, can do anything. `sudo` runs a single command with those powers, after asking for your password. It is how you install system software (`sudo apt install ...`). The danger is that it removes the safety net: `sudo rm` will happily delete system files. If a command says `Permission denied`, do **not** reach for `sudo` first. Work out why it was denied.

## Worked Examples

Practise in your own `workspace` folder, so nothing important is at risk:

```bash
mkdir -p ~/Bioinformatic_Fridays/workspace
cd ~/Bioinformatic_Fridays/workspace
```
No output is expected when these commands succeed.

### 1) See the permissions of a new file

`echo` prints text, and `>` sends it into a new file (Lesson 4):

```bash
echo "my first note" > notes.txt
ls -l notes.txt
```
Output (the date and time will differ, and so will your username):
```
-rw-r--r-- 1 yourname yourname 14 Dec  4 09:10 notes.txt
```

A new file gets `rw-r--r--` (644) by default: you can read and write, and everyone else can only read. Check who you are and which group you are in:

```bash
id -un
id -gn
```
Output:
```
yourname
yourname
```

### 2) Take away write permission

`u-w` removes write permission from the owner:

```bash
chmod u-w notes.txt
ls -l notes.txt
```
Output:
```
-r--r--r-- 1 yourname yourname 14 Dec  4 09:10 notes.txt
```

Now try to add a line (`>>` appends):

```bash
echo "second line" >> notes.txt
```
Output:
```
bash: notes.txt: Permission denied
```

Writing is refused, but reading is still allowed:

```bash
cat notes.txt
```
Output:
```
my first note
```

### 3) Give it back

As the owner you can change permissions again at any time:

```bash
chmod u+w notes.txt
echo "second line" >> notes.txt
cat notes.txt
```
Output of `cat` (the first two commands print nothing):
```
my first note
second line
```

### 4) Change the group and others

`g+w` lets the group write, and `g-w,o-r` removes group write and others' read in one go (separate the changes with a comma, no space):

```bash
chmod g+w notes.txt
ls -l notes.txt
```
Output:
```
-rw-rw-r-- 1 yourname yourname 26 Dec  4 09:10 notes.txt
```

```bash
chmod g-w,o-r notes.txt
ls -l notes.txt
```
Output:
```
-rw-r----- 1 yourname yourname 26 Dec  4 09:10 notes.txt
```

### 5) The same thing with numbers

Each of these sets the permissions exactly, whatever they were before:

```bash
chmod 600 notes.txt
ls -l notes.txt
```
Output:
```
-rw------- 1 yourname yourname 26 Dec  4 09:10 notes.txt
```

```bash
chmod 644 notes.txt
ls -l notes.txt
```
Output:
```
-rw-r--r-- 1 yourname yourname 26 Dec  4 09:10 notes.txt
```

Try `640` (owner read and write, group read, others nothing), then ask `stat` to show the number and the letters together:

```bash
chmod 640 notes.txt
stat -c '%a %A %n' notes.txt
```
Output:
```
640 -rw-r----- notes.txt
```

### 6) Permissions on a directory

```bash
mkdir private
ls -ld private
```
Output:
```
drwxr-xr-x 2 yourname yourname 4096 Dec  4 09:10 private
```

The leading `d` marks a directory. Now remove the owner's `x` and try to go in:

```bash
chmod u-x private
cd private
```
Output:
```
bash: cd: private: Permission denied
```

Without `x` you cannot enter a directory. Put it back, then make the directory completely private with `700`:

```bash
chmod u+x private
cd private
pwd
cd ..
chmod 700 private
ls -ld private
```
Output of `pwd` and then `ls -ld` (the other commands print nothing):
```
/home/yourname/Bioinformatic_Fridays/workspace/private
drwx------ 2 yourname yourname 4096 Dec  4 09:10 private
```

### 7) Why scripts need `x`

Make a one-line script. A new file is not executable, so running it fails:

```bash
echo 'echo "hello from a script"' > hi.sh
ls -l hi.sh
./hi.sh
```
Output:
```
-rw-r--r-- 1 yourname yourname 27 Dec  4 09:10 hi.sh
bash: ./hi.sh: Permission denied
```

`chmod +x` adds execute permission. Now it runs:

```bash
chmod +x hi.sh
ls -l hi.sh
./hi.sh
```
Output:
```
-rwxr-xr-x 1 yourname yourname 27 Dec  4 09:10 hi.sh
hello from a script
```

### 8) Files you are not allowed to touch

System files belong to `root`. `/usr/bin/ls` is the `ls` program itself; `/etc/passwd` lists the accounts; `/etc/shadow` holds the password data.

```bash
ls -l /usr/bin/ls /etc/passwd /etc/shadow
```
Output (sizes and dates will differ):
```
-rw-r--r-- 1 root root     1656 May  8  2026 /etc/passwd
-rw-r----- 1 root shadow    942 May 22  2025 /etc/shadow
-rwxr-xr-x 1 root root   138216 Feb  8  2024 /usr/bin/ls
```

Anyone may read `/etc/passwd`, but `/etc/shadow` is readable only by `root` and the `shadow` group, so you are refused:

```bash
cat /etc/shadow
```
Output:
```
cat: /etc/shadow: Permission denied
```

You also cannot hand a file to someone else. Only the administrator can change the owner:

```bash
chown root notes.txt
```
Output:
```
chown: changing ownership of 'notes.txt': Operation not permitted
```

### Common problems

| What you see | What it usually means | What to do |
|--------------|----------------------|------------|
| `bash: ./script.sh: Permission denied` | The script is not executable | `chmod +x script.sh` |
| `bash: file: Permission denied` when saving or appending | The file has no `w` for you | Check with `ls -l`. If it is your file, `chmod u+w file` |
| `cd: ...: Permission denied` | The directory has no `x` for you | `ls -ld` the directory. If it is yours, `chmod u+x` |
| `WARNING: UNPROTECTED PRIVATE KEY FILE!` | An SSH key can be read by other people | `chmod 600` the key file |
| `chmod: changing permissions ...: Operation not permitted` | The file is not yours | Only the owner can change permissions |
| `chmod` seems to do nothing under `/mnt/c` | Windows drives do not keep Linux permissions | Work in your Linux home instead |

## Exercises

Start the exercises from the course folder. The paths in the solutions are written from there.

```bash
cd ~/Bioinformatic_Fridays
```
No output is expected when this command succeeds.

1) In `workspace`, create a file called `exercise.txt` containing the word `test`. What permissions does it get by default?

2) Make `exercise.txt` read-only for everyone, using symbolic mode. Then try to append a line to it. What happens?

3) Set `exercise.txt` to `640` using numeric mode. Say in words who can do what.

4) Which numeric mode gives `rwxr-xr-x`? Which gives `rw-------`?

5) Create a file `check.sh` containing the line `echo "ok"`. Make it executable and run it.

6) Challenge: Make a directory called `locked`, remove the owner's execute permission, and try to `cd` into it. Explain the error, then fix it.

## Solutions

### Solution 1
```bash
echo "test" > workspace/exercise.txt
ls -l workspace/exercise.txt
```
Output (the date will differ):
```
-rw-r--r-- 1 yourname yourname 5 Dec  4 09:14 workspace/exercise.txt
```
The default is `rw-r--r--` (644).

### Solution 2
```bash
chmod a-w workspace/exercise.txt
ls -l workspace/exercise.txt
echo "more" >> workspace/exercise.txt
```
Output:
```
-r--r--r-- 1 yourname yourname 5 Dec  4 09:14 workspace/exercise.txt
bash: workspace/exercise.txt: Permission denied
```
`a-w` removes write permission for all three classes, so the append is refused.

### Solution 3
```bash
chmod 640 workspace/exercise.txt
ls -l workspace/exercise.txt
```
Output:
```
-rw-r----- 1 yourname yourname 5 Dec  4 09:14 workspace/exercise.txt
```
The digits are 6, 4, 0. The owner (6 = 4+2) can read and write. The group (4) can only read. Everyone else (0) has no access.

### Solution 4
`755` gives `rwxr-xr-x` (7 = rwx, 5 = r-x, 5 = r-x). `600` gives `rw-------`.

### Solution 5
```bash
echo 'echo "ok"' > workspace/check.sh
chmod +x workspace/check.sh
workspace/check.sh
```
Output:
```
ok
```
A path that contains a slash, such as `workspace/check.sh`, is run directly. From inside `workspace` you would write `./check.sh`.

### Solution 6
```bash
mkdir workspace/locked
chmod u-x workspace/locked
cd workspace/locked
```
Output:
```
bash: cd: workspace/locked: Permission denied
```
On a directory, `x` means "may enter". With it removed, `cd` is refused even though you own the directory. Fix it:
```bash
chmod u+x workspace/locked
ls -ld workspace/locked
```
Output:
```
drwxr-xr-x 2 yourname yourname 4096 Dec  4 09:14 workspace/locked
```
