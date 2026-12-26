
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity result_display is
  Port (
      done : in std_logic;
      bit_group : in std_logic_vector(2 downto 0);
      result_read_data : in std_logic_vector(67 downto 0);
      led : out std_logic_vector(15 downto 0)
  );
end result_display;

architecture Behavioral of result_display is

signal selected_bits : std_logic_vector(14 downto 0);

begin

led(15) <= done;

with bit_group select
    selected_bits <=
        result_read_data(14 downto 0) when "000",
        result_read_data(29 downto 15) when "001",
        result_read_data(44 downto 30) when "010",
        result_read_data(59 downto 45) when "011",
        "0000000" & result_read_data(67 downto 60) when "100",
        (others => '0') when others;

led(14 downto 0) <= selected_bits
    when done = '1'
    else (others => '0');

end Behavioral;
