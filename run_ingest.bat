@echo off
setlocal
pushd "%~dp0"
if errorlevel 1 exit /b 1
if exist ".venv\Scripts\python.exe" (
    ".venv\Scripts\python.exe" "ingest.py"
) else (
    python.exe "ingest.py"
)
set "INGEST_EXIT=%ERRORLEVEL%"
popd
exit /b %INGEST_EXIT%
