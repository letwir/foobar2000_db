@echo off
setlocal
set "FOOBAR_ETL_REPO=%~dp0"
for %%I in ("%FOOBAR_ETL_REPO%.") do set "FOOBAR_ETL_REPO=%%~fI"
set "FOOBAR_ETL_CMD=%SystemRoot%\System32\cmd.exe"
set "FOOBAR_ETL_PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
"%FOOBAR_ETL_PS%" -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference = 'Stop'; Import-Module ScheduledTasks -ErrorAction Stop; $repo = $env:FOOBAR_ETL_REPO; $action = New-ScheduledTaskAction -Execute $env:FOOBAR_ETL_CMD -Argument '/d /c run_ingest.bat' -WorkingDirectory $repo; $trigger = New-ScheduledTaskTrigger -Daily -At '03:00'; Register-ScheduledTask -TaskName 'foobar2000 PostgreSQL ETL' -Action $action -Trigger $trigger -Force -ErrorAction Stop | Out-Null"
exit /b %ERRORLEVEL%
