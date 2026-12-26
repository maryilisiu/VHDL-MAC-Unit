
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TEST_CONFIG_TEST is
end TEST_CONFIG_TEST;

architecture Behavioral of TEST_CONFIG_TEST is

component test_config is
  Port (
      test_sel : in std_logic_vector(1 downto 0);
      N : out std_logic_vector(4 downto 0);
      base_A : out std_logic_vector(9 downto 0);
      base_B : out std_logic_vector(9 downto 0)
  );
end component;

signal test_sel : std_logic_vector(1 downto 0) := "00";
signal N : std_logic_vector(4 downto 0);
signal base_A : std_logic_vector(9 downto 0);
signal base_B : std_logic_vector(9 downto 0);

begin

UUT : test_config
port map (
    test_sel => test_sel,
    N => N,
    base_A => base_A,
    base_B => base_B
);

process
begin

    -- Test 1: 2x2 matrices
    test_sel <= "00";
    wait for 10 ns;

    -- Test 2: 3x3 matrices
    test_sel <= "01";
    wait for 10 ns;

    -- Test 3: 4x4 matrices
    test_sel <= "10";
    wait for 10 ns;

    -- Test 4: 16x16 matrices (maximum size)
    test_sel <= "11";
    wait for 10 ns;

    wait;

end process;

end Behavioral;
