#!/usr/bin/env bash
set -euo pipefail

# =============================================================================
# AbyssDB Agent — Plugin Validation Script
# =============================================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

PASS=0
FAIL=0
WARN=0

pass()  { echo -e "  ${GREEN}[PASS]${NC} $1"; PASS=$((PASS + 1)); }
fail()  { echo -e "  ${RED}[FAIL]${NC} $1"; FAIL=$((FAIL + 1)); }
warn()  { echo -e "  ${YELLOW}[WARN]${NC} $1"; WARN=$((WARN + 1)); }

echo "========================================="
echo "Plugin Validation Suite"
echo "AbyssDB Agent"
echo "========================================="
echo ""

# ---------------------------------------------------------------------------
# 1. STRUCTURE CHECKS
# ---------------------------------------------------------------------------
echo "--- 1. Structure Checks ---"

# Plugin manifest
if [ -f ".claude-plugin/plugin.json" ]; then
  pass "plugin.json exists"
else
  fail "plugin.json missing"
fi

# Agent
if [ -f "agents/abyssdb.md" ]; then
  pass "Agent definition exists"
else
  fail "Agent definition missing"
fi

# Commands
for cmd in abyssdb-probe abyssdb-audit; do
  if [ -f "commands/${cmd}.md" ]; then
    pass "Command /${cmd} exists"
  else
    fail "Command /${cmd} missing"
  fi
done

# Skills (expect 9)
SKILL_COUNT=$(find skills -name "SKILL.md" -type f | wc -l)
if [ "$SKILL_COUNT" -eq 9 ]; then
  pass "Skills count: 9/9"
else
  fail "Skills count: ${SKILL_COUNT}/9"
fi

EXPECTED_SKILLS=(
  "database-target-parser"
  "database-connection-validator"
  "database-enumerator"
  "database-sensitivity-analyzer"
  "database-dump-manager"
  "filesystem-target-manager"
  "output-format-enforcer"
  "session-state-manager"
  "agent-integrity-audit"
)

for skill in "${EXPECTED_SKILLS[@]}"; do
  if [ -f "skills/${skill}/SKILL.md" ]; then
    pass "Skill: ${skill}"
  else
    fail "Skill missing: ${skill}"
  fi
done

# Resources
for res in \
  "resources/tools/database_tools.md" \
  "resources/templates/output_formats.md" \
  "resources/workflows/database_audit_workflow.md"; do
  if [ -f "$res" ]; then
    pass "Resource: ${res}"
  else
    fail "Resource missing: ${res}"
  fi
done

# Documentation
for doc in README.md LICENSE SECURITY.md; do
  if [ -f "$doc" ]; then
    pass "Document: ${doc}"
  else
    fail "Document missing: ${doc}"
  fi
done

for doc in docs/architecture.md docs/installation.md docs/usage.md; do
  if [ -f "$doc" ]; then
    pass "Document: ${doc}"
  else
    fail "Document missing: ${doc}"
  fi
done

echo ""

# ---------------------------------------------------------------------------
# 2. MANIFEST VALIDATION
# ---------------------------------------------------------------------------
echo "--- 2. Manifest Validation ---"

# Check manifest references only existing files
if [ -f ".claude-plugin/plugin.json" ]; then
  # Check agents (manifest entries may be files or directories)
  for agent in $(python3 -c "import json,sys; data=json.load(open('.claude-plugin/plugin.json')); [print(a) for a in data.get('agents',[])]" 2>/dev/null); do
    if [ -f "$agent" ] || [ -d "$agent" ]; then
      pass "Manifest agent exists: ${agent}"
    else
      fail "Manifest agent missing: ${agent}"
    fi
  done

  # Check commands
  for cmd in $(python3 -c "import json,sys; data=json.load(open('.claude-plugin/plugin.json')); [print(c) for c in data.get('commands',[])]" 2>/dev/null); do
    if [ -f "$cmd" ] || [ -d "$cmd" ]; then
      pass "Manifest command exists: ${cmd}"
    else
      fail "Manifest command missing: ${cmd}"
    fi
  done

  # Check skills
  for skill in $(python3 -c "import json,sys; data=json.load(open('.claude-plugin/plugin.json')); [print(s) for s in data.get('skills',[])]" 2>/dev/null); do
    if [ -f "$skill" ] || [ -d "$skill" ]; then
      pass "Manifest skill exists: ${skill}"
    else
      fail "Manifest skill missing: ${skill}"
    fi
  done

  # Check resources
  for res in $(python3 -c "import json,sys; data=json.load(open('.claude-plugin/plugin.json')); [print(r) for r in data.get('resources',[])]" 2>/dev/null); do
    if [ -f "$res" ]; then
      pass "Manifest resource exists: ${res}"
    else
      fail "Manifest resource missing: ${res}"
    fi
  done
else
  fail "Cannot validate manifest — plugin.json missing"
fi

echo ""

# ---------------------------------------------------------------------------
# 3. PATH REFERENCE CHECKS
# ---------------------------------------------------------------------------
echo "--- 3. Path Reference Checks ---"

# Search for stale .claude/ references in plugin files (not in .claude/ dir itself)
STALE_REFS=$(grep -rn "\.claude/" agents/ commands/ skills/ resources/ README.md docs/ .claude-plugin/ 2>/dev/null | grep -v ".git" | grep -v "plugins/" | grep -v "~/.claude" || true)

if [ -z "$STALE_REFS" ]; then
  pass "No stale .claude/ references in plugin files"
else
  # Allow references to user's ~/.claude directory (installation paths)
  INSTALL_REFS=$(echo "$STALE_REFS" | grep "~/.claude" || true)
  BAD_REFS=$(echo "$STALE_REFS" | grep -v "~/.claude" || true)

  if [ -n "$BAD_REFS" ]; then
    while IFS= read -r line; do
      fail "Stale .claude/ reference: $line"
    done <<< "$BAD_REFS"
  else
    pass "No stale .claude/ references in plugin files"
  fi
  if [ -n "$INSTALL_REFS" ]; then
    warn "~/.claude install paths found (acceptable in docs): $(echo "$INSTALL_REFS" | wc -l) occurrences"
  fi
fi

echo ""

# ---------------------------------------------------------------------------
# 4. CONTENT VALIDATION
# ---------------------------------------------------------------------------
echo "--- 4. Content Validation ---"

# Template count
TEMPLATE_COUNT=$(grep -c "^## Template [0-9]" resources/templates/output_formats.md 2>/dev/null || echo 0)
if [ "$TEMPLATE_COUNT" -ge 22 ]; then
  pass "Templates: ${TEMPLATE_COUNT} (expected >= 22)"
else
  fail "Templates: ${TEMPLATE_COUNT} (expected >= 22)"
fi

# State variables (check agent definition mentions all 8)
STATE_VARS=("current_target" "connection_information" "database_type" "enumeration_results" "sensitivity_inventory" "dumped_summary" "previous_targets" "workflow_state")
for var in "${STATE_VARS[@]}"; do
  if grep -q "$var" agents/abyssdb.md; then
    pass "State variable: ${var}"
  else
    fail "State variable missing in agent: ${var}"
  fi
done

# Forbidden alternatives section
if grep -q "Forbidden Alternatives" resources/tools/database_tools.md; then
  pass "Forbidden Alternatives section exists"
else
  fail "Forbidden Alternatives section missing"
fi

# ORM prohibition
if grep -q "ORM" agents/abyssdb.md; then
  pass "ORM prohibition in agent definition"
else
  fail "ORM prohibition missing in agent definition"
fi

# Confirmation gates
for gate in "Gate 1" "Gate 2" "Gate 3"; do
  if grep -q "$gate" agents/abyssdb.md; then
    pass "Confirmation ${gate} defined"
  else
    fail "Confirmation ${gate} missing"
  fi
done

# Exact row count enforcement
if grep -q "SELECT COUNT(\*)" resources/tools/database_tools.md; then
  pass "Exact row count (SELECT COUNT(*)) enforced"
else
  fail "Exact row count rule missing"
fi

# 10s timeout enforcement
if grep -q "timeout 10" resources/tools/database_tools.md; then
  pass "10s timeout enforced"
else
  fail "10s timeout missing"
fi

echo ""

# ---------------------------------------------------------------------------
# 5. SKILL FRONTMATTER VALIDATION
# ---------------------------------------------------------------------------
echo "--- 5. Skill Frontmatter Validation ---"

for skill in "${EXPECTED_SKILLS[@]}"; do
  SKILL_FILE="skills/${skill}/SKILL.md"
  if [ -f "$SKILL_FILE" ]; then
    if head -1 "$SKILL_FILE" | grep -q "^---$"; then
      # Check for name field
      if grep -q "name:" "$SKILL_FILE"; then
        pass "Skill ${skill}: frontmatter valid"
      else
        fail "Skill ${skill}: missing 'name:' in frontmatter"
      fi
    else
      fail "Skill ${skill}: no YAML frontmatter"
    fi
  fi
done

echo ""

# ---------------------------------------------------------------------------
# 6. COMMAND FRONTMATTER VALIDATION
# ---------------------------------------------------------------------------
echo "--- 6. Command Frontmatter Validation ---"

for cmd in abyssdb-probe abyssdb-audit; do
  CMD_FILE="commands/${cmd}.md"
  if [ -f "$CMD_FILE" ]; then
    if head -1 "$CMD_FILE" | grep -q "^---$"; then
      pass "Command ${cmd}: frontmatter valid"
    else
      fail "Command ${cmd}: no YAML frontmatter"
    fi
  fi
done

echo ""

# ---------------------------------------------------------------------------
# 7. AGENT FRONTMATTER VALIDATION
# ---------------------------------------------------------------------------
echo "--- 7. Agent Validation ---"

if head -1 agents/abyssdb.md | grep -q "^---$"; then
  pass "Agent: frontmatter valid"
else
  fail "Agent: no YAML frontmatter"
fi

# Check agent has Database Prober Mode
if grep -q "Database Prober Mode" agents/abyssdb.md; then
  pass "Agent: Database Prober Mode defined"
else
  fail "Agent: Database Prober Mode missing"
fi

echo ""

# ---------------------------------------------------------------------------
# SUMMARY
# ---------------------------------------------------------------------------
echo "========================================="
TOTAL=$((PASS + FAIL + WARN))
echo "Results: ${PASS} passed, ${FAIL} failed, ${WARN} warnings (${TOTAL} total checks)"
echo "========================================="

if [ "$FAIL" -gt 0 ]; then
  echo ""
  echo -e "${RED}VALIDATION FAILED — ${FAIL} issue(s) found${NC}"
  exit 1
else
  echo ""
  echo -e "${GREEN}VALIDATION PASSED — All checks passed${NC}"
  exit 0
fi
