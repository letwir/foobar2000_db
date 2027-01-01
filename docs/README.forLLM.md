POLYGLYPH形式
---
@type=text/POLYGLYPH; @origin=text/PIDGEN; @v=1.4.2-draft; @ext=HYMNOS_CASCADE

was ki ga foobar2000 PostgreSQL ETL setup, manual daily operation, Grafana access, and secret lifecycle
  🧱=Windows∧Python≥3.11; repo-root cwd; `py -3.11` selects installed Python 3.11; otherwise install it or select installed `py -3.<minor>` and verify ≥3.11; config keys=database.url,source.metadb_path,source.customdb_path,target.db_dir; keep values private
  🧱=setup/init.sql creates raw schema/tables; requires authorized create-schema/table account; psql initialization is an explicit DB write
  🧱=ingest.py upserts and writes configured DB; run manually before scheduling; author did not execute documented commands
  🧱=register_task.bat replaces same task name foobar2000 PostgreSQL ETL; daily 03:00 local iff specified current Windows user is already logged in; login itself is not a trigger
  🧱=run_ingest.bat uses repo-root cwd; prefer .venv Python else PATH python.exe
  🧱=Grafana UI import grafana/foobar2000-playback-analytics.draft.json; select PostgreSQL data source, plugin ID grafana-postgresql-datasource
  🧱=Grafana DB account requires USAGE on raw and SELECT on raw.foobar2000_stats + raw.foobar2000_tracks
  🔍=connection/auth errors→endpoint, network, TLS, login; permission/schema errors→raw+table existence+grants; connected empty panels→ETL/source/data rows, not auth
  🛡️=no credentials, real endpoints, or secret references; placeholders only; rotate/revoke exposed credentials and securely update authorized clients
  🧱=Git history rewrite does not revoke secrets or guarantee purge from clones, PR refs, caches, or copies
  🧱=config.toml and config.toml.temp ignored; never commit or share local config
  📚=English [README.en.md](README.en.md); 日本語 [README.ja.md](README.ja.md); human guides link back here

PowerShell examples (run only when deliberately chosen, from repository root):
```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\python.exe -m pip install "psycopg[binary]"
Copy-Item config.toml.example config.toml
# Edit config.toml locally with private, environment-specific values first.
# Replace the psql host/user/database placeholders; use its password prompt or approved secret handling, never a CLI password.
psql -X -v ON_ERROR_STOP=1 -h "YOUR_DB_HOST" -U "YOUR_DB_USER" -d "YOUR_DB_NAME" -f setup/init.sql
.\.venv\Scripts\python.exe ingest.py
.\register_task.bat
```

These commands are examples, not executed by the author. The SQL and ingestion commands write to a database; task registration replaces the same named task.
