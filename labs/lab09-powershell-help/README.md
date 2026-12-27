# Lab 9 — The help-system scavenger hunt

Pair:  Arman Ibrayev
Date: 27.12.2026

## What I did
Part 1: Fifteen Questions in PowerShell 7

Q1 — Stop a service

Answer: The cmdlet is Stop-Service, and the parameter -Force stops the service even when other services depend on it.
Path: Get-Command *service* → Get-Help Stop-Service -Parameter Force

Q2 — List folder contents recursively

Answer: The cmdlet is Get-ChildItem, and the parameter -Recurse makes it go into every subfolder.
Path: Get-Command *ChildItem* → Get-Help Get-ChildItem -Parameter Recurse

Q3 — Show hidden files

Answer: The main parameter is -Force, which shows hidden and system files. Yes, there is more than one way: you can also use -Attributes Hidden (or the filesystem provider's dynamic -Hidden parameter, which returns only hidden items).
Path: Get-Help Get-ChildItem -Parameter Force → Get-Help Get-ChildItem -Parameter Attributes → Get-Help Get-ChildItem -Full

Q4 — 20 newest events from the System log

Answer: Get-WinEvent -LogName System -MaxEvents 20
Path: Get-Help Get-WinEvent -Examples → Get-Help Get-WinEvent -Parameter MaxEvents

Q5 — Wildcards in Get-Process -Name

Answer: Yes, -Name accepts wildcards such as svc*. The help metadata for the parameter states: Accept wildcard characters? true.
Path: Get-Help Get-Process -Parameter Name

Q6 — What is gci and its other aliases

Answer: gci is an alias for Get-ChildItem. The other aliases for Get-ChildItem on this machine are dir and ls.
Path: Get-Alias gci → Get-Alias -Definition Get-ChildItem

Q7 — Every cmdlet whose noun is Item

Answer: There are 9 cmdlets in Microsoft.PowerShell.Management: Clear-Item, Copy-Item, Get-Item, Invoke-Item, Move-Item, New-Item, Remove-Item, Rename-Item, and Set-Item.
Path: Get-Command -Noun Item → (Get-Command -Noun Item).Count

Q8 — Approved verb for creating a new user

Answer: The verb should be New (Create is not an approved verb). The command that shows the list of approved verbs is Get-Verb.
Path: Get-Verb → Get-Verb -Verb New, Create

Q9 — Process properties that hold memory use

Answer: Four properties that hold memory usage are WorkingSet (WorkingSet64, alias WS), PrivateMemorySize (PrivateMemorySize64), VirtualMemorySize (VirtualMemorySize64), and PagedMemorySize (PagedMemorySize64, alias PM).
Path: Get-Process | Get-Member -MemberType Property → Get-Process | Get-Member *Memory*, *WorkingSet*

Q10 — Full type name returned by Get-Service

Answer: System.ServiceProcess.ServiceController
Path: Get-Service | Get-Member

Q11 — Comparison operators and case-sensitive string equality

Answer: The topic is about_Comparison_Operators, and the case-sensitive equality operator is -ceq.
Path: Get-Help about_Comparison* → Get-Help about_Comparison_Operators

Q12 — Check whether a computer answers on TCP port 443

Answer: The cmdlet is Test-NetConnection. Command for example.com:

Test-NetConnection -ComputerName example.com -Port 443


Path: Get-Command *NetConnection* → Get-Help Test-NetConnection -Examples

Q13 — What -WhatIf does and its about_ topic

Answer: -WhatIf simulates running a command and shows what changes would happen without actually applying them. It is explained once for all commands in about_CommonParameters.
Path: Get-Help about_CommonParameters

Q14 — Write objects to CSV without overwriting

Answer: The cmdlet is Export-Csv, and the parameter -NoClobber stops it from overwriting an existing file.
Path: Get-Command *Csv* → Get-Help Export-Csv -Parameter NoClobber

Q15 — Execution policy

Answer: The current execution policy is checked with Get-ExecutionPolicy (default on client Windows is Restricted). The cmdlet that changes it is Set-ExecutionPolicy, and the parameter value that applies the change only to the current user is -Scope CurrentUser (e.g., Set-ExecutionPolicy RemoteSigned -Scope CurrentUser).
Path: Get-ExecutionPolicy → Get-Command *ExecutionPolicy* → Get-Help Set-ExecutionPolicy -Parameter Scope

Part 2: Three Questions in CMD

Raw CMD help outputs are saved in evidence/cmd-equivalents.txt.

Q1 — Stop a service with dependencies

CMD command: net stop <service_name> /y

Help read: net help stop (and sc stop /?)

What I could not find / differences: Unlike PowerShell's Stop-Service -Force, sc stop does not have a force flag for dependent services, while net stop handles dependencies by prompting for confirmation unless /y is passed.

Q2 & Q3 — List folder contents recursively and show hidden files

CMD command: dir /s /a (or dir /s /a:h for hidden files only)

Help read: dir /?

What I could not find / differences: Both recursion (/s) and hidden/system attributes (/a and /a:h) exist directly in dir, so this task had a direct equivalent in CMD.

Q4 — 20 newest events from the System log

CMD command: wevtutil qe System /c:20 /rd:true /f:text

Help read: wevtutil qe /?

What I could not find / differences: wevtutil is not listed in the built-in help output at all, so there is no built-in way in CMD to discover its name if you do not already know it.

Part 3: Closing Comparison

CMD's help system was significantly harder to use than PowerShell's. First, CMD has no discovery tool like Get-Command: running help only lists built-in commands, so external utilities like wevtutil (for Q4) or net (for Q1) do not appear there at all, whereas in PowerShell Get-Command *service* or Get-Command *Csv* immediately narrows down the right cmdlet. Second, CMD help is inconsistent across tools—dir /? works for built-in commands, net help stop uses a completely different syntax, and wevtutil qe /? requires knowing the subcommand first—while PowerShell uses the same Get-Help structure with -Examples and -Parameter everywhere. Third, CMD commands only output plain text, so there is no equivalent to Get-Service | Get-Member or Get-Process | Get-Member to inspect object types and memory properties like WorkingSet and PrivateMemorySize. Finally, PowerShell includes conceptual about_* topics such as about_Comparison_Operators and about_CommonParameters, whereas CMD leaves you guessing how general flags and syntax rules work across different utilities.
## Evidence

- [evidence/](evidence/) — one line per file on what it proves
