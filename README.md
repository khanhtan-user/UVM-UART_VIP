# UART VIP - Develop and Validate

A UVM-1.2 verification IP for UART, built from two configurable agents (LHS and RHS), a scoreboard and a self-checking test suite.
The VIP supports 5 to 9 data bits, none/odd/even parity, 1 or 2 stop bits and programmable baud rate, and it was validated with 23 tests and an automated regression.

## 1. Project Overview

The DUT (`src/rtl/uart_dut.sv`) is a pure pass-through with crossed wires, so the two VIP agents talk to each other:

```text
assign tx_lhs = rx_rhs;
assign tx_rhs = rx_lhs;
```

The DUT has no UART logic. Every test therefore verifies the **VIP itself**: whether the driver produces a correct frame and whether the monitor decodes it correctly under many frame formats, baud rates and error conditions.

**Key points**
- 23 tests cover every row of the verification plan, from basic frames to error injection, reconfiguration and stress.
- Each test is self-checking and prints `TEST PASSED` only when its own pass condition holds.
- A Perl regression runs all tests with random seeds and writes `regress.rpt` (23 / 23 passed, copy in `report/regress.rpt`).
- Error tests (parity, framing, baud mismatch) check that the VIP **reports** the error, not only that the data is correct.

## 2. Repository Structure

```text
UART_VIP/
├── docs/
│   └── UART_VIP_Vplan.xlsx                  # Verification plan (23 test items)
├── src/
│   ├── rtl/
│   │   └── uart_dut.sv                      # DUT: pass-through with crossed wires
│   ├── uart_vip/                            # The VIP
│   │   ├── uart_pkg.sv                      # Package that includes all VIP files
│   │   ├── uart_if.sv                       # Interface (tx, rx)
│   │   ├── uart_define.sv                   # Macros (data width limits)
│   │   ├── uart_configuration.sv            # Baud, data width, parity, stop bits
│   │   ├── uart_transaction.sv              # Sequence item (direction, data)
│   │   ├── uart_driver.sv                   # Builds a frame on tx
│   │   ├── uart_monitor.sv                  # Decodes frames on tx and rx
│   │   ├── uart_sequencer.sv
│   │   ├── uart_agent.sv                    # Active or passive agent
│   │   └── uart_vip.f
│   ├── tb/
│   │   ├── env_pkg.sv
│   │   ├── uart_env.sv                      # 2 agents + scoreboard
│   │   ├── uart_scoreboard.sv               # Data checker
│   │   └── testbench.sv                     # Top module
│   ├── sequences/
│   │   ├── seq_pkg.sv
│   │   ├── uart_send_sequence.sv            # N random or fixed frames
│   │   └── uart_data_list_sequence.sv       # Sends an explicit list of values
│   ├── testcases/
│   │   ├── test_pkg.sv
│   │   ├── uart_base_test.sv                # Unmodified base test from the template
│   │   ├── uart_send_test.sv                # Template example (not in regression)
│   │   ├── uart_basic_test.sv
│   │   ├── uart_passive_agent_monitor_test.sv
│   │   ├── uart_bit_order_test.sv
│   │   ├── uart_data_width_test.sv
│   │   ├── uart_data_9bit_test.sv
│   │   ├── uart_parity_mode_test.sv
│   │   ├── uart_parity_width_mask_test.sv
│   │   ├── uart_stop_bit_test.sv
│   │   ├── uart_frame_length_corner_test.sv
│   │   ├── uart_data_pattern_test.sv
│   │   ├── uart_baud_rate_sweep_test.sv
│   │   ├── uart_frame_baud_cross_test.sv
│   │   ├── uart_one_direction_test.sv
│   │   ├── uart_full_duplex_overlap_test.sv
│   │   ├── uart_back_to_back_test.sv
│   │   ├── uart_inter_frame_idle_test.sv
│   │   ├── uart_full_duplex_random_test.sv
│   │   ├── uart_parity_error_test.sv
│   │   ├── uart_framing_error_test.sv
│   │   ├── uart_baud_rate_mismatch_test.sv
│   │   ├── uart_reconfig_on_the_fly_test.sv
│   │   ├── uart_cross_config_random_test.sv
│   │   └── uart_full_duplex_stress_test.sv
│   └── sim/
│       ├── Makefile                         # build / run / wave / clean
│       ├── compile.f  rtl.f  tb.f           # File lists
│       ├── project_env.bash                 # Environment setup
│       ├── regress.cfg                      # Test list for the regression
│       └── regress.pl                       # Regression runner and report
├── report/
│   └── regress.rpt                          # Latest regression report (23/23 passed)
├── .gitignore
└── README.md
```
## 3. VIP Architecture

<img width="539" height="395" alt="Main VIP component" src="https://github.com/user-attachments/assets/b56fe48e-d3cd-4627-a567-7b019745ce54" />

*Figure 1. Main VIP component: the agent (sequencer, driver, monitor) with its configuration, plus the transaction and the interface.*

<img width="702" height="367" alt="image" src="https://github.com/user-attachments/assets/9ba0cedc-8880-430a-90c9-1591b2e31527" />


*Figure 2. Testbench structure used to validate the VIP: test, environment with two agents and the scoreboard, the two interfaces and the DUT.*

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

23 tests in 7 groups, in the order of the verification plan.

| Group | Tests (prefix `uart_`, suffix `_test`) |
|---|---|
| Basic | basic, passive_agent_monitor |
| Frame format | bit_order, data_width, data_9bit, parity_mode, parity_width_mask, stop_bit, frame_length_corner, data_pattern |
| Baud rate | baud_rate_sweep, frame_baud_cross |
| Traffic | one_direction, full_duplex_overlap, back_to_back, inter_frame_idle, full_duplex_random |
| Error conditions | parity_error, framing_error, baud_rate_mismatch |
| Reconfiguration | reconfig_on_the_fly |
| Random / stress | cross_config_random, full_duplex_stress |

For example, `data_width` is the test `uart_data_width_test` in `src/testcases/uart_data_width_test.sv`.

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

The full report with one line per test is in [`report/regress.rpt`](report/regress.rpt).

**Timing reference** (one bit = 1 / baud rate)

Frame notation is `<data bits><parity><stop bits>`:
- **Data bits**: 5 to 9.
- **Parity**: `N` = none, `O` = odd, `E` = even.
- **Stop bits**: 1 or 2.

Example: `5N1` is 5 data bits, no parity, 1 stop bit. `7E2` is 7 data bits, even parity, 2 stop bits.

Frame length in bits = 1 start bit + data bits + 1 parity bit (if any) + stop bits.

| Format | Meaning | Bits per frame |
|---|---|---|
| 5N1 | 5 data, no parity, 1 stop | 1 + 5 + 0 + 1 = 7 |
| 8N1 | 8 data, no parity, 1 stop (default) | 1 + 8 + 0 + 1 = 10 |
| 8E1 | 8 data, even parity, 1 stop | 1 + 8 + 1 + 1 = 11 |
| 7E2 | 7 data, even parity, 2 stop | 1 + 7 + 1 + 2 = 11 |
| 9N2 | 9 data, no parity, 2 stop | 1 + 9 + 0 + 2 = 12 |
| 8E2 | 8 data, even parity, 2 stop | 1 + 8 + 1 + 2 = 12 |

Frame length in µs:

| Baud rate | 1 bit | 5N1 (7 bits) | 8N1 (10 bits) | 8E1 / 7E2 (11 bits) | 9N2 / 8E2 (12 bits) |
|---|---|---|---|---|---|
| 4800 | 208 333 ns | 1458.33 | 2083.33 | 2291.67 | 2500.00 |
| 9600 | 104 167 ns | 729.17 | 1041.67 | 1145.83 | 1250.00 |
| 19200 | 52 083 ns | 364.58 | 520.83 | 572.92 | 625.00 |
| 57600 | 17 361 ns | 121.53 | 173.61 | 190.97 | 208.33 |
| 115200 | 8 681 ns | 60.76 | 86.81 | 95.49 | 104.17 |

The driver rounds one bit time to 1 ns (timescale 1us/1ns), so a frame measured on the waveform can differ from this table by a few ns.

### Waveform Examples

**1. One 8N1 frame at 115200 baud** (`uart_bit_order_test`, data 0x96)

<img width="803" height="344" alt="8N1 frame at 115200" src="https://github.com/user-attachments/assets/13bdaa01-46f0-49fc-be9b-529c916aead6" />

*Start bit, 8 data bits LSB first (0 1 1 0 1 0 0 1), stop bit. One bit lasts about 8.68 µs (43409 ns − 34724 ns = 8685 ns on the cursors), so the 10-bit frame lasts about 86.8 µs.*

**2. Both directions at the same time** (`uart_full_duplex_overlap_test`)

<img width="794" height="320" alt="Full-duplex overlap" src="https://github.com/user-attachments/assets/8116a4ad-82ad-4fb4-8aa0-8bf7084813cd" />

*`lhs_if/tx` and `rhs_if/tx` carry different frames (0x96 and 0x53) at the same time.*

**3. Random gaps between frames** (`uart_full_duplex_random_test`)

<img width="803" height="335" alt="Random gaps" src="https://github.com/user-attachments/assets/61ed52c5-ef51-4308-b772-40425df2c486" />

*The idle time between frames varies from 0 to 3 bit times in each direction. The seed of the run is printed in the log.*

**4. Baud rate change between frames** (`uart_reconfig_on_the_fly_test`)

<img width="800" height="342" alt="Reconfiguration" src="https://github.com/user-attachments/assets/e199e326-0db6-423a-91da-56118d48467f" />

*Phase 1 (0 to about 14.6 ms): 8N1 at 9600 baud, 5 frames from LHS then 5 frames from RHS, with idle time in between. Phase 2 (about 14.6 to 15.7 ms): after the baud rate and frame format are changed on the fly, 7E2 at 115200 baud, again 5 frames from LHS then 5 from RHS, about 95.5 µs per frame. The dense groups on the right are phase 2.*

## 8. How to Run

**Prerequisites**
- QuestaSim (`vlog`, `vsim`, `vlib`) in `PATH`
- GNU Make and Perl 5
- UVM 1.2 sources (path set in `project_env.bash`)

`project_env.bash` calls `setup_dva`, which is specific to the ICTC lab. On another machine, set `UVM_HOME` and your simulator path yourself.

**Commands**

```bash
cd src/sim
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
./regress.pl           # or: perl regress.pl
cat regress.rpt
cp regress.rpt ../../report/regress.rpt   # keep a copy of the latest report

# 5. Re-generate the report only
perl regress.pl -r

# 6. Clean everything
make clean
```

Logs are stored in `src/sim/log/` as `<test>_<seed>.log`; `run.log` points to the latest one.
A test passes when its log contains `TEST PASSED`.
`regress.cfg` is only an input file for `regress.pl`; do not execute it.

## 9. Known Limitations

- The scoreboard does not receive the RHS monitor, so frames sent by the LHS and received at the RHS are not compared by it. Each test also checks what the LHS side observes, and the passive-agent test (1.2) checks the RHS monitor with its own FIFO.
- The scoreboard compares `data` only. Parity and framing errors are checked through `UVM_ERROR` counts in the tests.
- No functional or code coverage is collected.

## 10. Author and Credits

| Information | Details                                              |
|-------------|------------------------------------------------------|
| **Full name**  | Trần Hồ Khánh Tân                                 |
| **University** | FPT University                                    |
| **Major**      | Semiconductor IC Design                           |
| **Cohort**     | 2024 – 2028                                       |
| **Type**       | Course project (individual)                       |
| **Training**  |    ICTC Training Center                           |
| **GitHub:**    |[khanhtan-user](https://github.com/khanhtan-user)  |

**Credits**
- The environment structure (Makefile, `regress.pl`, `regress.cfg`, file lists, and packages(env_pkg,test_pkg,seq_pkg)), testbench.sv and rtl is based on the course template .
- The tests, sequences usage, regression list, env,scoreboard, uart_vip and documentation are my own work.
