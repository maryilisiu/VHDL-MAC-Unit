library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity test_config is
  Port ( 
      test_sel : in std_logic_vector(1 downto 0);
      N : out std_logic_vector(4 downto 0);
      base_A: out std_logic_vector(9 downto 0);
      base_B: out std_logic_vector(9 downto 0)
  );
end test_config;

architecture Behavioral of test_config is

begin

with test_sel select 
     N <= "00010" when "00",
          "00011" when "01",
          "00100" when "10",
          "10000" when others;
          

with test_sel select
       base_A <= std_logic_vector(to_unsigned(0, 10)) when "00",
                 std_logic_vector(to_unsigned(8, 10)) when "01",
                 std_logic_vector(to_unsigned(26, 10)) when "10",
                 std_logic_vector(to_unsigned(58, 10)) when others;

with test_sel select
        base_B <=std_logic_vector(to_unsigned(4, 10)) when "00",
                 std_logic_vector(to_unsigned(17, 10)) when "01",
                 std_logic_vector(to_unsigned(42, 10)) when "10",
                 std_logic_vector(to_unsigned(314, 10)) when others;


end Behavioral;
