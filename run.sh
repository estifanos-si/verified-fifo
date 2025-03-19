#!/bin/sh
set -eu
if [ "$#" -ne 1 ]; then
    echo "Usage: ./run.sh {bmc-bug|bmc|cover|pdr}" >&2
    exit 1
fi
cd "$(dirname "$0")"
if command -v sby >/dev/null 2>&1; then
    exec sby -f fifo.sby "$1"
fi
if command -v yowasp-sby >/dev/null 2>&1; then
    exec yowasp-sby --yosys yowasp-yosys --smtbmc yowasp-yosys-smtbmc \
        --witness yowasp-yosys-witness -f fifo.sby "$1"
fi
echo "Install SymbiYosys and Z3 using the setup in README.md." >&2
exit 1
