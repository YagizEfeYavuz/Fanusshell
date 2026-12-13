#!/usr/bin/env bash
# Tüm testler: tests/run.sh   ·   tek test: tests/run.sh night
set -uo pipefail
cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")" || exit 1
pass=0 failed=0 skipped=0
for f in test_${1:-*}.sh; do
    echo "== ${f#test_}"
    bash "$f"
    case $? in
        0) pass=$((pass + 1)) ;;
        77) skipped=$((skipped + 1)) ;;
        *)
            echo "    KALDI: ${f#test_}"
            failed=$((failed + 1))
            ;;
    esac
done
echo
echo "geçen: $pass  kalan: $failed  atlanan: $skipped"
((failed == 0))
