<!--
Copyright 2026, Eclipse Foundation
SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
-->

# RTL lint

Verilator lint of the DUT (`fpu_wrap` and everything below it) in the verified
`cv64a60ax` configuration.

| File | Content |
| --- | --- |
| `lint_top.sv` | Wrapper that instantiates `fpu_wrap` with the same `CVA6Cfg` and port types as the testbench, without UVM. |
| `dut.f` | Design-only subset of the Bender file list. `<name>` stands for the Bender checkout of that dependency, `<cvfpu-uvm>` for this repository root. |

`fpu_wrap` cannot be linted alone. Its default `CVA6Cfg` is `cva6_cfg_empty`,
which removes the whole FPU (`if (CVA6Cfg.FpPresent)`).

From the repository root, after `bender update` and with the placeholders in
`dut.f` replaced by the Bender checkout paths:

```
verilator --lint-only -Wall -Wno-fatal --top-module lint_top -f lint/dut.f lint/lint_top.sv
```

`-Wno-fatal` reports the warnings without failing the run, so the lint tracks
the current state of the RTL.
