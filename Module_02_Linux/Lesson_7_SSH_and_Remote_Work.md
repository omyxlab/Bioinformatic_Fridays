# Lesson 7 — SSH and Remote Work

## Learning Objectives
- Explain what [SSH](../GLOSSARY.md#ssh) is and why bioinformaticians work on remote servers
- Tell your own machine apart from the remote server
- Connect to a server with `ssh` and handle the first-connection fingerprint check
- Do on the server the same work you have done on your own machine
- Copy files in both directions with [`scp`](../GLOSSARY.md#scp), using paths on both machines
- Copy and synchronise folders with [`rsync`](../GLOSSARY.md#rsync), and say when it is a better choice than `scp`
- Check that a copied file is intact with a checksum
- Diagnose the common SSH, `scp`, and `rsync` errors

> **Note:** This lesson uses the class server that your facilitator provides. Your account on it is separate from everyone else's, so you can experiment freely in your own home directory. If you are working through the course without a facilitator, read the lesson and skip the hands-on parts.

## Conceptual Overview

### Why work on a remote machine

Real sequencing projects outgrow a laptop. Assembling a genome or mapping millions of reads needs more memory, more processor cores, and more disk than most personal computers have, and an analysis can run for hours or days. So the heavy work is done on a **server**: a powerful computer, usually in a data centre, that you reach over the network. Your laptop becomes the place where you type and read results.

**SSH** (Secure Shell) is the standard way to do it. It opens a terminal on the server that behaves exactly like the one on your own machine, and everything you send is encrypted. **`scp`** (secure copy) uses the same connection to move files between the two machines.

### Local and remote

The most important idea in this lesson is that there are now **two computers**, each with its own files:

```
  YOUR MACHINE  ("local")                          THE SERVER  ("remote")
 +----------------------------+                  +-----------------------------+
 |  your terminal             |                  |                             |
 |                            |  ---- ssh ---->  |  a terminal that runs ON    |
 |  /home/you/                |                  |  the server                 |
 |    Bioinformatic_Fridays/  |                  |  /home/<username>/          |
 |      Training/             |  <--- scp -----> |    Bioinformatic_Fridays/   |
 |                            |  ----- scp ----> |      Training/              |
 +----------------------------+                  +-----------------------------+
```

When you run `ssh`, your terminal window *becomes* a window onto the server. Every command you type then runs **on the server**, on the server's files. Your own files are untouched and unseen until you disconnect with `exit`. To move a file from one machine to the other, you use `scp`, and you run it from your **own** machine.

To avoid confusion, **look at the prompt**. It shows `username@machine-name`, so you can always tell which computer you are typing on. Many people keep two terminal windows open: one local, one connected to the server.

### What you need

Your facilitator makes your account when you arrive, and gives you three things:

| You need | What it looks like | In the commands below |
|----------|-------------------|-----------------------|
| Your username | Your first name in lower case, such as `ngozi` | `<username>` |
| The server's address | `203.0.113.10` or a name such as `class.example.org` | `<server-address>` |
| Your starting password | The same for everyone. You change it the first time you log in | You type it when asked |

The commands in this lesson contain **placeholders** in angle brackets. Replace each one, **including the angle brackets**, with your own value. If your username is `ngozi` and the address is `203.0.113.10`, then

```
ssh <username>@<server-address>
```

becomes

```
ssh ngozi@203.0.113.10
```

If you type the angle brackets themselves, the command will fail.

> **On WSL (your own machine):** "Local" is your Ubuntu terminal. Open a second Ubuntu window if you want to keep a local terminal beside the server one.
>
> **On TLJH (shared server):** "Local" is your TLJH terminal. Your files are on the TLJH server, so files you copy "to your machine" land in your TLJH home directory. The commands are the same.

Your account on the class server is already set up like your own machine. Your home directory already contains `~/Bioinformatic_Fridays/Training`, with the same files in the same places, so all the commands you have practised in this module work there unchanged.

### The first-connection check

The first time you connect to a server, `ssh` has no way to know that it is the real one and not an impostor. So it shows you the server's [**fingerprint**](../GLOSSARY.md#fingerprint), a short code that identifies the server, and asks you to confirm. Your facilitator will show the real fingerprint on a slide. Compare the two. If they match, type `yes`. `ssh` then remembers the server in a file called `~/.ssh/known_hosts`. If the fingerprint ever changes later, `ssh` warns you loudly, because that can mean someone is impersonating the server.

### How `scp` is written

`scp` works like `cp`: the source comes first, the destination second. A path on the remote machine is written `user@server:path`. **The colon is what tells `scp` the path is remote.**

```
scp  <username>@<server-address>:Bioinformatic_Fridays/practice/attendees.csv  .
```

| Part | Meaning |
|------|---------|
| `scp` | The command. The **source** comes first and the **destination** second, just like `cp` |
| `<username>@<server-address>` | Which account on which server |
| `:` | The colon marks the path that follows as being **on the server** |
| `Bioinformatic_Fridays/practice/attendees.csv` | The path on the server. It has no leading `/`, so it is read from your home directory there |
| `.` | The destination, on **your** machine. `.` means the current directory |

The path after the colon is read from your **home directory on the server**, unless it starts with `/`. Everything you learned in [Lesson 3](Lesson_3_Absolute_and_Relative_Paths.md) applies to both ends, so keep track of which machine each path belongs to.

| What you want | Command |
|---------------|---------|
| Upload one file | `scp myfile.txt <username>@<server-address>:Bioinformatic_Fridays/practice/` |
| Download one file | `scp <username>@<server-address>:Bioinformatic_Fridays/practice/attendees.csv .` |
| Download a whole folder | `scp -r <username>@<server-address>:Bioinformatic_Fridays/practice ~/Bioinformatic_Fridays/` |

The `-r` option means "recursive": it copies a directory and everything in it. **Always run `scp` from your own machine's terminal**, never from inside an `ssh` session. If you are connected to the server and run `scp`, you are copying between places on the server.

### A second way to copy: `rsync`

`scp` copies what you name, every time. **`rsync`** does the same job over the same SSH connection, but it first compares the two sides and sends only what is **different**. For a one-off copy of a small file the two are equivalent. For a folder you copy again and again, or a big file over a slow connection, `rsync` saves a great deal of time, and many people use it for everything.

It is written like `scp` and `cp`: source, then destination, and a remote path has the same `user@server:path` form.

```
rsync -av  SOURCE  DESTINATION
```

`-av` is two options written together (Lesson 2): `-a` and `-v`. These are the options you will use most:

| Option | Meaning |
|--------|---------|
| `-a` | "Archive". Copies folders and everything inside them, and keeps permissions and modification times |
| `-v` | "Verbose". Lists each file as it is copied |
| `-n` | "Dry run". Shows what **would** be copied and copies nothing. Use it to check before a big transfer |
| `-P` | Shows progress for each file, and keeps a half-copied file so that an interrupted copy can carry on |

**The trailing slash matters.** This is the one thing about `rsync` that catches everybody. A slash at the end of the **source** changes what is copied:

```
rsync -av  practice   dest/     copies the folder itself:     dest/practice/attendees.csv
rsync -av  practice/  dest/     copies what is inside it:     dest/attendees.csv
```

`scp -r` always copies the folder itself, like the first line. When you want the contents of a folder in a new place, put the slash on the source.

Here is how the two compare:

| | `scp` | `rsync` |
|---|-------|---------|
| What it copies | Everything you name, every time | Only what is new or changed |
| Run it a second time | Copies it all again | Sends nothing, because nothing has changed |
| An interrupted copy | Starts again from the beginning | With `-P`, carries on where it stopped |
| Preview before copying | No | Yes, with `-n` |
| Keeps modification times | Only with `-p` | Yes, with `-a` |
| Needs | Just SSH | `rsync` installed on **both** machines |
| Trailing slash | Makes no difference | Changes the result |
| Best for | A quick copy of one file | Folders, repeated copies, and big files |

If `rsync` is missing on your own machine, install it with `sudo apt install rsync`. The class server already has it.

> **Warning:** `rsync` has an option called `--delete`, which makes the destination match the source exactly by **deleting** anything extra there. Do not use it until you are completely sure which side is which.

### Checking that a copy is intact

For a small text file, you can look. For a 25 MB sequencing file, you cannot. A [**checksum**](../GLOSSARY.md#checksum) is a short code worked out from a file's exact contents. If two files have the same checksum they are identical; change a single character and the checksum changes completely. `md5sum` prints one. After copying an important file, compare the checksum on both machines.

## Worked Examples

Every output that depends on the server (its name, address, and fingerprint, and the speed and dates) is an **example**. Yours will differ. Outputs of commands that run on the course files are the same as you have seen before.

### Part A: Connect and look around

#### 1) Connect

From your own terminal:

```bash
ssh <username>@<server-address>
```

The first time, you will see the fingerprint question. Compare the code with the one your facilitator shows, then type `yes`:

```
The authenticity of host '203.0.113.10 (203.0.113.10)' can't be established.
ED25519 key fingerprint is SHA256:xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added '203.0.113.10' (ED25519) to the list of known hosts.
```

Then it asks for your password. At this first login, type the **starting password** your facilitator gave you. **Nothing appears as you type it.** Not even dots. This is normal. Type it carefully and press Enter.

```
ngozi@203.0.113.10's password:
```

Because the starting password is the same for everyone, the server now makes you choose your own before it lets you in. Follow the prompts. Type the starting password once more as the "current" password, then your new password twice. Again, nothing shows as you type:

```
You are required to change your password immediately (administrator enforced).
Changing password for ngozi.
Current password:
New password:
Retype new password:
passwd: password updated successfully
Connection to 203.0.113.10 closed.
```

The server usually closes the connection at this point. That is normal. Connect again, and this time use your **new** password. You will not be asked about the fingerprint again, because `ssh` has already remembered the server:

```bash
ssh <username>@<server-address>
```

```
ngozi@203.0.113.10's password:
```

> **Tip:** Choose a password you will remember. The server turns down weak ones with a message such as `BAD PASSWORD: The password is shorter than 8 characters` or `BAD PASSWORD: The password fails the dictionary check - it is based on a dictionary word`. If that happens, simply try again with a longer one that is not a plain word and does not contain your username. You will type this password for every `ssh`, `scp`, and `rsync` command in the rest of this lesson. If you forget it, ask your facilitator, who can give you the starting password again.

After a welcome message, the prompt changes. The name after the `@` is now the server's name:

```
ngozi@class-server:~$
```

You are now working on the server.

#### 2) Look around

Check who and where you are:

```bash
whoami
hostname
pwd
```
Output (example):
```
ngozi
class-server
/home/ngozi
```

`hostname` is the machine's name, which is different from your own computer's. Now list your home directory and the course data:

```bash
ls
ls Bioinformatic_Fridays/Training
```
Output:
```
Bioinformatic_Fridays
long_reads  make_attendees.sh  short_reads
```

The `Training` folder is already there, with one extra file, `make_attendees.sh`, that you will use below.

Other people have accounts on this machine too, as you can see in `/home`. But you cannot open their folders (Lesson 5):

```bash
ls /home
ls /home/chidi
```
Output (example):
```
chidi  ngozi  tunde
ls: cannot open directory '/home/chidi': Permission denied
```

#### 3) Run a familiar command

Everything from this module works here. Count the reads in the Ebola file, which is exactly the number you got on your own machine:

```bash
cd ~/Bioinformatic_Fridays
wc -l Training/short_reads/paired/SRR1553607_1.fastq
```
Output:
```
813780 Training/short_reads/paired/SRR1553607_1.fastq
```

### Part B: Practise on the server

You will do some work on the server and then bring it home. Keep it all in one folder, called `practice`, so that it is easy to copy.

#### 4) Make a practice folder

```bash
mkdir -p ~/Bioinformatic_Fridays/practice
cd ~/Bioinformatic_Fridays/practice
pwd
```
Output (the other commands print nothing):
```
/home/ngozi/Bioinformatic_Fridays/practice
```

#### 5) Read a script before you run it

`Training` contains a script that makes a small table of fictional attendees. **Never run a script you have not looked at.** It can do anything its author wrote. The relative path `../Training/make_attendees.sh` goes up one level from `practice` and then down into `Training` (Lesson 3). Look at the top of it:

```bash
head -n 12 ../Training/make_attendees.sh
```
Output:
```
#!/usr/bin/env bash
#
# make_attendees.sh
#
# Purpose : Create a small mock class roster called attendees.csv, so that
#           you have a table of data to practise on.
# Usage   : ./make_attendees.sh
#           Run it from the folder where you want the file to be created.
# Output  : attendees.csv in the current directory (an existing file with the
#           same name is overwritten).
# Notes   : Every name here is made up. Any resemblance to a real person is
#           coincidence.
```

This is the anatomy from Lesson 6: a shebang, then a header that tells you what the script does and how to run it. To read the rest, open it with `less ../Training/make_attendees.sh` (press **q** to leave).

#### 6) Run it

The script writes its file into the folder you run it from, so run it from `practice`:

```bash
../Training/make_attendees.sh
```
Output (the date will differ):
```
Created attendees.csv on Fri Dec  4 09:11:02 WAT 2026.
It has 25 lines: one header line plus one line per attendee.
The first three lines are:
id,name,institution,track,sessions_attended
1,Ngozi Adeyemi,Example University,Python,8
2,Tunde Bakare,Sample Institute,R,6
```

You now have a CSV table to work with:

```bash
ls -l
```
Output (example):
```
total 4
-rw-r--r-- 1 ngozi ngozi 1035 Dec  4 09:11 attendees.csv
```

#### 7) Analyse it with what you know

Use the tools from Lesson 4. How many attendees are on each track? Take column 4, drop the header, sort, and count:

```bash
cut -d, -f4 attendees.csv | tail -n +2 | sort | uniq -c
```
Output:
```
     14 Python
     10 R
```

How many from each institution (column 3)?

```bash
cut -d, -f3 attendees.csv | tail -n +2 | sort | uniq -c
```
Output:
```
      6 Demo Research Centre
      6 Example University
      6 Placeholder College
      6 Sample Institute
```

And who is on the R track? `grep` keeps the rows that contain `,R,`, and `cut` keeps the name column:

```bash
grep ",R," attendees.csv | cut -d, -f2
```
Output:
```
Tunde Bakare
Funmi Ogunleye
Sipho Dlamini
Mei Lin
Liam Connor
Omar Haddad
Yuki Tanaka
Ibrahim Sule
Hannah Brooks
Zainab Yusuf
```

#### 8) Turn it into a script

A pipeline you will run again is worth saving. Create `track_counts.sh` with `nano`:

```bash
nano track_counts.sh
```

Type in:

```bash
#!/usr/bin/env bash
#
# track_counts.sh
# Purpose : Count how many attendees are on each track (Python or R).
# Usage   : ./track_counts.sh attendees.csv
# Input   : a CSV file with the track in column 4 and a header line

cut -d, -f4 "$1" | tail -n +2 | sort | uniq -c
```

Save and exit, then make it executable and run it, giving the CSV as the argument (Lesson 6):

```bash
chmod +x track_counts.sh
./track_counts.sh attendees.csv
```
Output:
```
     14 Python
     10 R
```

#### 9) Take a fingerprint of the file

Before copying `attendees.csv` home, record its checksum:

```bash
md5sum attendees.csv
```
Output:
```
3e31f2e9b6ed9a6a8ac439da3f403083  attendees.csv
```

Everyone who ran the script will get this same code, because everyone's file has exactly the same contents.

#### 10) Disconnect

```bash
exit
```
Output (example):
```
logout
Connection to 203.0.113.10 closed.
```

Your prompt is your own machine's again. You are back on **local**.

### Part C: Bring your work home

From here on, run everything in your **own** terminal, not on the server.

#### 11) Download a file

Copy `attendees.csv` from the server into your course folder. The `~/Bioinformatic_Fridays/` at the end is the local destination:

```bash
scp <username>@<server-address>:Bioinformatic_Fridays/practice/attendees.csv ~/Bioinformatic_Fridays/
```

It asks for your password again, then shows a progress line (example):
```
ngozi@203.0.113.10's password:
attendees.csv                                   100% 1035    28.4KB/s   00:00
```

Check that it arrived, and that it is identical to the server's copy, by comparing checksums:

```bash
md5sum ~/Bioinformatic_Fridays/attendees.csv
```
Output:
```
3e31f2e9b6ed9a6a8ac439da3f403083  /home/yourname/Bioinformatic_Fridays/attendees.csv
```

The code matches the one from Example 9. The file is intact.

#### 12) Upload a file

Make a small file on your own machine and send it the other way. The source is now local, and the destination is on the server:

```bash
echo "Hello from my own computer" > ~/Bioinformatic_Fridays/local_note.txt
scp ~/Bioinformatic_Fridays/local_note.txt <username>@<server-address>:Bioinformatic_Fridays/practice/
```
Output (example):
```
ngozi@203.0.113.10's password:
local_note.txt                                  100%   27     0.9KB/s   00:00
```

You can run a single command on the server without opening a session. Put the command after the `ssh` part, and the output comes back to your terminal:

```bash
ssh <username>@<server-address> ls Bioinformatic_Fridays/practice
```
Output (example):
```
ngozi@203.0.113.10's password:
attendees.csv  local_note.txt  track_counts.sh
```

#### 13) Bring the whole practice folder home

`-r` copies a folder and everything inside it. The destination, your course folder, already exists, so the folder `practice` lands inside it:

```bash
scp -r <username>@<server-address>:Bioinformatic_Fridays/practice ~/Bioinformatic_Fridays/
```
Output (example):
```
ngozi@203.0.113.10's password:
attendees.csv                                   100% 1035    31.2KB/s   00:00
local_note.txt                                  100%   27     0.9KB/s   00:00
track_counts.sh                                 100%  270     8.1KB/s   00:00
```

Now everything you made on the server is on your own machine. Run your script here, to prove it:

```bash
cd ~/Bioinformatic_Fridays/practice
./track_counts.sh attendees.csv
```
Output:
```
     14 Python
     10 R
```

If the script says `Permission denied`, it lost its execute permission in transit. Restore it with `chmod +x track_counts.sh` (Lesson 5).

#### 14) The same download, a second way

Example 13 brought the folder home with `scp -r`. Now do the same job with `rsync`, into a **different** folder so that you can compare the two results. The slash at the end of the source means "copy what is inside `practice`":

```bash
rsync -av <username>@<server-address>:Bioinformatic_Fridays/practice/ ~/Bioinformatic_Fridays/practice_rsync/
```
Output (example; the byte counts will differ):
```
ngozi@203.0.113.10's password:
receiving incremental file list
created directory /home/yourname/Bioinformatic_Fridays/practice_rsync
./
attendees.csv
local_note.txt
track_counts.sh

sent 73 bytes  received 1,619 bytes  3,384.00 bytes/sec
total size is 1,332  speedup is 0.79
```

`rsync` lists each file it copies, then a summary of how much data moved. Now check that the two copies are the same. `diff -r` compares two folders, file by file, and prints only the differences, so silence means they are identical:

```bash
diff -r ~/Bioinformatic_Fridays/practice ~/Bioinformatic_Fridays/practice_rsync
```
No output is expected when the two folders are identical.

Two commands, two different ways, the same result.

#### 15) Run it again

This is where the two commands part ways. Repeat the `rsync` command exactly:

```bash
rsync -av <username>@<server-address>:Bioinformatic_Fridays/practice/ ~/Bioinformatic_Fridays/practice_rsync/
```
Output (example):
```
ngozi@203.0.113.10's password:
receiving incremental file list

sent 36 bytes  received 148 bytes  368.00 bytes/sec
total size is 1,332  speedup is 7.24
```

No file names are listed, because there was nothing to copy: everything on both sides already matched. Running `scp -r` a second time would have copied all three files again. For three tiny files that makes no difference, but for a folder of sequencing data it can be the difference between a second and an hour.

#### 16) Change one file and sync it up

Add a line to one file in your local copy:

```bash
echo "added after the first copy" >> ~/Bioinformatic_Fridays/practice_rsync/local_note.txt
```
No output is expected when this command succeeds.

Now send your folder back to the server. First **preview** it with `-n`, so that nothing is changed yet:

```bash
rsync -avn ~/Bioinformatic_Fridays/practice_rsync/ <username>@<server-address>:Bioinformatic_Fridays/practice/
```
Output (example):
```
ngozi@203.0.113.10's password:
sending incremental file list
local_note.txt

sent 148 bytes  received 19 bytes  334.00 bytes/sec
total size is 1,359  speedup is 8.14 (DRY RUN)
```

Only the one changed file is listed, and `(DRY RUN)` at the end confirms that nothing was copied. The folder holds three files, but only one differs. Run the same command without `-n` to do it for real:

```bash
rsync -av ~/Bioinformatic_Fridays/practice_rsync/ <username>@<server-address>:Bioinformatic_Fridays/practice/
```
Output (example):
```
ngozi@203.0.113.10's password:
sending incremental file list
local_note.txt

sent 246 bytes  received 35 bytes  562.00 bytes/sec
total size is 1,359  speedup is 4.84
```

This is how `rsync` is normally used: keep a folder on your own machine, and run one command whenever you want the server to match it. Previewing with `-n` first is a good habit.

### Common problems

| What you see | What it usually means | What to do |
|--------------|----------------------|------------|
| `ssh: Could not resolve hostname <server-address>` | You typed the placeholder literally, or mistyped the address | Replace `<server-address>` with the real address, with no angle brackets |
| `ssh: connect to host ... port 22: Connection timed out` | The address is wrong, or the network blocks SSH | Check the address, then tell your facilitator. Some networks block it |
| `ssh: connect to host ... port 22: Connection refused` | The server is not accepting connections | Tell your facilitator |
| `Permission denied, please try again.` | The username or password is wrong. Remember that nothing shows as you type | Check the username spelling, and type the password slowly. Capital letters count. After your first login, use your **new** password, not the starting one |
| `BAD PASSWORD: ...` while choosing a new password | The server refuses weak passwords | Try a longer one that is not a plain word and does not contain your username |
| The connection closes right after you change your password | This is normal | Connect again with `ssh` and type the new password |
| `WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!` | The server's fingerprint no longer matches the one `ssh` saved. This happens if the server was rebuilt, but it can also mean impersonation | Ask your facilitator before doing anything. If the change is expected, `ssh-keygen -R <server-address>` removes the old entry |
| `scp: ...: No such file or directory` | A path is wrong on one of the two machines | Log in and check the remote path with `ls`. Remember a remote path is read from your home on the server |
| `scp` seems to copy the wrong thing, or fails with a local error | You ran `scp` inside the `ssh` session | Type `exit` and run it from your own machine |
| `Connection to ... closed by remote host`, or the terminal freezes | The connection dropped | Close the window and connect again. Anything that was running on the server stops |
| `rsync: command not found` | `rsync` is not installed on your machine | `sudo apt install rsync` |
| `rsync: connection unexpectedly closed` or `rsync error: remote command not found` | `rsync` is missing on the **other** machine, or the SSH login failed | Check that plain `ssh` works first, and that `rsync` is installed at both ends |
| Your files ended up in `practice/practice/`, or the folder is missing | The trailing slash on the source was wrong | Slash on the source copies the contents; no slash copies the folder itself |

## Going further (optional)

### SSH keys instead of passwords

Typing a password every time is tedious, and passwords can be guessed. An **SSH key** is a pair of files: a **public** key that you place on the server, which acts as a lock, and a **private** key that stays on your machine, which acts as the only key that fits it. If they match, you are let in without a password.

```bash
ssh-keygen -t ed25519 -C "<your-email>"
ssh-copy-id <username>@<server-address>
```

The first command creates the pair in `~/.ssh` (press Enter to accept the defaults). The second installs the public key on the server. The private key must be readable only by you, which is why SSH refuses a key with loose permissions: `chmod 600 ~/.ssh/id_ed25519` fixes it (Lesson 5). **Never share the private key.** It is the same key type you will use to connect to GitHub in [Module 3](../Module_03_GitHub/README.md), so if you make one now, you can reuse it there.

### Keeping a job running after you disconnect

When your connection drops, anything running in that session stops. For analyses that take hours, use `tmux`, which keeps a terminal alive on the server independent of your connection:

| Command | What it does |
|---------|--------------|
| `tmux new -s work` | Starts a new session called `work` |
| **Ctrl+b**, then **d** | Detaches: you leave it running and return to the normal shell |
| `tmux ls` | Lists your sessions |
| `tmux attach -t work` | Re-enters the session, even after you have disconnected and reconnected |
| `exit` (inside tmux) | Ends the session |

### Resuming a big copy

For a big file over a slow or unreliable connection, add `-P` to `rsync`:

```bash
rsync -avP <username>@<server-address>:Bioinformatic_Fridays/practice/ ~/Bioinformatic_Fridays/practice_rsync/
```

It shows progress, and if the connection drops half way through a file, you simply run **the identical command again** and it carries on from where it stopped. `scp` would start that file again from the beginning.

## Exercises

1) Connect to the server. (The first time, you will be asked to choose a new password, and then you connect again.) What are your username, the server's hostname, and your home directory path?

2) On the server, count the reads in `~/Bioinformatic_Fridays/Training/short_reads/paired/SRR1553607_1.fastq`. Is the number the same as on your own machine? Why?

3) In your `practice` folder on the server, create `attendees.csv` with the provided script. How many attendees are on the R track?

4) Write `institution_counts.sh`. It takes the CSV as its first argument and prints how many attendees come from each institution. Make it executable and run it on `attendees.csv`.

5) From your own machine, download `attendees.csv` and `institution_counts.sh` into `~/Bioinformatic_Fridays/practice` with a single `scp` command. (Hint: put the remote path in quotes and use `*`.)

6) On your own machine, run `institution_counts.sh` on the downloaded CSV. Does it give the same answer as on the server?

7) Challenge: Make a file on your own machine, upload it to the server's `practice` folder, and use checksums on both machines to prove the copy is identical.

8) Download your `practice` folder a second time, now with `rsync`, into `~/Bioinformatic_Fridays/practice_rsync`. Use `diff -r` to show that it is identical to the copy you made with `scp`.

9) Add a line to one file in `practice_rsync`. Preview the upload to the server with `-n`, then do it for real. How many files were sent, and why?

10) Challenge: What would be created if you left the trailing slash **off** the source in Exercise 8 (`...Bioinformatic_Fridays/practice` instead of `...Bioinformatic_Fridays/practice/`)? Say what you expect, then explain why.

## Solutions

### Solution 1
```bash
ssh <username>@<server-address>
whoami
hostname
pwd
```
Output (example):
```
ngozi
class-server
/home/ngozi
```

### Solution 2
```bash
wc -l ~/Bioinformatic_Fridays/Training/short_reads/paired/SRR1553607_1.fastq
```
Output (the path shows your own home):
```
813780 /home/ngozi/Bioinformatic_Fridays/Training/short_reads/paired/SRR1553607_1.fastq
```
It is the same, 813,780 lines or 203,445 reads. The server's `Training` folder is a copy of the same course data.

### Solution 3
```bash
mkdir -p ~/Bioinformatic_Fridays/practice
cd ~/Bioinformatic_Fridays/practice
../Training/make_attendees.sh
grep -c ",R," attendees.csv
```
Output of the last command:
```
10
```
`grep -c` counts the lines that contain `,R,`: ten attendees are on the R track.

### Solution 4
```bash
nano institution_counts.sh
```
Contents:
```bash
#!/usr/bin/env bash
#
# institution_counts.sh
# Purpose : Count how many attendees come from each institution.
# Usage   : ./institution_counts.sh attendees.csv
# Input   : a CSV file with the institution in column 3 and a header line

cut -d, -f3 "$1" | tail -n +2 | sort | uniq -c
```
Then:
```bash
chmod +x institution_counts.sh
./institution_counts.sh attendees.csv
```
Output:
```
      6 Demo Research Centre
      6 Example University
      6 Placeholder College
      6 Sample Institute
```

### Solution 5
First `exit` the server, then, from your own machine:
```bash
mkdir -p ~/Bioinformatic_Fridays/practice
scp '<username>@<server-address>:Bioinformatic_Fridays/practice/*' ~/Bioinformatic_Fridays/practice/
```
Output (example):
```
ngozi@203.0.113.10's password:
attendees.csv                                   100% 1035    28.4KB/s   00:00
institution_counts.sh                           100%  252     7.9KB/s   00:00
```
The quotes stop your own shell from trying to expand the `*` against local files. They pass it on, so the server expands it. This also downloads any other files in `practice`.

### Solution 6
```bash
cd ~/Bioinformatic_Fridays/practice
./institution_counts.sh attendees.csv
```
Output:
```
      6 Demo Research Centre
      6 Example University
      6 Placeholder College
      6 Sample Institute
```
The answer is identical, because the file and the script are identical. If it says `Permission denied`, run `chmod +x institution_counts.sh` first.

### Solution 7
On your own machine:
```bash
echo "a file made on my own computer" > ~/Bioinformatic_Fridays/my_file.txt
md5sum ~/Bioinformatic_Fridays/my_file.txt
scp ~/Bioinformatic_Fridays/my_file.txt <username>@<server-address>:Bioinformatic_Fridays/practice/
ssh <username>@<server-address> md5sum Bioinformatic_Fridays/practice/my_file.txt
```
The two `md5sum` lines print the same long code (yours is not shown here, because it depends on the exact text you typed). If the codes match, the file arrived intact.

### Solution 8
```bash
rsync -av <username>@<server-address>:Bioinformatic_Fridays/practice/ ~/Bioinformatic_Fridays/practice_rsync/
diff -r ~/Bioinformatic_Fridays/practice ~/Bioinformatic_Fridays/practice_rsync
```
The `rsync` command lists the files it copies. The `diff -r` command prints nothing, which means the two folders are identical. The slash at the end of the source is what puts the files directly inside `practice_rsync` instead of in a folder within it.

### Solution 9
```bash
echo "another line" >> ~/Bioinformatic_Fridays/practice_rsync/local_note.txt
rsync -avn ~/Bioinformatic_Fridays/practice_rsync/ <username>@<server-address>:Bioinformatic_Fridays/practice/
rsync -av ~/Bioinformatic_Fridays/practice_rsync/ <username>@<server-address>:Bioinformatic_Fridays/practice/
```
Both `rsync` runs list a single file, `local_note.txt`, and the preview ends with `(DRY RUN)`. **One** file was sent, because it is the only one that differs. `rsync` compares the two sides and skips everything that already matches, which is what makes it faster than `scp` for repeated copies.

### Solution 10
You would get a folder **inside** a folder: `~/Bioinformatic_Fridays/practice_rsync/practice/attendees.csv` and so on, instead of `~/Bioinformatic_Fridays/practice_rsync/attendees.csv`. Without the trailing slash, `rsync` copies the folder itself into the destination. With the slash, it copies the folder's contents. (`scp -r` always behaves like the no-slash version.)
