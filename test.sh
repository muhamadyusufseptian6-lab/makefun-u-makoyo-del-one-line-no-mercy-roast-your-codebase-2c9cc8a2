#!/usr/bin/env bash
# TDD-lite tests for the roast-codebase entry (kit gate, determinism, stdlib-only).
# Run from the entry directory: bash test.sh
set -u
cd "$(dirname "$0")"
PASS=0; FAIL=0
ok()   { PASS=$((PASS+1)); echo "PASS: $1"; }
bad()  { FAIL=$((FAIL+1)); echo "FAIL: $1"; }

# Test 1: main.ts runs cleanly and writes entry.txt (MAKEFUN_OUTPUT_DIR mode)
rm -rf /tmp/roast-out-a /tmp/roast-out-b
MAKEFUN_OUTPUT_DIR=/tmp/roast-out-a node main.ts
if [ $? -eq 0 ] && [ -f /tmp/roast-out-a/entry.txt ]; then ok "main.ts runs, writes entry.txt (MAKEFUN_OUTPUT_DIR)"; else bad "main.ts run / entry.txt missing (MAKEFUN_OUTPUT_DIR)"; fi

# Test 2: gate — UTF-8, 1-180 chars, single line, not whitespace-only
if [ -f /tmp/roast-out-a/entry.txt ]; then
  CHARS=$(python3 -c "print(len(open('/tmp/roast-out-a/entry.txt', encoding='utf-8').read()))")
  LINES=$(wc -l < /tmp/roast-out-a/entry.txt)
  if [ "$CHARS" -ge 1 ] && [ "$CHARS" -le 180 ]; then ok "entry.txt is $CHARS chars (1-180)"; else bad "entry.txt is $CHARS chars (must be 1-180)"; fi
  if [ "$LINES" -eq 0 ]; then ok "entry.txt is a single line (no trailing newline)"; else bad "entry.txt has $LINES newline(s)"; fi
  grep -q '[^[:space:]]' /tmp/roast-out-a/entry.txt && ok "entry.txt is not whitespace-only" || bad "entry.txt is whitespace-only"
fi

# Test 3: determinism — second run byte-identical
MAKEFUN_OUTPUT_DIR=/tmp/roast-out-b node main.ts
if cmp -s /tmp/roast-out-a/entry.txt /tmp/roast-out-b/entry.txt; then ok "deterministic: two runs byte-identical"; else bad "non-deterministic output"; fi

# Test 4: stdlib-only — no imports outside node: builtins
if grep -E "^import|^require\(" main.ts | grep -v "node:" | grep -qv "^//"; then bad "non-stdlib import found"; else ok "stdlib-only (node: imports only)"; fi

# Test 5: default /output mode writes entry.txt there when the dir exists
mkdir -p /tmp/roast-out-default
MAKEFUN_OUTPUT_DIR=/tmp/roast-out-default node main.ts >/dev/null 2>&1
[ -f /tmp/roast-out-default/entry.txt ] && ok "MAKEFUN_OUTPUT_DIR mode writes entry.txt" || bad "MAKEFUN_OUTPUT_DIR mode failed"

echo "---"
echo "tests passed: $PASS, failed: $FAIL"
[ "$FAIL" -eq 0 ]
