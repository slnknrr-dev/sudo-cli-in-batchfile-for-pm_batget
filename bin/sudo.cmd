@rem sudo([-n] [-i|-s] [-u user] [--] command...): N in env:ERRORLEVEL
@rem   runCommandElevatedAndPassBackItsOutputAndExitCode(commandLine)
:sudo
@set ".su.rc=0"&@set ".su.job=%TEMP%\sudo.%RANDOM%%RANDOM%"
@rem The arguments are captured the way argp does it: echoed by rem with echo on, so nothing in them is parsed.
@set ".su.eoff="&@set ".su.e0="&@set ".su.e1="
@>"%.su.job%.args" echo
@for /f "usebackq delims=" %%S in ("%.su.job%.args") do @set ".su.e0=%%S"
@echo on
@>"%.su.job%.args" echo
@for /f "usebackq delims=" %%S in ("%.su.job%.args") do @set ".su.e1=%%S"
  @if NOT "%.su.e0%" == "%.su.e1%" (@set ".su.eoff=1")
@set ".su.pr=%PROMPT%"&@set "PROMPT=#"
@(
  @echo on
  @for %%# in (%%#) do rem # %* #
) >"%.su.job%.args"
  @if defined .su.eoff (@echo off)
@set "PROMPT=%.su.pr%"&@set ".su.pr="&@set ".su.line="
@for /f "usebackq delims=" %%L in ("%.su.job%.args") do @set ".su.line=%%L"
@del "%.su.job%.args" >NUL 2>NUL
@call :.su.parse
@set ".su.prog=%~n0"
  @if defined .su.su (@set ".su.prog=su")
@set ".su.line="
  @if "%.su.act%" == "help" (@goto sudo.help)
  @if "%.su.act%" == "version" (@echo Sudo version 0.1 ^(banix^)&@goto sudo.end)
  @if "%.su.act%" == "none" (@goto sudo.end)
  @if defined .su.bad (@echo(%.su.prog%: invalid option -- '%.su.bad%'>&2&@echo(usage: %.su.prog% [-n] [-i^|-s] [-u user] [--] command [arg ...]>&2&@set ".su.rc=1"&@goto sudo.end)
  @if "%.su.act%" == "nouser" (@echo(%.su.prog%: option requires an argument -- 'u'>&2&@set ".su.rc=1"&@goto sudo.end)
  @if defined .su.empty @if NOT defined .su.shell (@echo(usage: %.su.prog% [-n] [-i^|-s] [-u user] [--] command [arg ...]>&2&@set ".su.rc=1"&@goto sudo.end)
  @if defined .su.user (@goto sudo.runas)
@"%SystemRoot%\System32\net.exe" session >NUL 2>NUL
  @if NOT errorlevel 1 (@goto sudo.here)
  @if defined .su.nonint (@echo(%.su.prog%: a password is required>&2&@set ".su.rc=1"&@goto sudo.end)
  @if defined .su.shell (@goto sudo.newshell)
@set ".su.mode="
@for /f "tokens=3" %%V in ('@call "%SystemRoot%\System32\reg.exe" query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Sudo" /v Enabled 2^>NUL') do @set /a ".su.mode=%%V"
  @if "%.su.mode%" == "3" @if exist "%SystemRoot%\System32\sudo.exe" (@goto sudo.windows)
@goto sudo.ps
  :sudo.help
@echo usage: %.su.prog% [-n] [-i^|-s] [-u user] [--] command [arg ...]
@echo(
@echo Run a command as administrator and show its output here.
@echo(
@echo   -n, --non-interactive  never ask: fail when the console is not elevated
@echo   -i, -s, --login, --shell
@echo                          open an elevated command prompt
@echo   -u user                run as another user (runas), in a new window
@echo   -E, -H, -k             accepted
@echo   -v, -K                 accepted; nothing is cached
@echo   -h, --help             display help message and exit
@echo   -V, --version          display version information and exit
@echo(
@echo In an elevated console the command runs at once. Otherwise Windows asks
@echo for consent: through sudo.exe when Windows sudo is on in inline mode, else
@echo through PowerShell; the command then runs elevated in a hidden window, with
@echo the elevated account's environment, and its output and exit code come back.
@goto sudo.end
  :sudo.here
  @if defined .su.shell (@"%ComSpec%" /k&@set ".su.rc=0"&@goto sudo.end)
@call "%.su.job%.cmd"
@set ".su.rc=%ERRORLEVEL%"
@goto sudo.end
  :sudo.windows
@"%SystemRoot%\System32\sudo.exe" --inline "%ComSpec%" /d /c "%.su.job%.cmd"
@set ".su.rc=%ERRORLEVEL%"
@goto sudo.end
  :sudo.ps
@set ".su.ps=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
  @if NOT exist "%.su.ps%" (@echo(%.su.prog%: no way to ask for elevation: neither Windows sudo nor PowerShell>&2&@set ".su.rc=1"&@goto sudo.end)
@set "SUDO_JOB=%.su.job%.ps.cmd"
@"%.su.ps%" -NoProfile -NonInteractive -Command "try { $p = Start-Process -FilePath $env:ComSpec -ArgumentList '/d','/c',('\"' + $env:SUDO_JOB + '\"') -Verb RunAs -WindowStyle Hidden -Wait -PassThru -ErrorAction Stop; exit 0 } catch { exit 1 }" >NUL 2>NUL
  @if errorlevel 1 (@echo(%.su.prog%: authentication failed: elevation was declined>&2&@set ".su.rc=1"&@goto sudo.end)
  @if exist "%.su.job%.out" (@type "%.su.job%.out")
@set ".su.rc=1"
@for /f "usebackq" %%R in ("%.su.job%.rc") do @set ".su.rc=%%R"
@goto sudo.end
  :sudo.newshell
@set ".su.ps=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
@"%.su.ps%" -NoProfile -NonInteractive -Command "try { Start-Process -FilePath $env:ComSpec -ArgumentList '/k','cd','/d',('\"' + (Get-Location).Path + '\"') -Verb RunAs -ErrorAction Stop; exit 0 } catch { exit 1 }" >NUL 2>NUL
  @if errorlevel 1 (@echo(%.su.prog%: authentication failed: elevation was declined>&2&@set ".su.rc=1")
@goto sudo.end
  :sudo.runas
  @if defined .su.shell (@"%SystemRoot%\System32\runas.exe" /user:%.su.user% "%ComSpec% /k"&@set ".su.rc=%ERRORLEVEL%"&@goto sudo.end)
@"%SystemRoot%\System32\runas.exe" /user:%.su.user% "%ComSpec% /k \"%.su.job%.cmd\""
@set ".su.rc=%ERRORLEVEL%"
@set ".su.keep=1"
@goto sudo.end
  :sudo.end
  @if NOT defined .su.keep (@del "%.su.job%.cmd" "%.su.job%.ps.cmd" "%.su.job%.out" "%.su.job%.rc" >NUL 2>NUL)
@set "SUDO_JOB="
@set "ERRORLEVEL=%.su.rc%"
@for /f "delims==" %%V in ('@set .su. 2^>NUL') do @set "%%V="
@goto .std.err.out

@rem su.parse(): void in env:.su.act .su.user .su.shell .su.nonint .su.bad .su.empty
@rem   readOptionsThenWriteTheCommandIntoJobFiles(commandLineIn.su.rest)
:.su.parse
@rem The command line is only ever expanded with !...!, so quotes, & and | in it stay as they are.
@setlocal EnableDelayedExpansion
@set "r=!.su.line:~7,-3!"&@set "act="&@set "user="&@set "shell="&@set "nonint="&@set "bad="&@set "want="&@set "su="
  :.su.parse.next
  @if "!r:~0,1!" == " " (@set "r=!r:~1!"&@goto .su.parse.next)
  @if NOT defined r (@goto .su.parse.done)
@set "w="&@set "i=0"
  :.su.parse.word
@set "c=!r:~%i%,1!"
  @if defined c @if NOT "!c!" == " " (@set "w=!w!!c!"&@set /a "i+=1"&@if !i! LSS 64 @goto .su.parse.word)
  @if "!want!" == "user" (@set "user=!w!"&@set "want="&@set "r=!r:~%i%!"&@goto .su.parse.next)
  @if "!w!" == "--su" (@set "su=1"&@set "r=!r:~%i%!"&@goto .su.parse.next)
  @if defined su (@goto .su.parse.su)
  @if "!w!" == "--" (@set "r=!r:~2!"&@goto .su.parse.done)
  @if "!w!" == "-h" (@set "act=help"&@goto .su.parse.done)
  @if "!w!" == "--help" (@set "act=help"&@goto .su.parse.done)
  @if "!w!" == "-V" (@set "act=version"&@goto .su.parse.done)
  @if "!w!" == "--version" (@set "act=version"&@goto .su.parse.done)
  @if "!w!" == "-v" (@set "act=none"&@goto .su.parse.done)
  @if "!w!" == "-K" (@set "act=none"&@goto .su.parse.done)
  @if "!w!" == "-u" (@set "want=user"&@set "r=!r:~%i%!"&@goto .su.parse.next)
@set "f="
@for %%O in (-n --non-interactive) do @if "!w!" == "%%O" @set "nonint=1"&@set "f=1"
@for %%O in (-i -s --login --shell) do @if "!w!" == "%%O" @set "shell=1"&@set "f=1"
@for %%O in (-E -H -k) do @if "!w!" == "%%O" @set "f=1"
  @if defined f (@set "r=!r:~%i%!"&@goto .su.parse.next)
  @if "!w:~0,1!" == "-" (@set "bad=!w:~1,1!"&@goto .su.parse.done)
@goto .su.parse.done
  :.su.parse.su
@rem su: [-] [-l] [user] [-c command...]; without -c, a shell
  @if "!w!" == "-c" (@set "r=!r:~%i%!"&@goto .su.parse.done)
  @if "!w!" == "--command" (@set "r=!r:~%i%!"&@goto .su.parse.done)
@set "f="
@for %%O in (- -l --login -m -p) do @if "!w!" == "%%O" @set "f=1"
  @if defined f (@set "r=!r:~%i%!"&@goto .su.parse.next)
  @if "!w:~0,1!" == "-" (@set "bad=!w:~1,1!"&@goto .su.parse.done)
@set "user=!w!"&@set "r=!r:~%i%!"
  @if /i "!user!" == "root" (@set "user=")
  @if /i "!user!" == "Administrator" (@set "user=")
@goto .su.parse.next
  :.su.parse.done
  @if "!want!" == "user" (@set "act=nouser")
  :.su.parse.trim
  @if "!r:~0,1!" == " " (@set "r=!r:~1!"&@goto .su.parse.trim)
@set "empty="
  @if NOT defined r (@set "empty=1")
  @if defined su @if NOT defined r (@set "shell=1")
  @if defined r (@>"!.su.job!.cmd" echo @cd /d "!CD!"&@>>"!.su.job!.cmd" echo(@!r!&@>>"!.su.job!.cmd" echo @exit /b %%ERRORLEVEL%%)
  @if defined r (@>"!.su.job!.ps.cmd" echo @call "!.su.job!.cmd" ^>"!.su.job!.out" 2^>^&1&@>>"!.su.job!.ps.cmd" echo @^>"!.su.job!.rc" echo %%%%ERRORLEVEL%%%%)
@endlocal&@set ".su.act=%act%"&@set ".su.user=%user%"&@set ".su.shell=%shell%"&@set ".su.nonint=%nonint%"&@set ".su.bad=%bad%"&@set ".su.empty=%empty%"&@set ".su.su=%su%"
@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
