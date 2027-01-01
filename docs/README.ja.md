# foobar2000 PostgreSQL ETL

ガイド: [English](README.en.md) · [LLM向け簡潔ガイド](README.forLLM.md)

## セットアップ

Windows と Python 3.11 以降を使います。`py -3.11` はインストール済みの Python 3.11 を選択します。利用できない場合はインストールするか、`py -3.<minor>` で別のインストール済みバージョンを選び、3.11 以降であることを確認してください。リポジトリのルートで PowerShell を開き、次を実行します。

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\python.exe -m pip install "psycopg[binary]"
Copy-Item config.toml.example config.toml
```

`config.toml` の `database.url`、`source.metadb_path`、`source.customdb_path`、`target.db_dir` を自分の環境に合わせて設定してください。このファイルをコミット・貼り付け・共有せず、最小権限のアカウントを使い、認証情報をコマンド履歴やログに残さないでください。`config.toml` と `config.toml.temp` は Git の対象外です。

コミット済みの `setup/init.sql` は `raw` スキーマとテーブルを作成します。初期化が必要な場合に限り、スキーマとテーブルを作成できる権限のアカウントで明示的に実行してください。ホスト、ユーザー、データベースのプレースホルダーを置き換え、パスワードはプロンプトまたは承認済みのシークレット管理で入力し、コマンドラインには含めないでください。データベースへの書き込みです。

```powershell
psql -X -v ON_ERROR_STOP=1 -h "YOUR_DB_HOST" -U "YOUR_DB_USER" -d "YOUR_DB_NAME" -f setup/init.sql
```

## 手動実行と毎日のスケジュール

まずリポジトリのルートから手動で実行し、エラーを確認します。

```powershell
.\.venv\Scripts\python.exe ingest.py
```

ETL は upsert で設定先のデータベースに書き込みます。`run_ingest.bat` は作業ディレクトリをリポジトリのルートにし、`.venv` の Python があればそれを使い、なければ `PATH` 上の `python.exe` を使います。

手動実行を確認した後、PowerShell から明示的に次を実行すると毎日のタスクを登録できます。

```powershell
.\register_task.bat
```

同名の `foobar2000 PostgreSQL ETL` タスクは置き換えられ、ローカル時刻の毎日 03:00 に実行されます。指定された現在の Windows ユーザーがその時刻にすでにログインしている場合のみ実行されます。ログイン自体は起動トリガーではありません。サービス実行ではありません。このガイドの作成者は ETL、SQL、タスク登録コマンドを実行していません。

## Grafana

Grafana の UI から `grafana/foobar2000-playback-analytics.draft.json` をインポートします。インポート時に、ダッシュボードのデータソース変数へ PostgreSQL データソース（plugin ID `grafana-postgresql-datasource`）を選択します。接続情報は Grafana の UI で適切に管理し、認証情報をこのガイドやダッシュボード JSON に含めないでください。

Grafana 用データベースアカウントには、`raw` スキーマへの `USAGE` と、`raw.foobar2000_stats` および `raw.foobar2000_tracks` の両方への `SELECT` が必要です。これはダッシュボードに必要な最小の読み取り権限です。権限付与はデータベース管理手順で行ってください。

問題は次のように切り分けます。

- 接続・認証エラー: Grafana のデータソース設定で PostgreSQL 接続先、ネットワーク、TLS 要件、ユーザー名、パスワードを確認します。
- 権限・スキーマエラー: `raw` スキーマと上記2テーブルの存在、および `USAGE` と `SELECT` の権限を確認します。
- 接続成功だがパネルが空: 想定したソースと設定で ETL を実行したか、両テーブルに行があるかを確認します。データが空であることは認証失敗とは別です。

## シークレットのライフサイクル

文書ではプレースホルダーを使い、診断情報は秘匿値を除いて共有してください。認証情報が漏えいした場合は直ちにローテーションまたは失効させ、許可されたクライアントを安全に更新します。Git 履歴を書き換えても認証情報は失効せず、clone、プルリクエスト参照、キャッシュ、その他の複製から消えた保証にもなりません。履歴書き換えだけを対処としないでください。
