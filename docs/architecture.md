# Architecture — AbyssDB Agent

## Overview

AbyssDB Agent is a Claude Code plugin that operates as
a specialized database security auditing tool in
Database Prober Mode.

## Component Architecture

```
┌──────────────────────────────────────────────────────────┐
│                    User Interface                         │
│              /abyssdb-probe  or  /abyssdb-audit                    │
└──────────────────────┬───────────────────────────────────┘
                       │
                       ▼
┌──────────────────────────────────────────────────────────┐
│          AbyssDB Agent                    │
│          (agents/abyssdb.md)             │
│                                                          │
│  ┌─────────────────────────────────────────────────┐    │
│  │         Database Prober Mode                      │    │
│  │                                                   │    │
│  │  State Machine: 11 states, 18 transitions         │    │
│  │  Confirmation Gates: 3 hard blockers              │    │
│  │  Session State: 8 variables tracked               │    │
│  └─────────────────────────────────────────────────┘    │
└──────────────────────┬───────────────────────────────────┘
                       │
        ┌──────────────┼──────────────────┐
        ▼              ▼                  ▼
┌──────────┐   ┌──────────────┐   ┌──────────────┐
│ Commands │   │   Skills     │   │  Resources   │
│   (2)    │   │    (9)       │   │    (3)       │
└──────────┘   └──────────────┘   └──────────────┘
```

### Agent (`agents/abyssdb.md`)

The central persona definition. Contains:
- Identity and operating mode (Database Prober Mode)
- Complete state machine diagram and transition rules
- Three confirmation gate definitions
- Session state variable definitions
- Output format enforcement rules
- Tool selection rules reference
- Filesystem behavior specifications
- All mandatory constraints and guidelines

### Commands (`commands/`)

Slash commands that activate the agent:

| Command | File | Purpose |
|---|---|---|
| `/abyssdb-probe` | `commands/abyssdb-probe.md` | Primary activation — loads agent + templates |
| `/abyssdb-audit` | `commands/abyssdb-audit.md` | Alias for `/abyssdb-probe` |

### Skills (`skills/`)

Nine specialized sub-agents, each with a single responsibility:

#### Input Processing
| Skill | Directory | Responsibility |
|---|---|---|
| `database-target-parser` | `skills/database-target-parser/` | Parse JSON, YAML, XML, plaintext, connection strings, natural language |
| `database-connection-validator` | `skills/database-connection-validator/` | Test connectivity with 10s timeout, select native client, handle auth failures |

#### Enumeration & Analysis
| Skill | Directory | Responsibility |
|---|---|---|
| `database-enumerator` | `skills/database-enumerator/` | Enumerate DBs → tables → columns, tree output, exact row counts, full metadata |
| `database-sensitivity-analyzer` | `skills/database-sensitivity-analyzer/` | Metadata keyword matching, sample inspection, table classification |

#### Data Export
| Skill | Directory | Responsibility |
|---|---|---|
| `database-dump-manager` | `skills/database-dump-manager/` | Dump menu, CSV export, header enforcement, dumped_summary tracking |

#### Infrastructure
| Skill | Directory | Responsibility |
|---|---|---|
| `filesystem-target-manager` | `skills/filesystem-target-manager/` | Previous target discovery, folder naming, connection_info.txt I/O |
| `output-format-enforcer` | `skills/output-format-enforcer/` | Validate every response against 22 canonical templates |
| `session-state-manager` | `skills/session-state-manager/` | Track 8 state variables, enforce transitions, session reset |
| `agent-integrity-audit` | `skills/agent-integrity-audit/` | Complete self-validation against specification |

### Resources (`resources/`)

Reference documents loaded by the agent and skills:

| Resource | File | Purpose |
|---|---|---|
| Database Tools | `resources/tools/database_tools.md` | Exact commands for MySQL, PostgreSQL, MSSQL; forbidden alternatives; fallback scripts |
| Output Templates | `resources/templates/output_formats.md` | 22 canonical output templates with fixed ordering, emoji, and wording |
| Workflow | `resources/workflows/database_audit_workflow.md` | Complete state machine specification with all transitions |

## State Machine

```
WAITING_FOR_TARGET
    │
    ▼
PARSING_TARGET ──► TESTING_CONNECTION
                        │
                  ┌─────┴─────┐
                  ▼           ▼
              success      failure → WAITING_FOR_TARGET
                  │
                  ▼
         🚪 GATE 1 (enumerate?)
                  │
                  ▼
            ENUMERATING
                  │
                  ▼
         🚪 GATE 2 (scan?)
                  │
                  ▼
             SCANNING
                  │
                  ▼
         🚪 GATE 3 (dump menu: 1-5)
                  │
                  ▼
              DUMPING
                  │
                  ▼
         ADDITIONAL_ACTIONS
         (re-enum | re-scan | dump more | finish)
                  │
                  ▼
          TARGET_COMPLETE → WAITING_FOR_TARGET
```

## Data Flow

```
User Input (any format)
    │
    ▼
database-target-parser
    │ (connection_info object)
    ▼
database-connection-validator
    │ (✅/❌ with timeout)
    ▼
database-enumerator
    │ (enumeration_results)
    ├── Terminal: tree format (Template 7)
    └── File: connection_info.txt (Template 8)
    ▼
database-sensitivity-analyzer
    │ (sensitivity_inventory)
    └── Terminal: inventory table (Template 10)
    ▼
database-dump-manager
    │ (dumped_summary)
    └── Files: CSV per table
    ▼
session-state-manager
    └── TARGET_COMPLETE → reset → WAITING_FOR_TARGET
```

## Design Principles

1. **Deterministic tool selection**: Every database operation has an exact
   primary command and an exact fallback script. No improvisation.
2. **Fixed output formats**: 22 canonical templates control every response.
   No free-form text.
3. **Mandatory confirmation gates**: Three hard blockers prevent enumeration,
   scanning, or dumping without user approval.
4. **State machine enforcement**: 11 states with 18 defined transitions.
   Invalid transitions are blocked.
5. **Single source of truth**: `resources/tools/database_tools.md` is the
   authoritative command reference. Skills reference it; they don't redefine
   commands.
