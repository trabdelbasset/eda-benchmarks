#!/usr/bin/env bash
# Copyright (c) 2026 ETH Zurich and University of Bologna.
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

common_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
package_root=$(cd -- "$common_dir/.." && pwd)

: "${BENCH_DESIGN:?BENCH_DESIGN is required}"
: "${BENCH_TECH:?BENCH_TECH is required}"
: "${BENCH_TOP:?BENCH_TOP is required}"

ECC_PRESET=${ECC_PRESET:-syn_sta}
ECC_WORKSPACE=${ECC_WORKSPACE:-$ECC_PRESET}
ECC_OVERWRITE=${ECC_OVERWRITE:-0}
[[ $ECC_OVERWRITE == 0 || $ECC_OVERWRITE == 1 ]] || {
  printf 'ECC_OVERWRITE must be 0 or 1\n' >&2
  exit 2
}

ECC_RESUME=${ECC_RESUME:-0}
[[ $ECC_RESUME == 0 || $ECC_RESUME == 1 ]] || {
  printf 'ECC_RESUME must be 0 or 1\n' >&2
  exit 2
}

threads=${ECC_THREADS:-${BENCH_INTRA_THREADS:-}}
[[ -z $threads || $threads =~ ^[1-9][0-9]*$ ]] || {
  printf 'ECC_THREADS must be a positive integer: %s\n' "$threads" >&2
  exit 2
}
if [[ -n $threads ]]; then
  export ECC_THREADS=$threads
fi

ECC_FROM=${ECC_FROM:-}
ECC_TO=${ECC_TO:-}
ECC_ONLY=${ECC_ONLY:-}
ECC_SET=${ECC_SET:-}

reusing_workspace=0
if [[ $ECC_RESUME == 1 || -n $ECC_FROM || -n $ECC_TO || -n $ECC_ONLY ]]; then
  reusing_workspace=1
fi
if [[ $ECC_OVERWRITE == 1 && $reusing_workspace == 1 ]]; then
  printf 'ECC_OVERWRITE=1 cannot be combined with ECC_RESUME, ECC_FROM, ECC_TO, or ECC_ONLY\n' >&2
  exit 2
fi

family=${BENCH_DESIGN%%.*}
variant=${BENCH_DESIGN#*.}
variant_dir=$package_root/$family/variants/$variant
sdc_template=$variant_dir/$BENCH_TECH/ecc.sdc
ecc_root=$variant_dir/$BENCH_TECH/ecc
project_dir=$ecc_root/project
results_dir=$variant_dir/$BENCH_TECH/results/ecc
report_dir=$variant_dir/$BENCH_TECH/reports/ecc
logs_dir=$variant_dir/$BENCH_TECH/logs
log_file=$logs_dir/ecc.log

[[ -f $variant_dir/filelist.f ]] || {
  printf 'missing variant file list: %s\n' "$variant_dir/filelist.f" >&2
  exit 1
}
[[ -f $sdc_template ]] || {
  printf 'missing variant ECC SDC template: %s\n' "$sdc_template" >&2
  exit 1
}

if command -v -- "${ECC_COMMAND:-ecc}" >/dev/null 2>&1; then
  ecc_command=("${ECC_COMMAND:-ecc}")
else
  read -r -a ecc_command <<<"${ECC_COMMAND:-ecc}"
fi
ecc_executable=$(command -v -- "${ecc_command[0]}") || {
  printf 'ECC launcher not found: %s\n' "${ecc_command[0]}" >&2
  exit 127
}
# Preserve wrapper symlink names; some launchers dispatch using their basename.
if [[ $ecc_executable != /* ]]; then
  ecc_executable=$PWD/$ecc_executable
fi
ecc_command[0]=$ecc_executable

if [[ -n ${ECC_PDK_ROOT:-} ]]; then
  [[ -d $ECC_PDK_ROOT ]] || {
    printf 'ECC_PDK_ROOT directory not found: %s\n' "$ECC_PDK_ROOT" >&2
    exit 1
  }
  pdk_root=$(realpath -e -- "$ECC_PDK_ROOT")
elif [[ -d $package_root/technologies/$BENCH_TECH/technology ]]; then
  pdk_root=$(realpath -e -- "$package_root/technologies/$BENCH_TECH/technology")
else
  printf 'Missing ICS55 PDK: link technologies/%s/technology or set ECC_PDK_ROOT=/path/to/icsprout55-pdk\n' \
    "$BENCH_TECH" >&2
  exit 1
fi
export ECC_PDK_ROOT=$pdk_root

# Expand relative filelist entries to canonical absolute paths so ECC's workspace
# freezing neither collides on +incdir+ basenames nor escapes origin/ via ../../.
write_abs_filelist() {
  local src_filelist=$1 dst_filelist=$2 line trimmed path abs_path
  : > "$dst_filelist"
  while IFS= read -r line || [[ -n $line ]]; do
    trimmed=${line#"${line%%[![:space:]]*}"}
    trimmed=${trimmed%"${trimmed##*[![:space:]]}"}
    if [[ -z $trimmed || $trimmed == \#* || $trimmed == //* || $trimmed == +define+* || $trimmed == -* ]]; then
      printf '%s\n' "$line" >> "$dst_filelist"
    elif [[ $trimmed == +incdir+* ]]; then
      path=${trimmed#+incdir+}
      if [[ $path == /* ]]; then
        abs_path=$(realpath -e -- "$path")
      else
        abs_path=$(realpath -e -- "$variant_dir/$path")
      fi
      printf '+incdir+%s\n' "$abs_path" >> "$dst_filelist"
    else
      if [[ $trimmed == /* ]]; then
        abs_path=$(realpath -e -- "$trimmed")
      else
        abs_path=$(realpath -e -- "$variant_dir/$trimmed")
      fi
      printf '%s\n' "$abs_path" >> "$dst_filelist"
    fi
  done < "$src_filelist"
}

ws_dir=$project_dir/$ECC_WORKSPACE
if [[ $reusing_workspace == 1 && ! -d $ws_dir ]]; then
  printf 'ECC workspace does not exist to resume/step from: %s\n' "$ws_dir" >&2
  exit 1
fi
if [[ $reusing_workspace == 0 && $ECC_OVERWRITE == 0 && -d $ws_dir ]]; then
  printf 'ECC workspace already exists: %s (set ECC_OVERWRITE=1 to replace or ECC_RESUME=1 to continue)\n' \
    "$ws_dir" >&2
  exit 1
fi

"$common_dir/backup.sh" "$results_dir" "$report_dir" "$log_file"
mkdir -p "$results_dir" "$report_dir" "$logs_dir"

if [[ ! -f $project_dir/ecc.toml ]]; then
  mkdir -p "$ecc_root"
  (cd -- "$ecc_root" && "${ecc_command[@]}" init project --design-name "$BENCH_TOP" --plain)
  (cd -- "$project_dir" && "${ecc_command[@]}" pdk set-root "$pdk_root" --plain)
  write_abs_filelist "$variant_dir/filelist.f" "$project_dir/filelist.abs.f"
  (cd -- "$project_dir" && "${ecc_command[@]}" project add design.rtl "$project_dir/filelist.abs.f" --plain)
else
  write_abs_filelist "$variant_dir/filelist.f" "$project_dir/filelist.abs.f"
  if [[ $reusing_workspace == 0 ]]; then
    (cd -- "$project_dir" && "${ecc_command[@]}" pdk set-root "$pdk_root" --plain >/dev/null)
  fi
fi

if [[ $reusing_workspace == 0 ]]; then
  cp "$sdc_template" "$project_dir/timing_constraints_template.tcl"
fi

run_args=(--workspace "$ECC_WORKSPACE" --plain)
if [[ $reusing_workspace == 0 && -n $ECC_PRESET ]]; then
  run_args+=(--preset "$ECC_PRESET")
fi
if [[ $ECC_OVERWRITE == 1 ]]; then
  run_args+=(--overwrite)
fi
if [[ $ECC_RESUME == 1 ]]; then
  run_args+=(--resume)
fi
if [[ -n $ECC_FROM ]]; then
  run_args+=(--from "$ECC_FROM")
fi
if [[ -n $ECC_TO ]]; then
  run_args+=(--to "$ECC_TO")
fi
if [[ -n $ECC_ONLY ]]; then
  run_args+=(--only "$ECC_ONLY")
fi
if [[ -n $ECC_SET ]]; then
  read -r -a set_items <<<"$ECC_SET"
  for item in "${set_items[@]}"; do
    run_args+=(--set "$item")
  done
fi

set +e
(cd -- "$project_dir" && "${ecc_command[@]}" run "${run_args[@]}") 2>&1 | tee "$log_file"
run_status=${PIPESTATUS[0]}
set -e

# Collect available reports and outputs even if a late backend step failed.
if [[ -d $ws_dir ]]; then
  for rpt_kind in summary qor checklist; do
    (cd -- "$project_dir" && "${ecc_command[@]}" report "$rpt_kind" \
      --workspace "$ECC_WORKSPACE" --output "$report_dir/$rpt_kind.txt" --plain) >/dev/null 2>&1 || true
  done

  shopt -s nullglob
  for f in "$ws_dir"/signoff/*.txt; do
    cp -f "$f" "$report_dir/"
  done
  for flow_json in "$ws_dir/home/flow.json" "$ws_dir/flow.json"; do
    if [[ -f $flow_json ]]; then
      cp -f "$flow_json" "$report_dir/flow.json"
      break
    fi
  done
  for f in "$ws_dir"/01_synthesis_yosys/output/*.v "$ws_dir"/01_synthesis_yosys/output/*.v.gz; do
    cp -f "$f" "$results_dir/"
  done
  gds_files=(
    "$ws_dir"/21_harden_ecc/output/*.gds
    "$ws_dir"/21_harden_ecc/output/*.gds.gz
    "$ws_dir"/*gds*/output/*.gds
    "$ws_dir"/*gds*/output/*.gds.gz
    "$ws_dir"/signoff/*.gds
    "$ws_dir"/signoff/*.gds.gz
  )
  if (( ${#gds_files[@]} == 0 )); then
    gds_files=("$ws_dir"/12_filler_ecc/output/*.gds "$ws_dir"/12_filler_ecc/output/*.gds.gz)
  fi
  for f in "${gds_files[@]}"; do
    cp -f "$f" "$results_dir/"
  done
  shopt -u nullglob
fi

exit "$run_status"
