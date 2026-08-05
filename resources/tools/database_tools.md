# Database Tools — Deterministic Selection Rules

This file is the **single source of truth** for all database commands. Every
skill file MUST use the exact commands defined here. Never allow the model to
choose a different command each time. Always use the primary tool; fall back
only if the primary is unavailable. Never invent another method.

---

## Tool Selection Matrix

### MySQL / MariaDB

| Operation | Primary Tool | Exact Command | Fallback |
|---|---|---|---|
| Connection test | `mysql` CLI | `timeout 10 mysql -h [host] -P [port] -u [user] -p[pass] -e "SELECT 1;" 2>&1` | Python mysql.connector (script below) |
| List databases | `mysql` CLI | `mysql -h [host] -P [port] -u [user] -p[pass] -N -e "SHOW DATABASES;"` | Python mysql.connector |
| List tables | `mysql` CLI | `mysql -h [host] -P [port] -u [user] -p[pass] [db] -N -e "SHOW TABLES;"` | Python mysql.connector |
| Describe table | `mysql` CLI | `mysql -h [host] -P [port] -u [user] -p[pass] [db] -e "DESCRIBE \`[table]\`;"` | `SHOW FULL COLUMNS FROM \`[table]\`` |
| Row count | `mysql` CLI | `mysql -h [host] -P [port] -u [user] -p[pass] [db] -N -e "SELECT COUNT(*) FROM \`[table]\`;"` | Python mysql.connector |
| Table size | `mysql` CLI | `mysql -h [host] -P [port] -u [user] -p[pass] -N -e "SELECT ROUND((data_length + index_length)/1024, 2) FROM information_schema.tables WHERE table_schema='[db]' AND table_name='[table]';"` | Python mysql.connector |
| Sample rows | `mysql` CLI | `mysql -h [host] -P [port] -u [user] -p[pass] [db] -e "SELECT * FROM \`[table]\` LIMIT 100;"` | Python mysql.connector |
| Column names | `mysql` CLI | `mysql -h [host] -P [port] -u [user] -p[pass] [db] -N -e "SELECT GROUP_CONCAT(COLUMN_NAME ORDER BY ORDINAL_POSITION) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='[db]' AND TABLE_NAME='[table]';"` | `DESCRIBE \`[table]\`` then extract first column |
| Dump to CSV | `mysql` CLI + `sed` | `mysql -h [host] -P [port] -u [user] -p[pass] [db] -N -e "SELECT * FROM \`[table]\`;" \| sed 's/\t/,/g' > [file].csv` (headers written separately via Column names) | Python csv writer |
| Empty table CSV | `mysql` CLI | Get column names via Column names query, then `echo "[col1],[col2],..." > [file].csv` | Python csv writer |
| Server version | `mysql` CLI | `mysql -h [host] -P [port] -u [user] -p[pass] -N -e "SELECT VERSION();"` | Python mysql.connector |

### PostgreSQL

| Operation | Primary Tool | Exact Command | Fallback |
|---|---|---|---|
| Connection test | `psql` CLI | `timeout 10 PGPASSWORD=[pass] psql -h [host] -p [port] -U [user] -d [db] -c "SELECT 1;" 2>&1` | Python psycopg2 (script below) |
| List databases | `psql` CLI | `PGPASSWORD=[pass] psql -h [host] -p [port] -U [user] -t -c "\l"` | Python psycopg2 |
| List tables | `psql` CLI | `PGPASSWORD=[pass] psql -h [host] -p [port] -U [user] -d [db] -t -c "\dt"` | Python psycopg2 |
| Describe table | `psql` CLI | `PGPASSWORD=[pass] psql -h [host] -p [port] -U [user] -d [db] -c "\d \"[table]\""` | `information_schema.columns` query |
| Row count | `psql` CLI | `PGPASSWORD=[pass] psql -h [host] -p [port] -U [user] -d [db] -t -c "SELECT COUNT(*) FROM \"[table]\";"` | Python psycopg2 |
| Table size | `psql` CLI | `PGPASSWORD=[pass] psql -h [host] -p [port] -U [user] -d [db] -t -c "SELECT pg_size_pretty(pg_total_relation_size('[table]'));"` | Python psycopg2 |
| Sample rows | `psql` CLI | `PGPASSWORD=[pass] psql -h [host] -p [port] -U [user] -d [db] -c "SELECT * FROM \"[table]\" LIMIT 100;"` | Python psycopg2 |
| Column names | `psql` CLI | `PGPASSWORD=[pass] psql -h [host] -p [port] -U [user] -d [db] -t -c "SELECT column_name FROM information_schema.columns WHERE table_name='[table]' ORDER BY ordinal_position;"` | Python psycopg2 |
| Dump to CSV | `psql` CLI | `PGPASSWORD=[pass] psql -h [host] -p [port] -U [user] -d [db] -c "\COPY (SELECT * FROM \"[table]\") TO '[file].csv' CSV HEADER;"` | Python psycopg2 + csv |
| Empty table CSV | `psql` CLI | `PGPASSWORD=[pass] psql -h [host] -p [port] -U [user] -d [db] -c "\COPY (SELECT * FROM \"[table]\" WHERE FALSE) TO '[file].csv' CSV HEADER;"` | Python csv writer |
| Server version | `psql` CLI | `PGPASSWORD=[pass] psql -h [host] -p [port] -U [user] -d [db] -t -c "SELECT VERSION();"` | Python psycopg2 |

### Microsoft SQL Server (MSSQL)

| Operation | Primary Tool | Exact Command | Fallback |
|---|---|---|---|
| Connection test | `sqlcmd` | `timeout 10 sqlcmd -S [host],[port] -U [user] -P [pass] -Q "SELECT 1;" 2>&1` | Python pymssql (script below) |
| List databases | `sqlcmd` | `sqlcmd -S [host],[port] -U [user] -P [pass] -h-1 -Q "SELECT name FROM sys.databases WHERE name NOT IN ('master','tempdb','model','msdb');"` | Python pymssql |
| List tables | `sqlcmd` | `sqlcmd -S [host],[port] -U [user] -P [pass] -d [db] -h-1 -Q "SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE='BASE TABLE';"` | Python pymssql |
| Describe table | `sqlcmd` | `sqlcmd -S [host],[port] -U [user] -P [pass] -d [db] -h-1 -Q "SELECT COLUMN_NAME, DATA_TYPE, CASE WHEN IS_NULLABLE='YES' THEN 'NULL' ELSE 'NOT NULL' END AS NULLABLE, COLUMN_DEFAULT FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME='[table]' ORDER BY ORDINAL_POSITION;"` | `sp_columns '[table]'` |
| Row count | `sqlcmd` | `sqlcmd -S [host],[port] -U [user] -P [pass] -d [db] -h-1 -Q "SELECT COUNT(*) FROM [table];"` | Python pymssql |
| Table size | `sqlcmd` | `sqlcmd -S [host],[port] -U [user] -P [pass] -d [db] -h-1 -Q "EXEC sp_spaceused '[table]';"` | Python pymssql |
| Sample rows | `sqlcmd` | `sqlcmd -S [host],[port] -U [user] -P [pass] -d [db] -h-1 -Q "SELECT TOP 100 * FROM [table];"` | Python pymssql |
| Column names | `sqlcmd` | `sqlcmd -S [host],[port] -U [user] -P [pass] -d [db] -h-1 -Q "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME='[table]' ORDER BY ORDINAL_POSITION;"` | Python pymssql |
| Dump to CSV | `bcp` | `bcp "[db].[dbo].[table]" out "[file].csv" -S [host],[port] -U [user] -P [pass] -c -t, -C 65001` | `sqlcmd` with `-s,` output flag |
| Empty table CSV | `sqlcmd` | `sqlcmd -S [host],[port] -U [user] -P [pass] -d [db] -s, -o "[file].csv" -Q "SELECT TOP 0 * FROM [table];"` | Python csv writer |
| Server version | `sqlcmd` | `sqlcmd -S [host],[port] -U [user] -P [pass] -h-1 -Q "SELECT @@VERSION;"` | Python pymssql |

---

## Forbidden Alternatives

The following approaches MUST NEVER be used by the agent. They are explicitly
prohibited regardless of circumstance:

### Forbidden Tools & Libraries
- ❌ **ORMs**: SQLAlchemy, Django ORM, Hibernate, Entity Framework, Prisma, etc.
- ❌ **Generic SQL libraries without native protocol**: ODBC, JDBC (unless native CLI and Python driver both unavailable)
- ❌ **GUI tools**: phpMyAdmin, pgAdmin, DBeaver, MySQL Workbench (non-scriptable)
- ❌ **Third-party SaaS proxies**: Never pipe data through external services
- ❌ **Docker containers as workaround**: Do not spin up containers to get CLI tools

### Forbidden Commands & Approaches
- ❌ **`SELECT COUNT(1)`** or **`SELECT COUNT(col)`** — always use `SELECT COUNT(*)`
- ❌ **`SHOW TABLE STATUS`** for row counts — always use `SELECT COUNT(*)` (exact)
- ❌ **`EXPLAIN SELECT COUNT(*)`** for estimates — never approximate row counts
- ❌ **`~` (tilde) in row counts** — never display approximate counts to user
- ❌ **`mysqldump` for CSV output** — use `mysql -e "SELECT ..." | sed` instead (native CSV control)
- ❌ **`pg_dump` for CSV output** — use `\COPY ... CSV HEADER` instead (native CSV control)
- ❌ **`SELECT * INTO OUTFILE`** without confirming file permissions first
- ❌ **Python `pandas`** for database connections — use native driver directly
- ❌ **`cat` to read binary/CSV** — use `head`, `tail`, or `wc` for metadata only
- ❌ **Any command without timeout wrapper** — connection attempts always need `timeout 10`

### Forbidden Workflow Shortcuts
- ❌ Skipping `SELECT COUNT(*)` and estimating from metadata
- ❌ Dumping without writing CSV headers
- ❌ Creating folders before connection succeeds
- ❌ Presenting Gate 2 before Gate 1
- ❌ Presenting Gate 3 before Gate 2
- ❌ Initiating ANY enumeration/scan/dump without user confirmation at the gate

---

## General Rules

### Timeout Enforcement

ALL connection attempts MUST use a 10-second hard timeout. No exceptions.

```bash
# Primary method (all connection tests):
timeout 10 <database_client_command> 2>&1

# Fallback ONLY if `timeout` binary is missing:
<database_client_command> 2>&1 &
PID=$!
( sleep 10 && kill -9 $PID 2>/dev/null ) &
wait $PID 2>/dev/null
```

### Credential Handling

MySQL:
- Password on command line via `-p[pass]` (no space after `-p`) is ACCEPTED.
  Note: this exposes the password in the process list (`ps aux`). For
  production targets, prefer the `MYSQL_PWD` environment variable:
  `MYSQL_PWD=[pass] mysql -h [host] -P [port] -u [user] ...`
- Never write passwords to temporary files except `connection_info.txt`.

PostgreSQL:
- Always use `PGPASSWORD=[pass]` environment variable prefix. Never use
  `PGPASSWORD` export that pollutes the shell session.

MSSQL:
- Use `-P [pass]` flag. The `SQLCMDPASSWORD` environment variable is an
  acceptable alternative.

General:
- NEVER log passwords to stdout/stderr (suppress with `2>&1` where needed)
- Write passwords to `connection_info.txt` only (the user's local audit file)
- Never transmit credentials over unencrypted channels (use TLS where available)

### Exact Python Fallback Scripts

When the native CLI tool is unavailable, use these exact Python scripts.

**MySQL fallback** (requires `pip install mysql-connector-python`):
```python
import mysql.connector, sys, csv, os
conn = mysql.connector.connect(
    host=os.environ.get('DB_HOST', '[host]'),
    port=int(os.environ.get('DB_PORT', '[port]')),
    user=os.environ.get('DB_USER', '[user]'),
    password=os.environ.get('DB_PASS', '[pass]'),
    database=os.environ.get('DB_NAME', '[db]') if '[db]' != 'None' else None,
    connect_timeout=10
)
cursor = conn.cursor()
cursor.execute("[SQL_QUERY]")
# For SELECT: write rows with csv.writer
# For metadata: print tuples
conn.close()
```

**PostgreSQL fallback** (requires `pip install psycopg2-binary`):
```python
import psycopg2, sys, csv, os
conn = psycopg2.connect(
    host=os.environ.get('DB_HOST', '[host]'),
    port=int(os.environ.get('DB_PORT', '[port]')),
    user=os.environ.get('DB_USER', '[user]'),
    password=os.environ.get('DB_PASS', '[pass]'),
    dbname=os.environ.get('DB_NAME', '[db]') if '[db]' != 'None' else 'postgres',
    connect_timeout=10
)
cursor = conn.cursor()
cursor.execute("[SQL_QUERY]")
# For SELECT: write rows with csv.writer
# For metadata: print tuples
conn.close()
```

**MSSQL fallback** (requires `pip install pymssql`):
```python
import pymssql, sys, csv, os
conn = pymssql.connect(
    server=os.environ.get('DB_HOST', '[host]'),
    port=int(os.environ.get('DB_PORT', '[port]')),
    user=os.environ.get('DB_USER', '[user]'),
    password=os.environ.get('DB_PASS', '[pass]'),
    database=os.environ.get('DB_NAME', '[db]') if '[db]' != 'None' else 'master',
    login_timeout=10,
    timeout=10
)
cursor = conn.cursor()
cursor.execute("[SQL_QUERY]")
# For SELECT: write rows with csv.writer
# For metadata: print tuples
conn.close()
```

### Fallback Declaration

When the fallback is used, output EXACTLY:
```
⚠️  Using Python fallback ([driver_name]) because [native_tool] is not available on this system.
```

### CSV Dumping Rules

- ALWAYS include a header row with column names.
- For empty tables: CSV file MUST contain the header row and nothing else.
- For MySQL non-empty dumps with `mysql -N`: write headers first via Column
  names query, then append data rows via `sed 's/\t/,/g'`.
- CSV delimiter: comma (`,`).
- Quote fields containing commas, double-quotes, or newlines.
- File encoding: UTF-8.
- Line endings: LF (Unix).

### Size Formatting

- ALWAYS format with two decimal places: `48.00 KB`, `1.23 MB`, `0.01 KB`.
- Use binary units: KB, MB, GB (1 KB = 1024 bytes).
- MySQL: `ROUND((data_length + index_length)/1024, 2)` → append ` KB`.
- PostgreSQL: `pg_size_pretty(pg_total_relation_size(...))` returns formatted string.
- MSSQL: `sp_spaceused` returns a result set with size column.
- If size query fails: display `N/A` (not `0.00 KB`).

### System Database Filtering

Always skip these databases during enumeration:

| Database Type | Databases to Skip |
|---|---|
| MySQL | `information_schema`, `performance_schema`, `mysql`, `sys` |
| PostgreSQL | `template0`, `template1` (include `postgres` only if user tables exist) |
| MSSQL | `master`, `tempdb`, `model`, `msdb` |

### Large Table Thresholds

A table is "large" and requires a warning before dumping when:
- Row count > 1,000,000, OR
- Table size > 100 MB (102,400.00 KB)

When large, display the warning (Template 12 variant) and wait for user
confirmation before proceeding with the dump.

### Compression Rule

If total dump output exceeds 500 MB, compress using `gzip`:
```bash
gzip [file].csv
# Produces: [file].csv.gz
```
Mention compression in the dump progress output:
```
💾 Dumping [db].[table]... Done ([N] rows, [size], compressed with gzip)
```
