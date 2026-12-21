FLAGS = --std=08

test:
	ghdl -a $(FLAGS) src/nec_rx.vhd tb/nec_rx_tb.vhd
	ghdl -e $(FLAGS) nec_rx_tb
	ghdl -r $(FLAGS) nec_rx_tb --vcd=nec.vcd

wave: test
	gtkwave nec.vcd

clean:
	rm -f *.o *.cf *.vcd nec_rx_tb
