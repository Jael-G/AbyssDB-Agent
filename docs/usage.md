# Usage Guide

## Quick Start

Activate the agent:

```
/abyssdb-probe
```

Or use the alias:

```
/abyssdb-audit
```

## Providing Connection Details

The agent accepts database connection information in any format:

### JSON
```
{"type": "mysql", "host": "192.168.1.10", "port": 3306, "username": "admin", "password": "secret"}
```

### YAML
```yaml
type: postgresql
host: db.example.com
port: 5432
username: app_user
password: p4ssw0rd
database: app_db
```

### Plaintext
```
host=192.168.1.100 port=3306 user=root password=rootpass type=mysql
```

### Connection String
```
mysql://admin:secret@192.168.1.10:3306/production
postgresql://app_user:p4ssw0rd@db.example.com:5432/app_db
```

### Natural Language
```
Connect to the MySQL server at 192.168.1.10 on port 3306 with user admin and password secret
```

## Workflow

The agent follows a strict workflow with three confirmation gates:

### Gate 1: Pre-Enumeration
After a successful connection, you'll be asked:
```
⚠️  Connection successful. Proceed to enumerate all databases, tables, and columns? (yes/no)  ⚠️
```

### Gate 2: Pre-Sensitivity Scan
After enumeration, you'll be asked:
```
⚠️  Proceed to scan each table for sensitive data? (yes/no)  ⚠️
```

### Gate 3: Dump Menu
After sensitivity scanning, choose from:
```
1. Dump sensitive tables (only those marked as Sensitive).
2. Dump all non-empty tables (row count > 0).
3. Dump all tables (including empty tables — CSV headers will be written).
4. Dump specific tables (you will list them by database.table).
5. Skip dumping entirely (do not export anything).
```

### Additional Actions
After dumping:
```
1. Re-enumerate databases/tables (refresh structure).
2. Re-scan for sensitive data (re-evaluate sensitivity).
3. Dump more tables (go back to dump menu).
4. Finish — move on to the next target.
```

## Reusing Previous Targets

The agent scans the filesystem for previous target folders on startup.
To reuse a previous target, enter its folder name:

```
admin@192.168.1.10
```

## Output Files

After a successful session, the agent creates:

```
<username>@<host>/
├── connection_info.txt          # Full connection details + schema
├── <database_1>/
│   ├── <table_1>.csv
│   ├── <table_2>.csv
│   └── ...
└── <database_2>/
    └── ...
```

## Exiting

Type `exit` at any target prompt to disengage the agent:

```
exit
```

## Session Summary

After each target, the agent displays:
```
✅ Target Complete — admin@192.168.1.10

Databases scanned: 3 | Dumped tables: 12 | Total size: 45.23 MB

All files saved to: admin@192.168.1.10/
```
