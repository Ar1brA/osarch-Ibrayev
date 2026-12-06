# Lab 7 — CLI dojo

Pair: Ibrayev Arman | Date: 06.12.2026

| # | Challenge | Command | Time |
| 1 | Print the full path of the folder you are in | `cd` | 17.54 |
| 2 | Create `C:\dojo\a\b\c` with one command | `mkdir C:\dojo\a\b\c` | 17.55 |
| 3 | Write today's date into `C:\dojo\info.txt` | `date /t > C:\dojo\info.txt` | 17.57 |
| 4 | Add the computer name to the end of that file, then print the file | `echo %COMPUTERNAME% >> C:\dojo\info.txt && type C:\dojo\info.txt` | 17.58 |
| 5 | Print your home folder and computer name from environment variables | `echo %USERPROFILE% %COMPUTERNAME%` | 18.00 |
| 6 | List every `.exe` in `C:\Windows\System32` whose name starts with `net` | `dir C:\Windows\System32\net*.exe` | 18.00 |
| 7 | Count the `.dll` files in System32 — one number on the screen | `dir /b C:\Windows\System32\*.dll \| find /c /v ""` | 18.01 |
| 8 | Show only your IPv4 address and default gateway lines | `ipconfig \| findstr /i "IPv4 Gateway"` | 18.02 |
| 9 | Show the MAC address of your network adapter | `getmac` | 18.02 |
| 10 | Ping your default gateway exactly two times | `ping -n 2 <IP_твоего_шлюза>` | 18.02 |
| 11 | Find the IP address of `ubuntu.com` and which DNS server answered | `nslookup ubuntu.com` | 18.03 |
| 12 | Show the route to `8.8.8.8` without name lookups | `tracert -d 8.8.8.8` | 18.03 |
| 13 | Show which PID is listening on port 135 | `netstat -ano \| findstr :135` | 18.03 |
| 14 | Turn that PID into a program name — one command | `tasklist /fi "PID eq <PID_из_задачи_13>"` | 18.04 |
| 15 | Start Notepad, then end it from the command line | `start notepad` / `taskkill /im notepad.exe /f` | 18.04 |
| 16 | List every `svchost.exe` with the services running inside it | `tasklist /svc /fi "imagename eq svchost.exe"` | 18.05 |
| 17 | List the files in `C:\Windows\Logs` (and below) changed in the last 7 days | `forfiles /p C:\Windows\Logs /s /d -7` | 18.07 |
| 18 | Show when this machine last booted — one line only (Administrator) | `systeminfo \| findstr /i "Boot Time"` | 18.07 |
| 19 | Mirror `C:\dojo` to `C:\dojo-copy`, skip `*.txt` files, and write a log file | `robocopy C:\dojo C:\dojo-copy /mir /xf *.txt /log:C:\dojo-copy.log` | 18.10 |
| 20 | Check the protected system files without repairing them (Administrator) | `sfc /verifyonly` | 18.15 |

## Five hardest
`evidence/output-for-five-hardest.txt` — output of challenges 1, 5, 7, 8, 9.

## What did not work the first time
- Challenge 18 and 20 returned "Access is denied" in the regular Command Prompt; fixed by running them in an elevated (Administrator) Command Prompt window.
- Challenge 3 (`date`) waited for user input until I used the `/t` switch (`date /t`).
AI use:
I used Gemini to explain the assignment and to write a proper README file.
