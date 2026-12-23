@echo off
rem Roda o .sh de mesmo nome com o Git Bash, a partir do PowerShell ou do cmd.
rem Nao usa o bash do PATH: no Windows, ele costuma ser o do WSL, que tem outra pasta de usuario.
setlocal
set "BASH_EXE="
for /f "delims=" %%i in ('git --exec-path 2^>nul') do set "BASH_EXE=%%i/../../../bin/bash.exe"
if not exist "%BASH_EXE%" set "BASH_EXE=%ProgramFiles%\Git\bin\bash.exe"
if not exist "%BASH_EXE%" set "BASH_EXE=%LocalAppData%\Programs\Git\bin\bash.exe"
if not exist "%BASH_EXE%" echo erro: Git Bash nao encontrado. Instale o Git for Windows: https://git-scm.com/download/win>&2& exit /b 1
set "SCRIPT=%~dp0%~n0.sh"
set "SCRIPT=%SCRIPT:\=/%"
rem Tudo em uma linha: o git pull do update pode trocar este arquivo durante a execucao.
"%BASH_EXE%" "%SCRIPT%" %* & call exit /b %%errorlevel%%
