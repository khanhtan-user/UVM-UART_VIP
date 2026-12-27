# UART VIP — UVM Development and Validation

![Language](https://img.shields.io/badge/Language-SystemVerilog-blue) ![Methodology](https://img.shields.io/badge/Methodology-UVM--1.2-orange) ![Simulator](https://img.shields.io/badge/Simulator-QuestaSim%2010.6d-green) ![Testcases](https://img.shields.io/badge/Testcases-23-lightgrey)

A reusable UART Verification IP, validated by connecting two instances of it (LHS and RHS) back to back. It covers configurable frame formats, full-duplex traffic, error scenarios and on-the-fly reconfiguration.

## Contents

1. [Overview](#1-overview)
2. [UART Frame and Configuration](#2-uart-frame-and-configuration)
3. [Testbench Architecture](#3-testbench-architecture)
4. [Test List](#4-test-list)
5. [Debugging Notes](#5-debugging-notes)
6. [Results](#6-results)
7. [Repository Structure](#7-repository-structure)
8. [How to Run](#8-how-to-run)
9. [Author](#9-author)

## 1. Overview

| Item | Detail |
|---|---|
| Deliverable | UART VIP (agent, driver, monitor, sequencer, config, transaction) |
| Validation | 2 agents, scoreboard, 2 sequences, 23 testcases, verification plan |
| DUT | `uart_dut`: two crossed wires with no UART logic, so the tests check the VIP itself |
| Modes | Active and passive agent |

## 2. UART Frame and Configuration

```
idle  START   D0 ... Dn (LSB first)   [PARITY]   STOP (1 or 2)   idle
 1      0          5 to 9 bits        optional         1          1
```

| Field in `uart_configuration` | Values |
|---|---|
| `data_width` | 5 to 9 |
| `parity_mode` | none, odd, even |
| `num_of_stop_bit` | 1, 2 |
| `baud_rate` | tested at 4800, 9600, 19200, 57600, 115200 |

The interface has only `tx` and `rx`. There is no clock: bit timing is derived from `baud_rate`.

## 3. Testbench Architecture

```mermaid
flowchart LR
  subgraph TEST[uart_base_test]
    subgraph ENV[uart_env]
      L[LHS agent<br/>sequencer, driver, monitor]
      R[RHS agent<br/>sequencer, driver, monitor]
      SB[uart_scoreboard]
      L -- driver + monitor --> SB
      R -- driver --> SB
    end
  end
  L <--> DUT[uart_dut<br/>crossed wires]
  DUT <--> R
```

| Component | File | Role |
|---|---|---|
| Driver | `uart_vip/uart_driver.sv` | Serializes a transaction onto `tx` and publishes the request |
| Monitor | `uart_vip/uart_monitor.sv` | Rebuilds frames from `tx`/`rx`, filters start-bit glitches, checks parity and stop bits |
| Agent | `uart_vip/uart_agent.sv` | Builds the driver and sequencer only in active mode |
| Scoreboard | `tb/uart_scoreboard.sv` | Compares requested data with the LHS monitor in both directions |
| Base test | `testcases/uart_base_test.sv` | Creates the configurations, interfaces and environment |

## 4. Test List

| Group | Tests (prefix `uart_`, suffix `_test`) |
|---|---|
| Basic | basic, passive_agent_monitor |
| Frame format | bit_order, data_width, data_9bit, parity_mode, parity_width_mask, stop_bit, frame_length_corner, data_pattern |
| Baud rate | baud_rate_sweep, frame_baud_cross |
| Traffic | one_direction, full_duplex_overlap, back_to_back, inter_frame_idle, full_duplex_random |
| Error | parity_error, framing_error, baud_rate_mismatch |
| Reconfiguration | reconfig_on_the_fly |
| Random / stress | cross_config_random, full_duplex_stress |

## 5. Debugging Notes

**Framing error affects the next frame.** When the receiver expects 2 stop bits and the sender drives 1, the second stop-bit sample lands on the next start bit. The receiver loses alignment, so a data mismatch can follow the framing error.

**Baud mismatch may raise no error.** With a fast sender (115200) and a slow receiver (9600), most start edges are rejected as glitches and a corrupted frame can still have a valid stop bit. Error count alone is not enough; received data must be compared.

**Undriven line in passive mode.** A passive agent has no driver, so its `tx` stays `X`. The passive test drives it to the idle level.

## 6. Results

<!-- Paste the summary from sim/regress.rpt after a clean regression -->

<!-- Add waveform captures: docs/waveform_frame.png, docs/waveform_framing_error.png -->

## 7. Repository Structure

```
.
├── rtl/          uart_dut.sv
├── uart_vip/     VIP components, uart_pkg.sv, uart_vip.f
├── tb/           testbench.sv, env, scoreboard, env_pkg.sv
├── sequences/    send and data-list sequences, seq_pkg.sv
├── testcases/    base test, send test (template), 23 tests, test_pkg.sv
└── sim/          Makefile, file lists, regress.pl, regress.cfg, project_env.bash
```

## 8. How to Run

Requires Questa Sim, Perl and GNU Make.

```bash
cd sim
source project_env.bash
make build
make run TESTNAME=uart_basic_test
make run TESTNAME=uart_full_duplex_random_test SEED=random
make wave

rm -f log/*        # clear old logs before a regression
perl regress.pl    # writes regress.rpt
```

Error tests print `UVM_ERROR` messages on purpose.

## 9. Author

**Trần Hồ Khánh Tân** — IC Design and Verification, FPT University.

The project template (Makefile, regression scripts, file lists, package skeletons, testbench top, DUT, `uart_if`, `uart_send_test`) comes from the ICTC course; original author headers are kept.
