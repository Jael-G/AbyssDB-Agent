<p align="center">
  <img src="assets/AbyssDBAgentBanner.png" alt="AbyssDB Agent Banner" width="100%">
</p>

<p align="center">
  <h1 align="center">🌊 AbyssDB Agent</h1>
  <p align="center">
    <strong>Give it credentials. It discovers everything worth knowing.</strong>
  </p>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License: MIT"></a>
  <a href="#"><img src="https://img.shields.io/badge/version-1.0.0-green.svg" alt="Version"></a>
  <a href="#"><img src="https://img.shields.io/badge/Claude%20Code-Agent%20Plugin-orange.svg" alt="Claude Code Agent Plugin"></a>
  <a href="#"><img src="https://img.shields.io/badge/type-Reconnaissance%20Tool-red.svg" alt="Recon Tool"></a>
  <a href="#"><img src="https://img.shields.io/badge/platform-Linux-lightgrey.svg" alt="Platform: Linux"></a>
</p>

<br>

## ⚠️ Important — Authorized Security Testing Only


**AbyssDB Agent is designed exclusively for authorized security testing.**
It is a database reconnaissance and audit tool intended for penetration
testers, security auditors, and researchers working on systems they
**own** or have **explicit written permission** to test.


**Do NOT use this tool against:**

- Systems you do not own
- Systems you are not authorized to test
- Production systems without proper authorization
- Third-party databases without written consent

Unauthorized database probing may violate the Computer Fraud and Abuse Act
(CFAA) in the United States, the Computer Misuse Act in the United Kingdom,
and similar laws in other jurisdictions.

> **Disclaimer:** This software is provided **"as is"** for legitimate,
> authorized security testing only. The author(s) accept **no responsibility
> or liability** for any misuse, illegal activity, or damages resulting from
> the use of this tool. **You are solely responsible** for ensuring that your
> use is lawful and that you have explicit authorization before testing any
> system.

<br>

## Database Reconnaissance Automation — Why this exists


Database assessments often follow the same repetitive workflow after database
access details are discovered: validating access, mapping the environment,
identifying sensitive data, and collecting relevant findings.

Manually, this means repeating the same process across every target:

- Verify connectivity and access
- Identify the database engine and server details
- Enumerate databases, tables, and columns
- Count rows and map schemas
- Determine which data may be sensitive
- Export relevant tables
- Track what has already been collected

None of these steps are difficult individually, but together they consume time
and are easy to perform inconsistently.

AbyssDB Agent turns this entire workflow into a controlled automated pipeline.
Provide database connection details in whatever format they are available —
connection strings, JSON, YAML, terminal output, or plain text — and the agent
handles the rest:

- Validates connections
- Fingerprints database servers
- Enumerates databases, tables, and columns
- Counts every row exactly
- Maps schemas with types, keys, and defaults
- Classifies tables using 80+ sensitivity detection patterns
- Presents an interactive export workflow
- Dumps approved tables into organized CSV files
- Tracks exports per target
- Resumes previous targets automatically

**No manual SQL exploration. No remembering commands. No inconsistent
one-off scripts.**

AbyssDB Agent handles the repetitive collection workflow so you can focus on
analyzing the results.

<br>

## Quick Look


### Credential Validation

```text
> /abyssdb-probe

🔍 AbyssDB Agent — Database Prober Mode

📂 No previous targets found.

Provide database connection details.
> mysql://recon:secret@192.168.15.30/customer_portal
```

```text
✅ [SUCCESS] Connected to 192.168.15.30 as recon (mysql)
   Server version: 8.0.35 — MySQL Community Server

📁 Root folder created: recon@192.168.15.30
📄 connection_info.txt written with connection details.
```

### Enumeration Summary

```text
📊 Enumeration Complete — Database: customer_portal

Database: customer_portal (8 tables)
===========================

├─ api_tokens (3 rows) ✅
│ └─ id, service, token_value, created, expires
│
├─ customers (25,420 rows) ✅
│ └─ id, name, email, phone, address, city, state, zip
│
├─ orders (187,332 rows) ✅
│ └─ id, customer_id, total, tax, status, created
│
├─ payments (187,290 rows) ✅
│ └─ id, order_id, card_last_four, brand, amount
│
├─ inventory (4,831 rows) ✅
│ └─ id, sku, name, qty, warehouse_id
│
├─ product_catalog (2,104 rows) ✅
│ └─ id, sku, name, description, base_price
│
├─ users (12 rows) ✅
│ └─ id, username, password_hash, role, last_ip
│
└─ password_resets (0 rows)
    └─ id, user_id, token, requested_at
```

### Sensitivity Detection

```text
🔍 Sensitivity Scan Complete — 8 tables analyzed

Sensitive (5)
  api_tokens       — stores API credentials/tokens
  customers        — PII: name, email, phone, full address
  orders           — financial: totals, tax, customer linkage
  payments         — payment data: card digits, amounts
  users            — credentials: password_hash, last_ip

Clean (2)
  inventory        — standard product stock data
  product_catalog  — public product information

Empty (1)
  password_resets  — 0 rows
```

### Export Menu

```text
📋 Dump Menu

8 tables discovered. What would you like to export?

1. Sensitive tables only
2. All non-empty tables
3. Everything (including empty tables)
4. Specific tables
5. Skip — don't export anything

> 1

💾 Dumping customer_portal.api_tokens... Done (3 rows, 16.00 KB)
💾 Dumping customer_portal.customers... Done (25,420 rows, 3.82 MB)
💾 Dumping customer_portal.orders... Done (187,332 rows, 24.50 MB)
💾 Dumping customer_portal.payments... Done (187,290 rows, 18.20 MB)
💾 Dumping customer_portal.users... Done (12 rows, 16.00 KB)
```

### Results

```text
✅ Target Complete — recon@192.168.15.30

Databases scanned: 1 | Exported: 5 tables | Total: 46.58 MB

All files saved to: recon@192.168.15.30/

📂 Previously discovered targets:
  recon@192.168.15.30
  admin@10.20.30.40
  app_user@db.example.com
```

<br>

## Workflow


```mermaid
graph TD
    A[Credentials] --> B{Connection Test}
    B -->|Success| C[Server Fingerprint]
    B -->|Failure| Z[Return to Input]
    C --> D[Gate 1: Enumerate?]
    D -->|Yes| E[Database Enumeration]
    D -->|No| Z
    E --> F[Schema Discovery]
    F --> G[Gate 2: Scan?]
    G -->|Yes| H[Sensitivity Analysis]
    G -->|No| K[Additional Actions]
    H --> I[Gate 3: Export?]
    I -->|1-4| J[CSV Export]
    I -->|5 Skip| K
    J --> K
    K -->|Finish| L[Target Complete]
    L --> Z
```

Three confirmation gates ensure you control every step. The agent cannot
enumerate, scan, or export without explicit approval. After each target
completes, state resets and the agent is ready for the next set of
credentials.

<br>

## What is "Sensitive" Data

When scanning for sensitive data within tables, the following categories are taken into consideration:

| Category | Examples |
|---|---|
| **Credentials** | usernames, password hashes, API tokens, secrets |
| **PII** | full names, email addresses, phone numbers, physical addresses, SSNs |
| **Financial** | transaction amounts, account balances, card last-four, payment records |
| **Authentication** | session tokens, password reset tokens, TOTP secrets |
| **Source Code** | stored procedures, embedded scripts, configuration blobs |
| **Documents** | BLOB/CLOB columns containing PDFs, contracts, internal memos |
| **Infrastructure** | internal IP addresses, server hostnames, device identifiers |
| **Empty Tables** | automatically identified — CSV headers still written if exported |
| **Clean Tables** | reference data, lookup tables, public catalogs |

Detection runs in two passes: metadata keyword matching first, then
sample-row inspection for ambiguous tables. Every classification includes
a specific reason.

<br>

## Supported Databases

| Engine | Native Client | Python Fallback |
|---|---|---|
| **MySQL** / MariaDB | `mysql` CLI + `sed` | `mysql-connector-python` |
| **PostgreSQL** | `psql` CLI | `psycopg2-binary` |
| **MSSQL** | `sqlcmd` + `bcp` | `pymssql` |

System databases (`information_schema`, `template0`, `master`, etc.) are
filtered automatically. If a native client is unavailable, the agent falls
back to Python with an explicit notice — no silent failures.

<br>

## Requirements


**Only tested on Linux.**

The agent shells out to each database's native CLI client. Install the
clients for the databases you intend to test. If a client is missing, the
agent falls back to Python with an explicit notice — no silent failures.

| Engine | Native CLI | Python Fallback |
|---|---|---|
| **MySQL** / MariaDB | `mysql` + `sed` | `mysql-connector-python` |
| **PostgreSQL** | `psql` | `psycopg2-binary` |
| **MSSQL** | `sqlcmd` + `bcp` | `pymssql` |

- **MySQL / MariaDB** — `mysql` (e.g. `sudo apt install mysql-client` on
  Debian/Ubuntu, or the `mysql` package in your distribution's package manager)
- **PostgreSQL** — `psql` (e.g. `sudo apt install postgresql-client`)
- **MSSQL** — `sqlcmd` and `bcp` (Microsoft `mssql-tools18` — see
  [Microsoft's Linux setup guide](https://learn.microsoft.com/sql/linux/sql-server-linux-setup-tools))

Every connection test is wrapped in a 10-second hard timeout using the GNU
`timeout` command, which ships with coreutils on Linux by default — no extra
install needed. If `timeout` is somehow unavailable, the agent uses a
built-in shell fallback.

Optional Python fallbacks — only needed if you skip the native clients:

```bash
pip install mysql-connector-python psycopg2-binary pymssql
```

> `mysqldump` / `pg_dump` are **not** used for export — the agent pipes the
> `mysql` / `psql` CLI output directly to CSV for exact formatting control.

<br>

## Installation

Requires [Claude Code](https://claude.ai/code).

### Install from GitHub (recommended)

The repository doubles as a plugin marketplace. Add it as a marketplace and
install the plugin:

```bash
# 1. Register the repository as a marketplace
claude plugin marketplace add JAEL-G/AbyssDB-Agent

# 2. Install the plugin
claude plugin install abyssdb-agent@abyssdb
```

Verify:

```bash
/abyssdb-probe
```

**Updates.** Third-party marketplaces ship with auto-update disabled. To
receive new releases automatically, enable auto-update for `abyssdb` in
`/plugin` → Marketplaces. To update manually:

```bash
claude plugin marketplace update abyssdb
claude plugin update abyssdb-agent
```

### Test locally during development

```bash
git clone https://github.com/JAEL-G/AbyssDB-Agent.git abyssdb-agent
cd abyssdb-agent
claude --plugin-dir ./abyssdb-agent
```

`--plugin-dir` loads the plugin for the current session only — no install
step. Use it while developing; to keep the plugin, install it via the
marketplace flow above.

Optional Python fallbacks — see [Requirements](#requirements).

<br>

## Usage


| Command | Purpose |
|---|---|
| `/abyssdb-probe` | Start database reconnaissance |
| `/abyssdb-audit` | Alias — same behavior |

Credentials accepted in any format:

```
mysql://user:pass@10.x.x.x/db_name
{"type": "postgresql", "host": "db.example.com", "username": "app", "password": "..."}
host=192.168.1.100 port=3306 user=root password=... type=mysql
Connect to the MSSQL server at 10.0.0.5 with user sa and password ...
```

Type `exit` at any prompt to disengage. Previous targets are rediscovered
automatically on restart — enter the folder name to reconnect.

<br>

## Architecture

```
abyssdb-agent/
│
├── agents/abyssdb.md                     ← Agent persona + state machine
├── commands/
│   ├── abyssdb-probe.md                  ← /abyssdb-probe
│   └── abyssdb-audit.md                  ← /abyssdb-audit (alias)
├── skills/                               ← 9 single-purpose sub-agents
│   ├── database-target-parser/           ← Parse any credential format
│   ├── database-connection-validator/    ← Test with 10s timeout
│   ├── database-enumerator/              ← DBs → tables → columns
│   ├── database-sensitivity-analyzer/    ← 80+ pattern detection
│   ├── database-dump-manager/            ← CSV export + tracking
│   ├── filesystem-target-manager/        ← Folder discovery + I/O
│   ├── output-format-enforcer/           ← 22-template validation
│   ├── session-state-manager/            ← State + transition enforcement
│   └── agent-integrity-audit/            ← Self-validation
├── resources/
│   ├── tools/database_tools.md           ← Exact commands (source of truth)
│   ├── templates/output_formats.md       ← 22 canonical output templates
│   └── workflows/database_audit_workflow.md ← State machine specification
├── docs/                                 ← Architecture, install, usage guides
├── specs/                                ← Authoritative behavior specification
├── assets/                               ← Banner artwork
├── scripts/validate_plugin.sh            ← 56-check validation suite
├── .claude-plugin/
│   ├── plugin.json                       ← Plugin manifest
│   └── marketplace.json                  ← Marketplace catalog (GitHub installs)
├── README.md
├── SECURITY.md                           ← Authorized-use security policy
└── LICENSE
```

Every database command is locked to an exact string in
`resources/tools/database_tools.md`. Skills define *what* to do and *when*.
The tools file defines *exactly how*. 21 approaches are explicitly forbidden —
no ORMs, no GUI tools, no approximate row counts, no invented queries.

<br>

## Design Decisions


**Deterministic execution.** The AI decides what to inspect, not how to query.
Every SQL command is fixed. Every output format is templated (22 templates).
Tool selection cannot drift between sessions.

**Mandatory gates.** Three confirmation points block the agent from
enumerating, scanning, or exporting without explicit approval. No gate
can be skipped.

**10-second timeout.** Every connection attempt is wrapped in `timeout 10`.
Dead hosts produce an immediate error — no hanging, no retries.

**Read-only.** The agent runs `SELECT`, `SHOW`, `DESCRIBE`, `\d`, and
`COUNT(*)`. It never modifies data, creates objects, or alters configuration.

**Local only.** All extracted data stays on your machine. Nothing is
transmitted externally. Credentials are written only to `connection_info.txt`
in the local target folder.

<br>

## Roadmap


- [ ] Oracle DB and SQLite support
- [ ] HTML/PDF report generation from export summaries
- [ ] Credential vault integration
- [ ] Add in-action video to README.md

Ideas and PRs welcome.

<br>

## A Learning Project

AbyssDB Agent began as a way to learn by building — getting hands-on experience with different aspects of Claude Code:
plugins, agents, skills, commands, and the
marketplace. The idea was to use Claude Code to automate a whole workflow from
start to finish, and to see how precise it could work while completely easing the workload from the user.

Consider this a **proof of concept**. It works, and it's tested on the
scenarios documented here, but don't expect it to be 100% perfect. There will
be edge cases, quirks, and room for improvement — that's part of the fun.
Feedback, ideas, and PRs are always welcome (see the
[Roadmap](#roadmap)).

<br>

## License


MIT — see [LICENSE](LICENSE).

<p align="center">
  <sub>⚠️ For authorized security testing only. Do not use against systems<br>
  you do not own or have explicit permission to test. The author is<br>
  not responsible for any misuse of this software.</sub>
</p>
