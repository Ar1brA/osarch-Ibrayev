# Robocopy — Reliable File Copying on Windows

**Robocopy** (*Robust File Copy*) is a built-in Windows command-line utility (available since Windows Vista and Server 2008) designed for reliable copying and mirroring of large amounts of data. Unlike standard File Explorer, it does not reset progress on network drops, supports long paths (>260 characters) out of the box, copies in multiple threads, and automatically retries on errors.

## Quick Start

### Basic Syntax

```cmd
robocopy "source" "destination" [file mask] [flags]
```

* **`"source"`** — source folder (quotes are required if the path contains spaces).
* **`"destination"`** — destination folder.
* **`[file mask]`** — optional filter, such as `*.pdf` or `*.*` (copies all files by default).
* **`[flags]`** — switches that control copy mode, speed, retries, and logging.

> **Important note on quotes and backslashes:** do not leave a trailing backslash right before a closing quote (`"D:\My Folder\"`) — Robocopy's parser treats `\"` as an escaped quote and breaks the command. Write `"D:\My Folder"` instead. For a drive root, use `D:\` (unquoted) or `"D:\\"`.

### All-Purpose Command for Large Transfers

```cmd
robocopy "D:\Source" "E:\Destination" /E /Z /J /MT:8 /R:3 /W:5 /LOG:"C:\copy.log" /TEE
```

Before running a real transfer, **always** perform a dry run by adding `/L` at the end of the command:

```cmd
robocopy "D:\Source" "E:\Destination" /E /Z /J /MT:8 /R:3 /W:5 /L
```

## Core Flags

### Copy & Structure

| Flag | Description |
| ----- | ----- |
| `/S` | Copy subfolders, **excluding empty ones** |
| `/E` | Copy all subfolders, **including empty ones** |
| `/LEV:n` | Copy only the top `n` levels of the folder tree |
| `/MOV` | Move files (delete from source after copying) |
| `/MOVE` | Move files **and folders** (delete from source after copying) |
| `/PURGE` | Delete files and folders in destination that no longer exist in source |
| `/MIR` | **Mirror** (`/E` + `/PURGE`). Deletes extra files in destination and overwrites destination folder security permissions |

### Reliability & Speed

| Flag | Description |
| ----- | ----- |
| `/Z` | Restartable mode — resumes an interrupted file from where it stopped (can lower network speed) |
| `/B` | Backup mode — bypasses access control restrictions (ACL) |
| `/ZB` | Uses `/Z`, and switches to `/B` if access is denied |
| `/J` | Unbuffered I/O (recommended by Microsoft for large files) |
| `/MT:n` | Multi-threaded copying (`n` from 1 to 128; default is `8`) |
| `/R:n` | Number of retries on failed copies (**default is 1,000,000**) |
| `/W:n` | Wait time between retries in seconds (**default is 30**) |

### Filters & Compatibility

| Flag | Description |
| ----- | ----- |
| `/FFT` | Assumes 2-second FAT timestamp precision (NTFS ↔ FAT32 / NAS) |
| `/XC` `/XN` `/XO` | Together, skip all files that already exist in the destination |
| `/XF mask` | Exclude files matching a name or wildcard (e.g., `/XF *.tmp`) |
| `/XD name` | Exclude folders matching a name or path (e.g., `/XD Temp node_modules`) |
| `/MAX:n` / `/MIN:n` | Exclude files larger / smaller than `n` bytes |
| `/MAXAGE:n` | Exclude files older than `n` days (or date `YYYYMMDD`) |

### Preview & Logging

| Flag | Description |
| ----- | ----- |
| `/L` | **Dry run** — lists actions only; copies, deletes, or changes nothing |
| `/LOG:file` | Write output to a log file (overwrites existing file) |
| `/LOG+:file` | Append output to an existing log file |
| `/UNILOG:file` | Write log output in Unicode encoding |
| `/TEE` | Output status to both the console window and the log file |
| `/V` | Verbose output (includes skipped files) |
| `/NP` | Do not display copy progress percentage |
| `/ETA` | Show estimated time of arrival (completion) |

## Ready-to-Use Recipes

* **Copy only missing files (leave existing files untouched):**

  ```cmd
  robocopy "D:\Source" "E:\Backup" /E /XC /XN /XO /R:3 /W:5
  ```

* **Copy only PDF documents:**

  ```cmd
  robocopy "D:\Docs" "E:\PDFs" *.pdf /E /R:3 /W:5
  ```

* **Back up a project without temp files or `node_modules`:**

  ```cmd
  robocopy "D:\Projects" "E:\Backup" /E /XD "node_modules" "Temp" /XF "*.tmp" /R:3 /W:5
  ```

* **Mirror a directory (test with `/L` first!):**

  ```cmd
  robocopy "D:\Source" "E:\Mirror" /MIR /R:3 /W:5 /L
  ```

## Exit Codes

Unlike most command-line tools, Robocopy exit codes from `0` to `7` **do not indicate an error**:

* `0` — No files needed to be copied; everything is already in sync.
* `1` — All required files were copied successfully.
* `2` — Extra files or directories exist in the destination (no failures).
* `3` — Files were copied, and extra files exist in the destination.
* **`8` or higher** — At least one copy failure occurred (check the log).

## Warnings & Common Pitfalls

1. **Always cap `/R` and `/W`.** Without limits, a single unreadable file can stall the job for nearly a year (`1,000,000 × 30 sec`).
2. **Be careful with `/MIR`.** Swapping the source and destination paths by mistake will wipe your data.
3. **If files appear "missing" after copying from a drive root (`D:\`).** The destination folder may inherit *Hidden* and *System* attributes. Check and clear them with:

   ```cmd
   attrib /d "E:\Destination"
   attrib -h -s "E:\Destination"
   ```

4. **Remember to remove `/L`.** If it stays in the command, Robocopy will report success without actually copying anything.

## Quick Demo Sandbox

Create test folders with 20 files and one empty folder:

```cmd
mkdir "C:\RoboDemo\Source\EmptyFolder"
mkdir "C:\RoboDemo\Source\Reports"
mkdir "C:\RoboDemo\Backup"
for /L %i in (1,1,20) do @echo demo > "C:\RoboDemo\Source\Reports\file_%i.txt"
```

1. **Preview:** `robocopy "C:\RoboDemo\Source" "C:\RoboDemo\Backup" /E /R:3 /W:5 /L`
2. **Copy:** remove `/L` and run again.
3. **Resume test:** delete a couple of files from `Backup\Reports`, add a new file to `Source\Reports`, and rerun the same command — only the missing files will be copied.

*Full built-in help in Windows:* `robocopy /?`

*Official documentation:* [Microsoft Learn — Robocopy](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/robocopy)
