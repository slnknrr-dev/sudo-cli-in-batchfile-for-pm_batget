@rem su([-] [user] [-c command]): N in env:ERRORLEVEL
@rem   becomeAdministratorOrAnotherUserThroughSudo(user, command)
:su
@set ".sx.sudo=%~dp0sudo.cmd"
  @if NOT exist "%.sx.sudo%" (@set ".sx.sudo=%~dp0sudo.bat")
  @if "%~1" == "-h" (@goto su.help)
  @if "%~1" == "--help" (@goto su.help)
  @if "%~1" == "-V" (@echo su ^(banix^) 0.1&@set "ERRORLEVEL=0"&@goto su.end)
  @if "%~1" == "--version" (@echo su ^(banix^) 0.1&@set "ERRORLEVEL=0"&@goto su.end)
@rem everything else, -c and its command included, is read by sudo --su
@call "%.sx.sudo%" --su %*
@set "ERRORLEVEL=%ERRORLEVEL%"
@goto su.end
  :su.help
@echo Usage:
@echo  %~n0 [options] [-] [user]
@echo(
@echo Open a command prompt as administrator (no user, root or Administrator), or as
@echo another user in a new window.
@echo(
@echo Options:
@echo  -, -l, --login          accepted
@echo  -c, --command ^<command^>  run the command instead of a prompt; the rest of the line
@echo  -h, --help              display this help
@echo  -V, --version           display version
@echo(
@echo su runs sudo: 'su' is 'sudo -i', 'su -c CMD' is 'sudo CMD', 'su USER' is 'sudo -u USER -i'.
@set "ERRORLEVEL=0"
  :su.end
@set ".sx.sudo="
@goto .std.err.out

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
