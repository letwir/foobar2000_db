# foobar2000 PostgreSQL ETL

Guides: [日本語](README.ja.md) · [LLM compact guide](README.forLLM.md)

## Setup

Use Windows and Python 3.11 or newer. `py -3.11` selects an installed Python 3.11 interpreter; if unavailable, install it or choose another installed version with `py -3.<minor>` and verify it is 3.11 or newer. From the repository root in PowerShell:

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\python.exe -m pip install "psycopg[binary]"
Copy-Item config.toml.example config.toml
```

Edit `config.toml` locally: set `database.url`, `source.metadb_path`, `source.customdb_path`, and `target.db_dir` to your own values. Do not commit, paste, or share this file; use a least-privileged account and keep credentials out of command history and logs. `config.toml` and `config.toml.temp` are ignored by Git.

The committed `setup/init.sql` creates the `raw` schema and tables. Only explicitly run it when initialization is intended, using an account authorized to create schemas/tables. Replace the host, user, and database placeholders; use the password prompt or approved secret handling, never a password in the command line. This is a database write:

```powershell
psql -X -v ON_ERROR_STOP=1 -h "YOUR_DB_HOST" -U "YOUR_DB_USER" -d "YOUR_DB_NAME" -f setup/init.sql
```

## Manual run and daily schedule

First run manually from the repository root so errors are visible:

```powershell
.\.venv\Scripts\python.exe ingest.py
```

The ETL upserts data and writes to the configured database. `run_ingest.bat` sets the repository root as its working directory and uses `.venv` Python when present, otherwise `python.exe` from `PATH`.

After verifying a manual run, you may register the daily task by explicitly running this in PowerShell from the repository root:

```powershell
.\register_task.bat
```

It replaces the task with the same name, `foobar2000 PostgreSQL ETL`, and schedules it daily for 03:00 local time. It runs only if the specified current Windows user is already logged in at that time; logging in is not itself a trigger. It is not a service. The author has not run the ETL, SQL, or task-registration commands in this guide.

## Grafana

In Grafana, import `grafana/foobar2000-playback-analytics.draft.json` through the UI. During import, select the PostgreSQL data source (plugin ID `grafana-postgresql-datasource`) for the dashboard's data source variable. Configure its database connection in Grafana's UI using your own secret handling; do not put credentials in this guide or dashboard JSON.

The Grafana database account needs `USAGE` on schema `raw` and `SELECT` on both `raw.foobar2000_stats` and `raw.foobar2000_tracks`. These are the minimum dashboard read permissions; grant them through your database administration process, not from an undocumented credential or example.

Troubleshoot by category:

- Connection/authentication errors: verify the PostgreSQL endpoint, network reachability, TLS requirements, username, and password in Grafana's data source settings.
- Permission/schema errors: confirm schema `raw`, both named tables, and the account's schema `USAGE` and table `SELECT` grants.
- Successful connection but empty panels: check whether the ETL has run against the intended source/configuration and whether these tables contain rows. Empty data is not an authentication failure.

## Secret lifecycle

Use placeholders in documentation and share only redacted diagnostics. If credentials were exposed, rotate/revoke them immediately and update authorized clients securely. Rewriting Git history does not revoke a credential and cannot guarantee removal from clones, pull-request refs, caches, or other copies; do not treat history rewriting as remediation by itself.
