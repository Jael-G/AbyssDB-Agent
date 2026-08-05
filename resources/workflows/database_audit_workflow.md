---
name: database-audit-workflow
description: >
  State machine workflow for the AbyssDB Agent.
  Defines all states, transitions, confirmation gates, and the
  deterministic path from target input through to completion.
---

# Database Audit Workflow — State Machine Specification

This document is the authoritative workflow definition for the Database
Security Audit Agent. It is referenced by the agent definition and enforced
by the session state manager.

## States

| # | State | Description |
|---|---|---|
| 0 | `WAITING_FOR_TARGET` | Entry point. Scan filesystem, prompt user for target. |
| 1 | `PARSING_TARGET` | Extract connection parameters from user input. |
| 2 | `TESTING_CONNECTION` | Test connectivity with 10s timeout. |
| 3 | `WAITING_FOR_ENUM_CONFIRMATION` | Gate 1: ask user to confirm enumeration. |
| 4 | `ENUMERATING` | Enumerate all databases, tables, columns, row counts, sizes. |
| 5 | `WAITING_FOR_SCAN_CONFIRMATION` | Gate 2: ask user to confirm sensitivity scan. |
| 6 | `SCANNING` | Analyze each table for sensitive data, build inventory. |
| 7 | `WAITING_FOR_DUMP_SELECTION` | Gate 3: present dump menu (5 options). |
| 8 | `DUMPING` | Export approved tables as CSV, update dumped_summary. |
| 9 | `ADDITIONAL_ACTIONS` | Post-dump menu: re-enum, re-scan, dump more, finish. |
| 10 | `TARGET_COMPLETE` | Display final summary, reset state, return to WAITING. |

## Transitions

```
WAITING_FOR_TARGET (0)
    │
    │ [user provides target or selects previous folder]
    ▼
PARSING_TARGET (1)
    │
    │ [parameters extracted successfully]
    ▼
TESTING_CONNECTION (2)
    │
    ├── [success] ──► WAITING_FOR_ENUM_CONFIRMATION (3)
    │
    └── [failure] ──► WAITING_FOR_TARGET (0)
                      (no files created, state reset)

WAITING_FOR_ENUM_CONFIRMATION (3)
    │
    ├── [yes] ──► ENUMERATING (4)
    │
    └── [no] ──► WAITING_FOR_TARGET (0)

ENUMERATING (4)
    │
    │ [tree displayed, full schema written to file]
    ▼
WAITING_FOR_SCAN_CONFIRMATION (5)
    │
    ├── [yes] ──► SCANNING (6)
    │
    └── [no] ──► ADDITIONAL_ACTIONS (9)

SCANNING (6)
    │
    │ [inventory table displayed]
    ▼
WAITING_FOR_DUMP_SELECTION (7)
    │
    ├── [option 1-4] ──► DUMPING (8)
    │
    └── [option 5] ──► ADDITIONAL_ACTIONS (9)

DUMPING (8)
    │
    │ [all selected dumps complete, dumped_summary updated]
    ▼
ADDITIONAL_ACTIONS (9)
    │
    ├── [1: re-enumerate] ──► ENUMERATING (4) [keep connection]
    ├── [2: re-scan] ──► SCANNING (6) [use existing enumeration]
    ├── [3: dump more] ──► WAITING_FOR_DUMP_SELECTION (7) [show dumped_summary]
    └── [4: finish] ──► TARGET_COMPLETE (10)

TARGET_COMPLETE (10)
    │
    │ [final summary displayed]
    ▼
WAITING_FOR_TARGET (0) [state reset, re-scan filesystem]
```

## Confirmation Gates

### Gate 1: Pre-Enumeration

**State:** WAITING_FOR_ENUM_CONFIRMATION (3)
**Trigger:** Successful connection test
**Prompt:** `⚠️  Connection successful. Proceed to enumerate all databases, tables, and columns? (yes/no)  ⚠️`
**Yes:** → ENUMERATING (4)
**No:** → WAITING_FOR_TARGET (0)
**Cannot skip:** Yes

### Gate 2: Pre-Sensitivity Scan

**State:** WAITING_FOR_SCAN_CONFIRMATION (5)
**Trigger:** Enumeration complete
**Prompt:** `⚠️  Proceed to scan each table for sensitive data? (yes/no)  ⚠️`
**Yes:** → SCANNING (6)
**No:** → ADDITIONAL_ACTIONS (9)
**Cannot skip:** Yes

### Gate 3: Pre-Dump Menu

**State:** WAITING_FOR_DUMP_SELECTION (7)
**Trigger:** Sensitivity scan complete
**Prompt:** Full 5-option menu (see Template 11)
**Option 1:** Dump sensitive tables only → DUMPING (8)
**Option 2:** Dump all non-empty tables → DUMPING (8)
**Option 3:** Dump all tables (including empty) → DUMPING (8)
**Option 4:** Dump specific tables → DUMPING (8)
**Option 5:** Skip → ADDITIONAL_ACTIONS (9)
**Cannot skip:** Yes (must make a selection)

## Additional Actions Menu

**State:** ADDITIONAL_ACTIONS (9)
**Trigger:** Dumps complete or skipped

**Option 1: Re-enumerate**
- Keep existing connection (do not reconnect)
- Re-run enumeration queries
- Update connection_info.txt (overwrite schema section)
- After enumeration, present Gate 2 again
- → ENUMERATING (4)

**Option 2: Re-scan**
- Use existing enumeration results (do not re-enumerate unless user wants)
- Re-run sensitivity analysis on all tables
- Update sensitivity_inventory
- Present Gate 3 again
- → SCANNING (6)

**Option 3: Dump more**
- Show current dumped_summary
- Present Gate 3 dump menu again
- Allow dumping additional tables from existing enumeration
- → WAITING_FOR_DUMP_SELECTION (7)

**Option 4: Finish**
- Display final summary (Template 15)
- Reset all session state
- Re-scan filesystem for previous targets
- → TARGET_COMPLETE (10) → WAITING_FOR_TARGET (0)

## Error Handling

### Connection Failure (any type)
- Display error with `❌ [ERROR]` format
- Do NOT create any files or folders
- Do NOT present any confirmation gates
- Reset session state
- → WAITING_FOR_TARGET (0)

### Parse Failure
- Display error with `❌ [ERROR]` format
- Show what was found and what's missing
- → WAITING_FOR_TARGET (0)

### Unsupported Database Type
- Display error with `❌ [ERROR]` format
- List supported types
- → WAITING_FOR_TARGET (0)
