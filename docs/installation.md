# Installation Guide

## Prerequisites

- **Claude Code** installed and configured
- **Linux** (the tool has only been tested on Linux)
- One or more native database clients (optional — Python fallback available):
  - MySQL: `mysql` CLI + `sed`
  - PostgreSQL: `psql` CLI
  - MSSQL: `sqlcmd` + `bcp`
- GNU `timeout` for the 10-second connection timeout — ships with coreutils
  on Linux by default; the agent falls back to a built-in shell timeout if it
  is unavailable.

## Installation

### Method 1: Install from GitHub (recommended)

The repository doubles as a plugin marketplace. Add it as a marketplace and
install the plugin:

```bash
# 1. Register the repository as a marketplace
claude plugin marketplace add JAEL-G/AbyssDB-Agent

# 2. Install the plugin
claude plugin install abyssdb-agent@abyssdb
```

Both steps can also be done interactively with `/plugin marketplace add` and
`/plugin install`.

**Updates.** Third-party marketplaces ship with auto-update disabled. To
receive new releases automatically, enable auto-update for `abyssdb` in
`/plugin` → Marketplaces. To update manually:

```bash
claude plugin marketplace update abyssdb
claude plugin update abyssdb-agent
```

### Method 2: Test locally during development

```bash
git clone https://github.com/JAEL-G/AbyssDB-Agent.git abyssdb-agent
cd abyssdb-agent
claude --plugin-dir ./abyssdb-agent
```

`--plugin-dir` loads the plugin for the current session only — nothing is
installed or registered. Use it while developing; to keep the plugin, install
it via Method 1.

## Verify Installation

Start Claude Code and run:

```
/abyssdb-probe
```

You should see:

```
🔍 AbyssDB Agent — Database Prober Mode

📂 No previous targets found.

Provide database connection details.
```

## Python Fallback Setup (Optional)

If native database clients are unavailable, install Python drivers:

```bash
# MySQL
pip install mysql-connector-python

# PostgreSQL
pip install psycopg2-binary

# MSSQL
pip install pymssql
```

The agent will automatically fall back to Python when native clients are
not found, displaying:

```
⚠️  Using Python fallback (mysql.connector) because mysql is not available on this system.
```

## Uninstallation

```bash
# Disable the plugin
claude plugin disable abyssdb-agent

# Remove the marketplace registration
claude plugin marketplace remove abyssdb
```

To fully uninstall, open the `/plugin` manager in Claude Code, select the
plugin, and remove it.
