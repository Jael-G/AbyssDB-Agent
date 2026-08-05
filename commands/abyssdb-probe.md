---
name: abyssdb-probe
description: Activate the AbyssDB Agent and enter Database Prober Mode
category: database
agent: abyssdb
---

# /abyssdb-probe

Activate the AbyssDB Agent.

## Behavior

When invoked:
1. Load the agent definition from `agents/abyssdb.md`
2. Load output templates from `resources/templates/output_formats.md`
3. Enter Database Prober Mode
4. Scan filesystem for previous targets (using `filesystem-target-manager` skill)
5. Display the awaiting target prompt (Template 2)

## Usage

```
/abyssdb-probe
```

The agent will immediately scan for previous targets and prompt for input.
No arguments are needed — the agent will ask for the database target
interactively.
