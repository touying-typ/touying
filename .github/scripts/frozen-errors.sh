#!/bin/sh
# Compiles every deck of tests/features/frozen/errors and checks that it fails with
# the message it names. Tytanic cannot run a test that has to fail, so CI runs this
# script, the decks are not tests of the suite:
#   sh .github/scripts/frozen-errors.sh
# Run from the root of the repository.
status=0
check() {
  deck=$1
  message=$2
  output=$(typst compile --root . "tests/features/frozen/errors/$deck" /dev/null --format pdf 2>&1)
  code=$?
  if [ "$code" -eq 0 ]; then
    echo "FAIL $deck: compiled, but must be an error"
    status=1
  elif ! printf '%s' "$output" | grep -q "$message"; then
    echo "FAIL $deck: failed with another message:"
    printf '%s\n' "$output" | head -5
    status=1
  else
    echo "ok   $deck"
  fi
}
check notify-plain-content.typ "has no .context. so nothing is hidden from touying"
check notify-closure-and-mirror.typ "takes a closure, or content and a .mirror:. closure"
check frozen-item-not-counter.typ "take Typst counters and states"
check note-changes-counter.typ "may not change frozen counters or states, but one changes counter(.c.)"
check note-changes-default-counter.typ "but one changes counter(footnote)"
check note-announces-update.typ "may not use touying-notify-contextual-update"
check recall-subslide-of-static-label.typ "refers to content with no subslide dimension"
check recall-subslide-out-of-range.typ "has no subslide 9"
check recall-of-later-content.typ "comes after this recall"
check recall-of-later-subslide.typ "comes after this recall"
exit $status
