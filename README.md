
# UART VIP — UVM Development and Validation

A reusable UART Verification IP written in SystemVerilog with UVM-1.2, developed and validated in Questa Sim.

The VIP provides everything needed to drive and observe a UART link: a transaction, a configuration object, a sequencer, a driver, a monitor and an agent that works in active or passive mode. Frame format and baud rate are set through the configuration object, so the same VIP can be reused in different testbenches without changing its source.

To validate it, two instances of the VIP (LHS and RHS) are connected back to back through a loopback DUT made of two crossed wires. The DUT contains no UART logic, so the tests focus entirely on the behaviour of the VIP: what one agent is asked to send is compared with what appears on the line. The 23 testcases cover frame formats, baud rates, full-duplex traffic, error conditions and reconfiguration during simulation.

## Contents

1. [Overview](#1-overview)
2. [UART Frame and Configuration](#2-uart-frame-and-configuration)
3. [Testbench Architecture](#3-testbench-architecture)
4. [Test List](#4-test-list)
5. [Error Condition Tests](#5-error-condition-tests)
6. [Waveforms and Results](#6-waveforms-and-results)
7. [Repository Structure](#7-repository-structure)
8. [How to Run](#8-how-to-run)
9. [Author](#9-author)

## 1. Overview

| Item | Detail |
|---|---|
| Deliverable | UART VIP (agent, driver, monitor, sequencer, configuration, transaction) |
| Validation | 2 agents, scoreboard, 2 sequences, 23 testcases, verification plan |
| DUT | `uart_dut`: two crossed wires |
| Modes | Active and passive agent |
| Focus | Functional validation of the VIP |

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

![Testbench architecture](docs/testbench.png)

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
| Error conditions | parity_error, framing_error, baud_rate_mismatch |
| Reconfiguration | reconfig_on_the_fly |
| Random / stress | cross_config_random, full_duplex_stress |

## 5. Error Condition Tests

These tests configure the two agents differently on purpose to observe how the VIP reacts. The reported errors are expected behaviour.

| Test | Injected condition | Observed reaction |
|---|---|---|
| parity_error | Sender and receiver use different parity modes | Monitor reports a parity error |
| framing_error | Receiver expects 2 stop bits, sender drives 1 | Monitor reports a framing error; the next back-to-back frame can be misread |
| baud_rate_mismatch | Sender and receiver use different baud rates | Frames are received incorrectly; depending on the direction, framing errors are reported or bad data arrives without an error |

![Framing error waveform](docs/framing_error.png)

## 6. Waveforms and Results

![Normal UART frame](docs/waveform_frame.png)

![Full duplex transfer](docs/waveform_full_duplex.png)

![Regression report](docs/regression.png)

## 7. Repository Structure

```
.
├── rtl/          uart_dut.sv
├── uart_vip/     VIP components, uart_pkg.sv, uart_vip.f
├── tb/           testbench.sv, env, scoreboard, env_pkg.sv
├── sequences/    send and data-list sequences, seq_pkg.sv
├── testcases/    base test, send test (template), 23 tests, test_pkg.sv
├── docs/         images used in this README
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

## 9. Author

**Trần Hồ Khánh Tân** — IC Design and Verification, FPT University.

The project template (Makefile, regression scripts, file lists, package skeletons, testbench top, DUT, `uart_if`, `uart_send_test`) comes from the ICTC course; original author headers are kept.
