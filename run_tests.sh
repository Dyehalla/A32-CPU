#!/usr/bin/env bash
set -euo pipefail

build_root=$(mktemp -d /tmp/verilog-tests-XXXXXX)
trap 'rm -rf "$build_root"' EXIT

for tb_file in tb/tb*.sv; do
    top=$(basename "$tb_file" .sv)
    obj_dir="$build_root/$top"
    verilator --binary --timing -Wno-fatal \
        --top-module "$top" \
        --Mdir "$obj_dir" \
        *.v unused/*.v "$tb_file" >/dev/null
    "$obj_dir/V$top"
done
