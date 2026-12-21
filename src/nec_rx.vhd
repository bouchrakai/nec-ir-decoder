library ieee;
use ieee.std_logic_1164.all;

-- NEC infrared decoder. 'ir' comes from a demodulating receiver (idle high).
entity nec_rx is
  generic (CLK_HZ : natural := 50_000_000);
  port (clk, rst, ir : in std_logic;
        addr, cmd : out std_logic_vector(7 downto 0);
        valid : out std_logic);  -- one-clock pulse
end entity;

architecture rtl of nec_rx is
  constant DIV : natural := CLK_HZ / 100_000;  -- 10 us tick
  signal s : std_logic_vector(2 downto 0) := "111";
  signal pre : natural range 0 to DIV-1 := 0;
  signal t : natural range 0 to 2000 := 0;  -- time since last falling edge
  signal n : natural range 0 to 31 := 0;
  signal busy : boolean := false;
  signal sr : std_logic_vector(31 downto 0);
begin
  process(clk)
    variable word : std_logic_vector(31 downto 0);
    variable b : std_logic;
  begin
    if rising_edge(clk) then
      s <= s(1 downto 0) & ir;  -- synchronizer
      valid <= '0';

      if pre = DIV-1 then
        pre <= 0;
        if t < 2000 then t <= t + 1; end if;
      else
        pre <= pre + 1;
      end if;

      if rst = '1' then
        busy <= false;
      elsif s(2) = '1' and s(1) = '0' then  -- falling edge
        t <= 0;
        pre <= 0;
        if t > 1250 and t < 1450 then  -- 13.5 ms start
          busy <= true;
          n <= 0;
        elsif busy and ((t > 90 and t < 135) or (t > 200 and t < 250)) then
          if t > 200 then b := '1'; else b := '0'; end if;
          word := b & sr(31 downto 1);  -- LSB first
          sr <= word;
          if n = 31 then
            busy <= false;
            if word(15 downto 8) = not word(7 downto 0) and
               word(31 downto 24) = not word(23 downto 16) then
              addr <= word(7 downto 0);
              cmd <= word(23 downto 16);
              valid <= '1';
            end if;
          else
            n <= n + 1;
          end if;
        else
          busy <= false;
        end if;
      end if;
    end if;
  end process;
end architecture;
