# NEC IR decoder in VHDL

This decodes the signal from an NEC-type infrared remote and gives you the address and command bytes. So far I've only run it in simulation (GHDL), not on an FPGA.

## How it works

It times the gap between falling edges on `ir`, counting in 10 us steps:

- about 13.5 ms: start of a frame
- about 1.125 ms: a 0
- about 2.25 ms: a 1

After 32 bits it checks that the address and command each match their inverted copy. If they do, `valid` goes high for one clock. If not, the frame is ignored.

`ir` is expected to come from a demodulating receiver, so it idles high. Set `CLK_HZ` to your clock frequency (default 50 MHz, must be a multiple of 100 kHz).

## Running it

You need GHDL, plus GTKWave if you want to see the waveforms.

    make test
    make wave

The testbench sends one good frame (address `00`, command `45`) and two broken ones. Only the good one should get through.
