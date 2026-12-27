# UART VIP - Develop and Validate

![Language](https://img.shields.io/badge/Language-SystemVerilog-blue)
![Methodology](https://img.shields.io/badge/Methodology-UVM%201.2-orange)
![Simulator](https://img.shields.io/badge/Simulator-QuestaSim%2010.6d-green)
![Regression](https://img.shields.io/badge/Regression-23%2F23%20Passed-brightgreen)

A UVM-1.2 verification IP for UART, built from two configurable agents (LHS and RHS), a scoreboard and a self-checking test suite.
The VIP supports 5 to 9 data bits, none/odd/even parity, 1 or 2 stop bits and programmable baud rate, and it was validated with 23 tests and an automated regression.

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Repository Structure](#2-repository-structure)
3. [VIP Architecture](#3-vip-architecture)
4. [Verification Strategy](#4-verification-strategy)
5. [Test List](#5-test-list)
6. [Key Findings During Debug](#6-key-findings-during-debug)
7. [Results](#7-results)
8. [How to Run](#8-how-to-run)
9. [Known Limitations](#9-known-limitations)
10. [Author and Credits](#10-author-and-credits)

## 1. Project Overview

The DUT (`rtl/uart_dut.sv`) is a pure pass-through with crossed wires, so the two VIP agents talk to each other:

```text
assign tx_lhs = rx_rhs;
assign tx_rhs = rx_lhs;
```

The DUT has no UART logic. Every test therefore verifies the **VIP itself**: whether the driver produces a correct frame and whether the monitor decodes it correctly under many frame formats, baud rates and error conditions.

**Key points**
- 23 tests cover every row of the verification plan, from basic frames to error injection, reconfiguration and stress.
- Each test is self-checking and prints `TEST PASSED` only when its own pass condition holds.
- A Perl regression runs all tests with random seeds and writes `sim/regress.rpt` (23 / 23 passed).
- Error tests (parity, framing, baud mismatch) check that the VIP **reports** the error, not only that the data is correct.

## 2. Repository Structure

```text
project2/
├── rtl/
│   └── uart_dut.sv              # DUT: pass-through with crossed wires
├── uart_vip/                    # The VIP
│   ├── uart_pkg.sv              # Package that includes all VIP files
│   ├── uart_if.sv               # Interface (tx, rx)
│   ├── uart_define.sv           # Macros (data width limits)
│   ├── uart_configuration.sv    # Baud, data width, parity, stop bits
│   ├── uart_transaction.sv      # Sequence item (direction, data)
│   ├── uart_driver.sv           # Builds a frame on tx
│   ├── uart_monitor.sv          # Decodes frames on tx and rx
│   ├── uart_sequencer.sv
│   ├── uart_agent.sv            # Active or passive agent
│   └── uart_vip.f
├── tb/
│   ├── env_pkg.sv
│   ├── uart_env.sv              # 2 agents + scoreboard
│   ├── uart_scoreboard.sv       # Data checker
│   └── testbench.sv             # Top module
├── sequences/
│   ├── seq_pkg.sv
│   ├── uart_send_sequence.sv        # N random or fixed frames
│   └── uart_data_list_sequence.sv   # Sends an explicit list of values
├── testcases/
│   ├── test_pkg.sv
│   ├── uart_base_test.sv        # Unmodified base test from the template
│   ├── uart_send_test.sv        # Template example (not in regression)
│   └── uart_*_test.sv           # 23 tests (see section 5)
└── sim/
    ├── Makefile                 # build / run / wave / clean
    ├── compile.f  rtl.f  tb.f   # File lists
    ├── project_env.bash         # Environment setup
    ├── regress.cfg              # Test list for the regression
    ├── regress.pl               # Regression runner and report
    └── regress.rpt              # Latest regression report (23/23 passed)
```

## 3. VIP Architecture

```text
                     uart_base_test (test)
                            |
                        uart_env
        +-------------------+--------------------+
        |                   |                    |
   lhs_agt              rhs_agt             uart_scoreboard
 (sequencer,          (sequencer,            (send_q / recv_q)
  driver,              driver,
  monitor)             monitor)
        |                   |
     lhs_if              rhs_if
        |                   |
        +----- uart_dut ----+   (crossed wires)
```

| Component | File | Responsibility |
|---|---|---|
| Configuration | `uart_configuration.sv` | Holds baud rate, data width, parity mode and stop bits. One object is shared by the driver and monitor of an agent, so changing it changes both. |
| Driver | `uart_driver.sv` | Drives `tx`: start bit, data (LSB first), optional parity, stop bits. Publishes each sent item to the scoreboard. |
| Monitor | `uart_monitor.sv` | Samples `tx` and `rx` in the middle of each bit. Reports parity and framing errors with `uvm_error` and still publishes the decoded frame. |
| Agent | `uart_agent.sv` | Builds the monitor always, and the driver and sequencer only when active. |
| Scoreboard | `uart_scoreboard.sv` | Compares the data of sent and observed frames and checks that no expected frame is left over at the end. |
| Environment | `uart_env.sv` | Two agents and the scoreboard. Connects the RHS driver only if the RHS agent is active. |

**Configuration parameters**

| Parameter | Values used in tests |
|---|---|
| `data_width` | 5, 6, 7, 8, 9 |
| `parity_mode` | `NO_PARITY`, `ODD_PARITY`, `EVEN_PARITY` |
| `num_of_stop_bit` | 1, 2 |
| `baud_rate` | 4800, 9600, 19200, 57600, 115200 |

## 4. Verification Strategy

- **Scoreboard checks**
  - `SEND`: the frame seen on the LHS `tx` pin is compared with what the LHS driver sent.
  - `RECEIVE`: the frame the RHS driver sent is compared with what the LHS monitor received on its `rx` pin.
  - At the end of simulation any expected frame that was never observed is reported as an error.
  - Only the `data` field is compared, and only its lower `data_width` bits.
- **Each test counts its own frames** and requires `scoreboard pass == frames sent` and `fail == 0`.
- **Error tests** use the report server: they expect a known number of `UVM_ERROR` messages from the monitor (parity) or at least one (framing), and check the scoreboard is consistent with that.
- **Random tests** log the seed (`Random seed : N`), so a failing run can be reproduced with `make run ... SEED=N`.
- **Reconfiguration** is done only while the bus is idle, with a wait of several bit times before the change.

## 5. Test List

<details>
<summary><b>23 tests, grouped as in the verification plan (click to expand)</b></summary>

| ID | Test | What it checks |
|---|---|---|
| 1.1 | `uart_basic_test` | One frame in each direction at 9600 8N1 with fixed data. |
| 1.2 | `uart_passive_agent_monitor_test` | RHS agent set to passive; its monitor still observes all 5 frames sent by the LHS. |
| 2.1 | `uart_bit_order_test` | Data is sent LSB first (0x96). |
| 2.2 | `uart_data_width_test` | Data widths 5 to 8. |
| 2.3 | `uart_data_9bit_test` | 9-bit data, including 0x100 and 0x0FF. |
| 2.4 | `uart_parity_mode_test` | No parity, odd parity and even parity. |
| 2.5 | `uart_parity_width_mask_test` | Odd and even parity with 5 to 7 data bits, upper bits masked. |
| 2.6 | `uart_stop_bit_test` | 1 and 2 stop bits. |
| 2.7 | `uart_frame_length_corner_test` | Shortest and longest frames (5N1, 8O2, 9N2). |
| 2.8 | `uart_data_pattern_test` | 0x00, 0xFF, 0x55, 0xAA and walking-one patterns. |
| 3.1 | `uart_baud_rate_sweep_test` | 4800, 9600, 19200, 57600, 115200 baud. |
| 3.2 | `uart_frame_baud_cross_test` | Frame formats crossed with 9600 and 115200 baud. |
| 4.1 | `uart_one_direction_test` | LHS to RHS, then RHS to LHS. |
| 4.2 | `uart_full_duplex_overlap_test` | Both directions sent at the same time. |
| 4.3 | `uart_back_to_back_test` | Frames with no idle time between them. |
| 4.4 | `uart_inter_frame_idle_test` | Idle gaps of 0.3, 0.5, 1.7 and 6 bit times between frames. |
| 4.5 | `uart_full_duplex_random_test` | Full duplex with a random gap of 0 to 3 bit times per frame. |
| 5.1 | `uart_parity_error_test` | LHS even and RHS odd parity: monitor reports parity errors, then the link recovers. |
| 5.2 | `uart_framing_error_test` | Different stop bit lengths: monitor reports a framing error, then recovers. |
| 5.3 | `uart_baud_rate_mismatch_test` | Different baud rates on the two sides, then recovery with equal baud. |
| 6.1 | `uart_reconfig_on_the_fly_test` | Switch from 9600 8N1 to 115200 7E2 between frames. |
| 7.1 | `uart_cross_config_random_test` | 10 random configurations (width, baud, stop, parity), 5 frames each way. |
| 7.2 | `uart_full_duplex_stress_test` | 100 rounds of simultaneous random frames with random gaps. |

</details>

## 6. Key Findings During Debug

**1. Extra bit time at the end of the frame (driver)**
- *Symptom:* each frame was one bit time longer than expected, so frames were not truly back-to-back.
- *Cause:* the driver waited one extra bit time before the stop bits.
- *Resolution:* removed the extra delay. On the waveform an 8N1 frame at 115200 now lasts 86.8 µs (10 bits), and a 7E2 frame is 11 bits including the start bit.

**2. A framing error can desynchronise the monitor**
- *Symptom (test 5.2):* one framing error was followed by a data mismatch on the next frame, giving two `UVM_ERROR` in total.
- *Cause:* the sender used 1 stop bit and the receiver expected 2, so the receiver sampled the next start bit as a stop bit, missed the start edge and decoded the following frame misaligned.
- *Resolution:* the pass condition of the test accepts this behaviour (at least one error, frames before and after the fault still pass).

**3. Parity errors do not desynchronise**
- *Observation (test 5.1):* five frames each report one parity error, the data stays correct and the scoreboard sees no mismatch, because the scoreboard compares data only. The link recovers on the next frame.

**4. Baud rate mismatch behaves differently by direction**
- *Observation (test 5.3):* the receiver samples at its own baud rate. When the receiver is slower than the sender, the start bit is seen as a glitch and the frame is dropped (an info message, not an error). When the receiver is faster, many framing errors are reported.

**5. Seed handling**
- The Makefile default is `SEED=1`, so repeated runs of a random test are identical. Use `SEED=random` or a number to explore other values; the seed is printed in the log.

## 7. Results

Regression: **23 / 23 passed**, 0 failed, 0 unknown, about 42 s for the whole suite.

```text
###########################################################
####               ICTC Regression Report              ####
###########################################################
Total testcase run: 23
Passed            : 23
Failed            : 0
Unknown           : 0
Used time         : 42s
```

The full report with one line per test is in [`sim/regress.rpt`](sim/regress.rpt).

## 8. How to Run

**Prerequisites**
- QuestaSim (`vlog`, `vsim`, `vlib`) in `PATH`
- GNU Make and Perl 5
- UVM 1.2 sources (path set in `project_env.bash`)

`project_env.bash` calls `setup_dva`, which is specific to the ICTC lab. On another machine, set `UVM_HOME` and your simulator path yourself.

**Commands**

```bash
cd sim
source project_env.bash

# 1. Compile design and testbench
make build

# 2. Run one test (SEED defaults to 1)
make run TESTNAME=uart_basic_test
make run TESTNAME=uart_full_duplex_random_test SEED=random
make run TESTNAME=uart_full_duplex_random_test SEED=444792

# 3. Open the waveform of the last run
make wave

# 4. Run the full regression, then read the report
rm -f log/*            # old logs would be counted in the report
perl regress.pl
cat regress.rpt

# 5. Re-generate the report only
perl regress.pl -r

# 6. Clean everything
make clean
```

Logs are stored in `sim/log/` as `<test>_<seed>.log`; `sim/run.log` points to the latest one.
A test passes when its log contains `TEST PASSED`.
`regress.cfg` is only an input file for `regress.pl`; do not execute it.

## 9. Known Limitations

- The scoreboard does not receive the RHS monitor, so frames sent by the LHS and received at the RHS are not compared by it. Each test also checks what the LHS side observes, and the passive-agent test (1.2) checks the RHS monitor with its own FIFO.
- The scoreboard compares `data` only. Parity and framing errors are checked through `UVM_ERROR` counts in the tests.
- No functional or code coverage is collected.

## 10. Author and Credits

| Information | Details |
|---|---|
| **Full name** | Trần Hồ Khánh Tân |
| **University** | FPT University |
| **Project** | Project 2: Develop and validate UART VIP |
| **Training** | ICTC |

The environment structure (Makefile, `regress.pl`, `regress.cfg`, file lists, base test and packages) is based on the course template by Huy Nguyen. The tests, sequences usage, regression list and documentation are my own work.
