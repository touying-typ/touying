#!/bin/sh
# Compiles the deck of tests/features/breakable-environment and checks which pages
# the overflow detection reports, and that the document converges. Tytanic cannot
# assert warnings, so CI runs this script, the deck is not a test of the suite:
#   sh .github/scripts/breakable-overflow.sh
# Run from the root of the repository.
status=0
output=$(typst compile --root . tests/features/breakable-environment/deck.typ /dev/null --format pdf 2>&1)
expect() {
  page=$1
  if printf '%s' "$output" | grep -q "detecting slide content overflow at page $page "; then
    echo "ok   page $page is reported"
  else
    echo "FAIL page $page is not reported"
    status=1
  fi
}
reject() {
  page=$1
  if printf '%s' "$output" | grep -q "detecting slide content overflow at page $page "; then
    echo "FAIL page $page is reported, but fits"
    status=1
  else
    echo "ok   page $page is not reported"
  fi
}
expect 1
reject 2
reject 3
expect 4
expect 5
if printf '%s' "$output" | grep -q "did not converge\|did not stabilize"; then
  echo "FAIL the document does not converge"
  status=1
else
  echo "ok   converges"
fi
exit $status
