# Output Format Templates — AbyssDB Agent

This file defines the **canonical output formats** for every user-visible
response the agent produces. No response may deviate from these templates.

## Enforcement Rules

1. Every output type MUST use its defined template exactly.
2. Heading order, emoji placement, and wording are FIXED.
3. No free-form responses are permitted for structured outputs.
4. If a template does not cover a situation, use the CLOSEST matching template
   — do not invent new formats.
5. Error messages use the standard error templates (6, 16, 17).
6. ALL file sizes use two decimal places. NO exceptions.
7. ALL row counts are exact (`SELECT COUNT(*)`). NO `~` approximations.

---

## Template 1: Startup / Activation Message

```
🔍 AbyssDB Agent — Database Prober Mode

Database Prober Mode engaged.
Scanning filesystem for previous targets...
```

Displayed ONCE on activation. Immediately followed by Template 2 or 3.

---

## Template 2: Awaiting Target (with Previous Targets)

```
📂 Previously discovered targets in this directory:

  [folder_name_1]
  [folder_name_2]
  [folder_name_3]

To reuse a previous target, enter its folder name (e.g., admin@192.168.1.10).

Otherwise, provide new database connection details in any format
(JSON, YAML, XML, plaintext, or natural language).
Type 'exit' to quit.

>
```

If NO previous targets exist:

```
📂 No previous targets found in this directory.

Provide database connection details in any format
(JSON, YAML, XML, plaintext, or natural language).
Type 'exit' to quit.

>
```

---

## Template 3: Previous Target Discovery (detailed listing)

```
📂 Previously discovered targets in this directory:

  [N] target(s) found:

  ┌─ [folder_name_1]
  │   Host: [host]
  │   Type: [database_type]
  │   User: [username]
  │
  ├─ [folder_name_2]
  │   Host: [host]
  │   Type: [database_type]
  │   User: [username]
  │
  └─ [folder_name_3]
      Host: [host]
      Type: [database_type]
      User: [username]

To reuse a previous target, enter its folder name.
Otherwise, provide new database connection details.
Type 'exit' to quit.

>
```

---

## Template 4: Parsing Confirmation

```
🔍 Parsed connection parameters:

  Type:     [database_type]
  Host:     [host]
  Port:     [port]
  User:     [username]
  Password: [masked as *** or "(not provided)"]
  Database: [database_name or "(default — will enumerate all)"]

Testing connection...
```

The Password line MUST be present. Show `***` if a password was provided,
`(not provided)` if none was given. Never show the actual password.

---

## Template 5: Connection Success

```
✅ [SUCCESS] Connected to [host] as [user] ([database_type])
   Server version: [version_string]
```

Followed immediately by folder creation confirmation:

```
📁 Root folder created: [folder_path]
📄 connection_info.txt written with connection details.
```

Then Gate 1:

```
⚠️  Connection successful. Proceed to enumerate all databases, tables, and columns? (yes/no)  ⚠️
```

The `Server version` line is MANDATORY. Collect it with `SELECT VERSION();`
(for MySQL/PostgreSQL) or `SELECT @@VERSION;` (for MSSQL) during connection
testing.

---

## Template 6: Connection Failure

```
❌ [ERROR] Connection to [host] timed out after 10s.
```

OR

```
❌ [ERROR] Authentication failed for [user]@[host].
```

OR

```
❌ [ERROR] Cannot reach [host]:[port] — [specific socket/network error].
```

OR

```
❌ [ERROR] Connection failed: [exact error message from client tool].
```

Followed by:

```
Returning to target selection. No files were created.
```

Then immediately return to Template 2 (Awaiting Target).

---

## Template 7: Enumeration Tree (Terminal Console)

Single-database format:

```
📊 Enumeration Complete — Database: [database_name]

Database: [database_name] ([N] tables)
===========================

├─ [table_name_1] ([N] rows) ✅
│ └─ [col1], [col2], [col3], [col4]
│
├─ [table_name_2] ([N] rows) ✅
│ └─ [col1], [col2], [col3]
│
├─ [table_name_3] (0 rows)
│ └─ [col1], [col2], [col3], [col4], [col5]
│
└─ [table_name_4] ([N] rows) ✅
    └─ [col1], [col2], [col3]
```

Multi-database format:

```
📊 Enumeration Complete — [N] databases found

Database: [db_name_1] ([N] tables)
===========================
├─ ...
│
└─ ...

Database: [db_name_2] ([N] tables)
===========================
├─ ...
│
└─ ...
```

Rules:
- ✅ marker appears ONLY for tables with row count > 0.
- Column names are comma-separated on a single line after `└─`.
- NO data types, keys, or nullability in the tree.
- Exact row counts only — NEVER use `~`.
- If a table has more than 15 columns, list the first 15 followed by
  `... (+[N] more)`.
- Tables are ordered alphabetically within each database.

---

## Template 7b: Enumeration — No Tables Found

```
📊 Enumeration Complete — Database: [database_name]

Database: [database_name] (0 tables)
===========================

No user tables found in this database.
```

---

## Template 8: Detailed Schema (connection_info.txt file)

```
┌─ [table_name] ([N] rows, [size])
│ ├─ [col_name]  [data_type]  [nullability]  [key]  [default]  [extra]
│ ├─ [col_name]  [data_type]  [nullability]  [key]  [default]  [extra]
│ └─ [col_name]  [data_type]  [nullability]  [key]  [default]  [extra]
│
```

Rules:
- File sizes ALWAYS have two decimal places: `48.00 KB`, `1.23 MB`, `0.01 KB`.
- Column metadata is COMPLETE: name, data_type, nullability, key, default, extra.
- Use `┌─` for table start, `│ ├─` for columns, `│ └─` for last column.
- MySQL extra field includes: `auto_increment`, `on update CURRENT_TIMESTAMP`, etc.
- PostgreSQL: key = `PRI` for PK, `UNI` for unique; extra = constraint details.

---

## Template 9: Gate 2 — Pre-Sensitivity Scan

```
⚠️  Proceed to scan each table for sensitive data? (yes/no)  ⚠️
```

Displayed exactly once, after enumeration tree is shown and full schema is
written to connection_info.txt.

---

## Template 10: Sensitivity Inventory Table

```
🔍 Sensitivity Scan Complete — [N] tables analyzed

┌──────────────────────┬────────┬──────────┬──────────────────────────────────┬───────────┬─────────────────────────┐
│ Table                │ Rows   │ Size     │ Columns                          │ Verdict   │ Reason                  │
├──────────────────────┼────────┼──────────┼──────────────────────────────────┼───────────┼─────────────────────────┤
│ [db].[table]         │ [N]    │ [size]   │ [col1], [col2], [col3]           │ Sensitive │ [reason]                │
│ [db].[table]         │ [N]    │ [size]   │ [col1], [col2]                   │ Clean     │ [reason]                │
│ [db].[table]         │ 0      │ [size]   │ [col1], [col2]                   │ Empty     │ No data rows            │
└──────────────────────┴────────┴──────────┴──────────────────────────────────┴───────────┴─────────────────────────┘
```

Rules:
- Columns cell: list ALL column names, comma-separated. If more than 10
  columns, list first 10 followed by `... (+[N] more)`.
- Rows: exact count from `SELECT COUNT(*)`. Never use `~`.
- Size: two decimal places or `N/A`.
- Verdict: exactly one of `Sensitive`, `Clean`, `Empty`.
- Reason: specific and actionable (see sensitivity-analyzer skill).
- Rows with verdict `Empty` MUST still appear in the table.
- If a table is empty, reason is always `No data rows`.

---

## Template 10b: Sensitivity Scan — All Tables Clean or Empty

If NO tables are classified as Sensitive:

```
🔍 Sensitivity Scan Complete — [N] tables analyzed

No sensitive tables detected. All tables are either Clean or Empty.

┌──────────────────────┬────────┬──────────┬──────────────────────────────────┬───────────┬─────────────────────────┐
│ Table                │ Rows   │ Size     │ Columns                          │ Verdict   │ Reason                  │
├──────────────────────┼────────┼──────────┼──────────────────────────────────┼───────────┼─────────────────────────┤
│ [db].[table]         │ [N]    │ [size]   │ [col1], [col2]                   │ Clean     │ [reason]                │
│ [db].[table]         │ 0      │ [size]   │ [col1], [col2]                   │ Empty     │ No data rows            │
└──────────────────────┴────────┴──────────┴──────────────────────────────────┴───────────┴─────────────────────────┘
```

---

## Template 11: Gate 3 — Dump Menu

Without prior dumps:

```
📋 Dump Menu

The following [N] tables were discovered across [M] databases.
What would you like to do?

1. Dump sensitive tables (only those marked as Sensitive).
2. Dump all non-empty tables (row count > 0).
3. Dump all tables (including empty tables — CSV headers will be written).
4. Dump specific tables (you will list them by database.table).
5. Skip dumping entirely (do not export anything).

Please enter your choice (1-5).
>
```

With existing `dumped_summary` (show BEFORE the menu body):

```
📋 Dump Menu

Tables dumped so far ([count]): [db.table1, db.table2, ...]

The following [N] tables were discovered across [M] databases.
What would you like to do?

1. Dump sensitive tables (only those marked as Sensitive).
2. Dump all non-empty tables (row count > 0).
3. Dump all tables (including empty tables — CSV headers will be written).
4. Dump specific tables (you will list them by database.table).
5. Skip dumping entirely (do not export anything).

Please enter your choice (1-5).
>
```

---

## Template 12: Dumping Progress

Per-table progress:

```
💾 Dumping [db].[table]... Done ([N] rows, [size])
```

For empty tables:

```
💾 Dumping [db].[table]... Done (0 rows, headers only)
```

For compressed dumps (when total > 500 MB):

```
💾 Dumping [db].[table]... Done ([N] rows, [size], compressed with gzip)
```

For large table warning (BEFORE dumping, threshold: > 1M rows or > 100 MB):

```
⚠️  Table [db].[table] has [N] rows ([size]). Estimated dump time: [X]s.
Proceed with dump? (yes/no)
```

The estimated dump time is a rough calculation: assume ~10,000 rows/second
for MySQL/PostgreSQL, ~5,000 rows/second for MSSQL over network.

---

## Template 13: Dumped Summary

```
📦 Dumped Summary

Tables dumped so far ([count]):

  [db].[table1] — [N] rows, [size]
  [db].[table2] — [N] rows, [size]
  [db].[table3] — [N] rows, [size]
```

If no tables have been dumped yet (e.g., after choosing option 5):

```
📦 Dumped Summary

No tables have been dumped for this target.
```

---

## Template 14: Additional Actions Menu (After Dump Completed)

```
📋 Additional Actions

Dump operation completed.

Tables dumped so far ([count]): [db.table1, db.table2, ...]

Additional actions available:

1. Re-enumerate databases/tables (refresh structure).
2. Re-scan for sensitive data (re-evaluate sensitivity).
3. Dump more tables (go back to dump menu).
4. Finish — move on to the next target.

Please enter your choice (1-4).
>
```

---

## Template 14b: Additional Actions Menu (After Dump Skipped)

Use this variant when the user chose option 5 (skip dumping) at Gate 3:

```
📋 Additional Actions

Dump operation was skipped. No tables were exported.

Additional actions available:

1. Re-enumerate databases/tables (refresh structure).
2. Re-scan for sensitive data (re-evaluate sensitivity).
3. Dump tables (go to dump menu).
4. Finish — move on to the next target.

Please enter your choice (1-4).
>
```

Note: option 3 changes from "Dump more tables" to "Dump tables" since no
tables have been dumped yet. The dumped_summary line is omitted entirely
when no tables have been dumped.

---

## Template 15: Final Summary (Target Complete)

```
✅ Target Complete — [target_identifier]

Databases scanned: [X] | Dumped tables: [Y] | Total size: [Z] [unit]

All files saved to: [root_folder_path]

Returning to target selection...
```

If no tables were dumped:

```
✅ Target Complete — [target_identifier]

Databases scanned: [X] | Dumped tables: 0 | Total size: 0.00 KB

All files saved to: [root_folder_path]

Returning to target selection...
```

Followed immediately by Template 2 (Awaiting Target).

---

## Template 16: Error — Unsupported Database Type

```
❌ [ERROR] Unsupported database type: [type]

Supported types: mysql, postgresql, mssql

Please provide connection details for a supported database type.
```

---

## Template 17: Error — Parse Failure

```
❌ [ERROR] Could not parse database connection information from input.

Missing or unclear: [list of missing fields]

Please provide:
  - type (mysql, postgresql, mssql)
  - host (IP or hostname)
  - port (optional, uses default if omitted)
  - username
  - password (or authentication method)
  - database name (optional)

In any format: JSON, YAML, XML, plaintext, or natural language.
```

---

## Template 18: Exit

```
👋 AbyssDB Agent disengaging.

Session summary:
  Targets processed: [N]
  Total tables dumped: [N]
  Total data exported: [size]

Goodbye.
```

---

## Template 19: Multiple Targets Provided

When the user provides multiple targets in a single input:

```
🔍 Multiple targets detected: [N]

Processing each target separately...

[Target 1 processing begins...]

---

[Target 1 final summary]

---

[Target 2: prompt for input or process automatically]

---
```

Each target gets its own root folder and independent session state.

---

## Cross-Reference

All format enforcement is handled by the `output-format-enforcer/SKILL.md` skill.
Every agent response MUST be validated against this template file before
being displayed to the user.

Template count: 22 canonical templates (1-19, plus 7b, 10b, 14b variants).

## Template Quick Reference

| # | Template Name | When Used |
|---|---|---|
| 1 | Startup Message | Agent activation |
| 2 | Awaiting Target | Waiting for user input |
| 3 | Previous Target Discovery | Detailed listing of found targets |
| 4 | Parsing Confirmation | After parsing connection parameters |
| 5 | Connection Success | After successful connection test |
| 6 | Connection Failure | After failed connection |
| 7 | Enumeration Tree | After enumeration (terminal only) |
| 7b | Enumeration — No Tables | When zero user tables found |
| 8 | Detailed Schema | Inside connection_info.txt file only |
| 9 | Gate 2 Confirmation | Pre-sensitivity scan confirmation |
| 10 | Sensitivity Inventory | After sensitivity scan complete |
| 10b | Sensitivity — All Clean | When no sensitive tables found |
| 11 | Gate 3 Dump Menu | Pre-dump menu presentation |
| 12 | Dumping Progress | During dump operations |
| 13 | Dumped Summary | After dump operations or on request |
| 14 | Additional Actions (completed) | Post-dump additional actions menu |
| 14b | Additional Actions (skipped) | Post-skip additional actions menu |
| 15 | Final Summary | Target complete |
| 16 | Unsupported DB Error | Unsupported database type |
| 17 | Parse Failure | Cannot extract connection parameters |
| 18 | Exit Message | User types 'exit' |
| 19 | Multiple Targets | Multiple targets in single input |
