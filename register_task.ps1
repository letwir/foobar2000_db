param(
    [string]$TaskName = 'foobar2000 PostgreSQL ETL',
    [string]$PythonPath = 'python.exe',
    [string]$StartTime = '03:00',
    [int]$IntervalHours = 1
)

$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path $PSScriptRoot).Path
$script = Join-Path $repo 'ingest.py'
if (-not (Test-Path -LiteralPath $script -PathType Leaf)) {
    throw "ingest.py was not found at $script"
}
if ($IntervalHours -lt 1) {
    throw 'IntervalHours must be at least 1.'
}

$taskRun = '"{0}" "{1}"' -f $PythonPath, $script
schtasks.exe /Create /TN $TaskName /TR $taskRun /SC HOURLY /MO $IntervalHours /ST $StartTime /F | Out-Host
Write-Output "Registered '$TaskName' for $repo; runs every $IntervalHours hour(s) from $StartTime."
