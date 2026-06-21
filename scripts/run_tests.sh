#!/usr/bin/env bash
# run_tests.sh - Compile and test all Mini-C programs
# AI Tool used: Claude (Anthropic)

set -e

COMPILER="./minic"
TESTS_DIR="tests"
PASS=0
FAIL=0

RED='\033[0;31m'
GRN='\033[0;32m'
YEL='\033[1;33m'
NC='\033[0m'

echo "=================================================="
echo "  Mini-C Compiler Test Suite"
echo "=================================================="

run_test() {
    local src="$1"
    local bin="$2"
    local args="$3"
    local expected="$4"

    printf "%-30s" "  $src $args"

    # Compile
    if ! $COMPILER "$src" -o "$bin" 2>/dev/null; then
        echo -e "${RED}COMPILE FAIL${NC}"
        FAIL=$((FAIL+1))
        return
    fi

    # Run
    actual=$("$bin" $args 2>&1)

    if [ "$actual" = "$expected" ]; then
        echo -e "${GRN}PASS${NC}  (got: $actual)"
        PASS=$((PASS+1))
    else
        echo -e "${RED}FAIL${NC}  (expected: '$expected', got: '$actual')"
        FAIL=$((FAIL+1))
    fi
}

echo ""
echo "── factor ──────────────────────────────────────"
run_test "$TESTS_DIR/factor.c"   "$TESTS_DIR/factor"   "84"   "2 2 3 7"
run_test "$TESTS_DIR/factor.c"   "$TESTS_DIR/factor"   "100"  "2 2 5 5"
run_test "$TESTS_DIR/factor.c"   "$TESTS_DIR/factor"   "13"   "13"
run_test "$TESTS_DIR/factor.c"   "$TESTS_DIR/factor"   "1"    "1"

echo ""
echo "── isprime ─────────────────────────────────────"
run_test "$TESTS_DIR/isprime.c"  "$TESTS_DIR/isprime"  "17"   "true"
run_test "$TESTS_DIR/isprime.c"  "$TESTS_DIR/isprime"  "1"    "false"
run_test "$TESTS_DIR/isprime.c"  "$TESTS_DIR/isprime"  "2"    "true"
run_test "$TESTS_DIR/isprime.c"  "$TESTS_DIR/isprime"  "100"  "false"

echo ""
echo "── fibonacci ───────────────────────────────────"
run_test "$TESTS_DIR/fibonacci.c" "$TESTS_DIR/fibonacci" "1"  "1"
run_test "$TESTS_DIR/fibonacci.c" "$TESTS_DIR/fibonacci" "5"  "5"
run_test "$TESTS_DIR/fibonacci.c" "$TESTS_DIR/fibonacci" "10" "55"
run_test "$TESTS_DIR/fibonacci.c" "$TESTS_DIR/fibonacci" "20" "6765"

echo ""
echo "── pidigits ────────────────────────────────────"
run_test "$TESTS_DIR/pidigits.c" "$TESTS_DIR/pidigits" "5"  "31415"
run_test "$TESTS_DIR/pidigits.c" "$TESTS_DIR/pidigits" "10" "3141592653"

echo ""
echo "=================================================="
echo -e "  Results: ${GRN}$PASS passed${NC} / ${RED}$FAIL failed${NC}"
echo "=================================================="

# Cleanup
rm -f "$TESTS_DIR"/factor "$TESTS_DIR"/isprime \
      "$TESTS_DIR"/fibonacci "$TESTS_DIR"/pidigits

exit $FAIL
