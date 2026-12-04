@echo off
rem sudo and su. CI runs elevated, so the commands run at once; outside an elevated console
rem the elevated part is skipped and this test prints other lines.
setlocal
call "%BIN%\sudo" --version
call "%BIN%\sudo" 2>&1
echo no command: %errorlevel%
call "%BIN%\sudo" -x whoami 2>&1
echo bad option: %errorlevel%
call "%BIN%\sudo" -u 2>&1
echo -u without user: %errorlevel%
call "%BIN%\su" --version
call "%BIN%\su" -q 2>&1
echo su bad option: %errorlevel%
"%SystemRoot%\System32\net.exe" session >NUL 2>&1
if errorlevel 1 (echo not elevated: skipped& goto :eof)
call "%BIN%\sudo" cmd /c echo elevated "a & b"
echo rc %errorlevel%
call "%BIN%\sudo" -n -- cmd /c exit 3
echo rc %errorlevel%
call "%BIN%\sudo" "%SystemRoot%\System32\net.exe" session >NUL
echo net session: %errorlevel%
call "%BIN%\su" -c cmd /c echo "via & su"
echo rc %errorlevel%
