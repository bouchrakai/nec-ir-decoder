library ieee;
use ieee.std_logic_1164.all;

entity nec_rx_tb is
end entity;

architecture sim of nec_rx_tb is
  signal clk : std_logic := '0';
  signal rst, ir : std_logic := '1';
  signal addr, cmd : std_logic_vector(7 downto 0);
  signal valid : std_logic;
  signal count : natural := 0;
begin
  clk <= not clk after 500 ns;  -- 1 MHz

  dut : entity work.nec_rx
    generic map (CLK_HZ => 1_000_000)
    port map (clk, rst, ir, addr, cmd, valid);

  monitor : process(clk)
  begin
    if rising_edge(clk) then
      if valid = '1' then count <= count + 1; end if;
    end if;
  end process;

  stim : process
    procedure send(f : std_logic_vector(31 downto 0)) is
    begin
      ir <= '0'; wait for 9 ms;
      ir <= '1'; wait for 4.5 ms;
      for i in 0 to 31 loop
        ir <= '0'; wait for 562.5 us;
        ir <= '1';
        if f(i) = '1' then wait for 1687.5 us;
        else wait for 562.5 us;
        end if;
      end loop;
      ir <= '0'; wait for 562.5 us;  -- stop burst
      ir <= '1'; wait for 40 ms;
    end procedure;
  begin
    wait for 10 us;
    rst <= '0';

    send(x"BA45FF00");  -- address 00, command 45
    assert count = 1 and addr = x"00" and cmd = x"45"
      report "Good frame failed" severity failure;

    send(x"BA44FF00");  -- corrupted command
    assert count = 1 report "Bad command accepted" severity failure;

    send(x"BA45FE00");  -- corrupted address check
    assert count = 1 report "Bad address accepted" severity failure;

    report "All tests passed";
    std.env.stop;
  end process;
end architecture;
