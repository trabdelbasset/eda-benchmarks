# ICS55 & ECC Flow Guide

This directory adds **ICsprout 55 nm (`ics55`)** technology support for standalone Yosys synthesis (`make yosys TECH=ics55`) and **ECC** synthesis / RTL-to-GDS execution (`make ecc`) across all 23 PULP benchmark targets.

## Prerequisites & Setup

1. **ICS55 PDK** (`ics55-v2` recommended; `ics55-v1` also supported for standalone Yosys):

   Link the PDK at the standard technology path:

   ```sh
   ln -s /path/to/icsprout55-pdk technologies/ics55/technology
   ```

   Alternatively, pass `ECC_PDK_ROOT=/path/to/icsprout55-pdk` on the command line or in the environment.

2. **ECC Toolchain** (required for `make ecc`):

   Use an official ECC release bundle together with its matching locked dependencies (`oss-cad-suite` with Yosys+slang, `ecc-sizer`, and `kepler-formal`), with tool roots/binaries available via `CHIPCOMPILER_OSS_CAD_DIR`, `CHIPCOMPILER_ECC_SIZER_ROOT`, `CHIPCOMPILER_KEPLER_FORMAL_ROOT`, and `PATH`.

## Quickstart

### Standalone Yosys on `ics55`

```sh
make yosys DESIGN=ibex.minimal TECH=ics55 CHECK=1
```

Optional environment variables:
- `ICS55_CORNER`: `tt` (nominal 1.2 V 25 °C, default) or `ss` (slow 1.08 V 125 °C).
- `ICS55_VTS`: space-separated VT list (`SVT`, `LVT`, `HVT` for `ics55-v2`, default `SVT`; `H7CR`, `H7CL`, `H7CH` for `ics55-v1`, default `H7CR`). Base `SVT`/`H7CR` is always included for latch mapping.

### ECC Flow (`make ecc`)

Run synthesis (`syn_sta` preset, default):

```sh
make ecc DESIGN=spi_host.default ECC_COMMAND=/path/to/ecc ECC_THREADS=8
```

Run full RTL-to-GDS (`rtl2gds` preset):

```sh
make ecc DESIGN=spi_host.default ECC_PRESET=rtl2gds ECC_COMMAND=/path/to/ecc ECC_THREADS=8
```

| Variable | Default | Purpose |
| --- | --- | --- |
| `ECC_COMMAND` | `ecc` | Path or command name for the `ecc` launcher |
| `ECC_PRESET` | `syn_sta` | ECC flow preset (`syn_sta` or `rtl2gds`) |
| `ECC_WORKSPACE` | `$(ECC_PRESET)` | Workspace name under `<variant>/ics55/ecc/project/` |
| `ECC_PDK_ROOT` | `technologies/ics55/technology` | Override path to `icsprout55-pdk` |
| `ECC_THREADS` | `$(INTRA_THREADS)` | Sets `ECC_THREADS` for ECC subprocesses |
| `ECC_OVERWRITE` | `0` | Set `1` to overwrite an existing workspace |
| `ECC_RESUME` | `0` | Set `1` to resume an existing workspace |
| `ECC_FROM` / `ECC_TO` / `ECC_ONLY` | empty | Bounded step re-run selectors on an existing workspace |
| `ECC_SET` | empty | Space-separated `key=value` overrides passed as `--set` |

Outputs are written under `<design>/variants/<variant>/ics55/`:
- `ecc/project/` — generated ECC project, `filelist.abs.f`, and workspaces
- `results/ecc/` — synthesized netlists and final GDS (when generated)
- `reports/ecc/` — `summary.txt`, `qor.txt`, `checklist.txt`, `flow.json`, and `signoff/*.txt`
- `logs/ecc.log` — console log (previous outputs/logs are backed up with timestamps)

## Current Benchmark Status

Evaluated with the locked official CI stack (`ecc@1d51506ae7`, `ics55-v2`, `oss-cad-suite 2026-10-14` / Yosys `0.70+16`, `ecc-sizer@2a5daeb`, `kepler-formal 0.5.0`):

| Category | Targets | Status & Key Observations |
| --- | --- | --- |
| **Full `rtl2gds` signoff PASS** | `spi_host.default` | 21/21 steps PASS (`+4.78 ns` setup, `+0.033 ns` hold, `66 MHz`, 0 DRC/LVS/EM, LEC `IDENTICAL`, QoR `83.1/100`) |
| **Reaches `harden` (20/21 steps)** | `serial_link.default` | 0 DRC/LVS/EM, LEC `IDENTICAL`; per-domain `ics55/ecc.sdc` closes setup (`+5.43 ns`, `69 MHz`), residual `-28 ps` `MIN_m40` hold on 4 CDC sync paths blocks `harden` |
| **Passes `syn_sta`, fails placement** | `cvfpu.fp32_fma`, `cv32e40p.default` | Clean synthesis; crashes in `06_placement_dreamplace` (see limitations below) |
| **Blocked in ECC synthesis (Slang)** | `ibex.minimal`, `ibex.full`, `cvfpu.full`, `cheshire.default`, `ara.default`, `redmule.default` | Fail `read_slang` inside ECC; **use `make yosys TECH=ics55`** for standalone synthesis of these targets |
| **Scaling / timeout / memory limits** | `cva6.default`, `ita.default`, `opope.default`, `mempool.*`, `nvdla.top`, `pulp_c910.default`, `snitch_cluster.*`, `spatz.default` | `>= 200k` designs time out in flat ECC Yosys/ABC synthesis; `10M–100M` designs (`mempool.mempool`, `mempool.terapool`, `snitch_cluster.occamy`) require hierarchical flows and >32–57 GiB RAM |

## Current Limitations

- **Slang flags inside ECC**: ECC's `yosys_synthesis.tcl` passes deprecated `--compat-mode` instead of `--compat=vcs` and does not forward variant `yosys-slang.args` (`--ignore-assertions`, `--unroll-limit=100000`). Targets relying on those flags fail in `make ecc` and should be synthesized with `make yosys TECH=ics55`.
- **Filelist import & workspace escape workaround**: `ecc rtl import --filelist` fails (`rtl_target_collision`) on multi-dependency PULP benchmarks with duplicate `+incdir+` basenames (`include/`, `rtl/`), and passing relative `filelist.f` paths triggers a `filelist_copy.py` `../../` escape into `<project>/`. `common/ecc.sh` generates `filelist.abs.f` with canonical paths to keep frozen sources inside the workspace.
- **DreamPlace sparse timing crashes**: `cvfpu.fp32_fma` fails at placement on direct port-to-port feedthrough (`assign aux_o = aux_i;`), and `cv32e40p.default` fails on inferred latch+AND clock-gating checks (compounded by `ICG*` in the `ics55` `dont_use` list).
- **SDC restrictions**: ECC requires its 5-field TOML wrapper (`ics55/ecc.sdc`), rejects standard Tcl `.sdc` files and portless virtual clocks (`cvfpu.fp32_fma` binds `clk_i` as a placeholder), lacks end-to-end `generated_clocks` support in `iSTA` (`spi_host.default` omits `cio_sck_o`), and auto-applies `VCLK_*` delays to all inputs on multi-clock designs unless overridden in `io_constraints` + `clock_groups`.
- **Scaling & memory overhead**: Flat ECC synthesis (`DELAY 4` ABC) times out on `>= 200k` targets; full `rtl2gds` peaks at ~`10.5 GiB` RSS even on `20k` `spi_host.default`. Hierarchical multi-stage Yosys synthesis (`mempool.mempool`, `mempool.terapool`, `snitch_cluster.occamy`) is available via `make yosys TECH=ics55`, not in `make ecc`.
- **Packaging & reporting quirks**: Prefer the official PyInstaller release bundle over source `uv sync` editable installs (which hit `No module named 'cpp_to_py'` without `ECC_XPLACE_ROOT` staging). In generated reports, CTS clock wirelength is inflated 1000x (DBU labeled `um`), `Comb. Cells` double-counts sequential instances in summary tables, `ics55-v2` `antenna_check` evaluates 0 signal nets, and `Power Quality (Q_P)` reports `UNKNOWN`.
