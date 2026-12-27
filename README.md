# UART VIP — Who verifies the verifier?

A UVM-1.2 UART Verification IP written in SystemVerilog, together with the environment that proves it can be trusted.

The DUT here is just two crossed wires. That is intentional: with no UART logic in between, any wrong bit or missed error comes from the VIP.

```mermaid
flowchart LR
  S([sequence]) --> LD[LHS driver]
  LD == serial line ==> RM[RHS monitor]
  RD[RHS driver] == serial line ==> LM[LHS monitor]
  LD -. what was requested .-> SB{{scoreboard}}
  RD -. what was requested .-> SB
  LM -. what was seen .-> SB
```

**Supports** 5–9 data bits · none/odd/even parity · 1–2 stop bits · 4800–115200 baud · full duplex · active/passive agent · runtime reconfiguration

## What is checked, and how

| Question | Evidence | Tests |
|---|---|---|
| Are bits sent in the right order and width? | Scoreboard, waveform | `bit_order`, `data_width`, `data_9bit`, `data_pattern` |
| Are parity and stop bits correct? | Monitor checks, waveform | `parity_mode`, `parity_width_mask`, `stop_bit`, `frame_length_corner` |
| Is timing right at each baud rate? | Scoreboard, bit period on waveform | `baud_rate_sweep`, `frame_baud_cross` |
| Can both directions run at once? | Scoreboard queues | `full_duplex_*`, `back_to_back`, `inter_frame_idle` |
| Does a passive agent only listen? | Test-level FIFO | `passive_agent_monitor` |
| Are bad frames noticed? | Error injection by config mismatch | `parity_error`, `framing_error`, `baud_rate_mismatch` |
| Does it survive change and load? | Scoreboard | `reconfig_on_the_fly`, `cross_config_random`, `full_duplex_stress` |

## Two bugs that taught me something

### One wrong stop bit, two errors

```
sender   (1 stop) : [ frame 1 ][S]         [start][ frame 2 ]
receiver (2 stop) : [ frame 1 ][S1][S2]
                                    ^ samples the next start bit
```

The receiver reports a framing error, then loses alignment and misreads frame 2. The data mismatch is a symptom, not a second bug.

### A test that passed while receiving garbage

Sending at 115200 to a receiver set to 9600 produced **no error at all**: most start edges were filtered as glitches, and the one corrupted frame had a valid-looking stop bit.

> Lesson: "zero errors" is not proof. Check that the expected data actually arrived.

## Try it

```bash
cd sim && source project_env.bash
make build
make run TESTNAME=uart_basic_test
perl regress.pl        # full regression, report in regress.rpt
```

Requires Questa Sim 10.6d, Perl and GNU Make. Error tests print `UVM_ERROR` on purpose.

## Map

`uart_vip/` the IP · `tb/` environment and scoreboard · `sequences/` stimulus · `testcases/` 23 tests · `rtl/` loopback DUT · `sim/` scripts

## Limits and next steps

- Add error injection inside the driver instead of relying on config mismatch.
- Connect the RHS monitor to the scoreboard.
- Add functional coverage for the frame configurations.

---

**Trần Hồ Khánh Tân** · IC Design and Verification, FPT University. Built on the ICTC course project template (scripts, testbench top, DUT, interface, package skeletons, `uart_send_test`).
