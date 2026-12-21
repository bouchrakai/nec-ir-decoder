# NEC Infrared Remote Decoder in VHDL

A synthesizable-style RTL decoder for the NEC infrared protocol, verified in simulation with a self-checking testbench (GHDL, VHDL-2008).

## Features
- 3-stage register chain for input synchronization and edge detection
- Parameterized clock frequency (`CLK_HZ`, whole multiples of 100 kHz)
- 10 us timing resolution with tolerance windows
- Address and command integrity check using inverted bytes
- One-clock `valid` pulse for accepted frames

## Architecture

```mermaid
flowchart LR
    IR[ir] --> SYNC[Synchronizer and edge detector]
    CLK[clk] --> TICK[10 us tick and interval timer]
    SYNC --> CLASS[Interval classifier]
    TICK --> CLASS
    CLASS --> SHIFT[32-bit shift register]
    SHIFT --> CHECK[Inverse byte check]
    CHECK --> OUT[addr, cmd, valid]
```

## Interface
| Port | Direction | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | System clock |
| `rst` | in | 1 | Synchronous reset, active high |
| `ir` | in | 1 | Demodulated IR signal, idle high |
| `addr` | out | 8 | Decoded address |
| `cmd` | out | 8 | Decoded command |
| `valid` | out | 1 | New frame accepted |

## Protocol Timing
Intervals are measured between falling edges.

| Symbol | Nominal | Accepted range |
|---|---|---|
| Start | 13.5 ms | 12.5 to 14.5 ms |
| Bit 0 | 1.125 ms | 0.9 to 1.35 ms |
| Bit 1 | 2.25 ms | 2.0 to 2.5 ms |

Frame order (LSB first): address, inverted address, command, inverted command.

## Verification
| Test case | Expected result |
|---|---|
| Valid frame (address `0x00`, command `0x45`) | Accepted |
| Corrupted command check byte | Rejected |
| Corrupted address check byte | Rejected |

## Run
    make test    # run the testbench
    make wave    # open waveforms in GTKWave

## Project Structure
    src/nec_rx.vhd      decoder
    tb/nec_rx_tb.vhd    testbench
    Makefile            build commands

## Limitations and Roadmap
- Simulation only, not synthesized or tested on an FPGA
- Repeat codes are not supported
- Extended NEC (16-bit address) is not supported
- Planned: noise and timing-tolerance tests
