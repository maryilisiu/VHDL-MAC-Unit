
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_acc_reg is
end tb_acc_reg;

architecture Behavioral of tb_acc_reg is

component acc_reg is
  Port (
     clk : in std_logic;
     acc_en : in std_logic;
     clear : in std_logic;
     sum_result : in std_logic_vector(67 downto 0);
     acc_result : out std_logic_vector(67 downto 0)
  );
end component;

signal clk : std_logic := '0';
signal acc_en : std_logic := '0';
signal clear : std_logic := '0';
signal sum_result : std_logic_vector(67 downto 0) := (others => '0');
signal acc_result : std_logic_vector(67 downto 0);

constant CLK_PERIOD : time := 10 ns;

begin

UUT: acc_reg port map (
    clk => clk,
    acc_en => acc_en,
    clear => clear,
    sum_result => sum_result,
    acc_result => acc_result
);

clk <= not clk after CLK_PERIOD / 2;

process
begin

    -- Test 1: Initial value
    wait for 10 ns;

    -- Test 2: Write 25
    acc_en <= '1';
    sum_result <= std_logic_vector(to_unsigned(25, 68));
    wait for 10 ns;

    -- Test 3: Hold value
    acc_en <= '0';
    sum_result <= std_logic_vector(to_unsigned(100, 68));
    wait for 10 ns;

    -- Test 4: Clear register
    clear <= '1';
    wait for 10 ns;

    -- Test 5: Clear priority over enable
    acc_en <= '1';
    sum_result <= std_logic_vector(to_unsigned(75, 68));
    wait for 10 ns;

    -- Test 6: Negative value
    clear <= '0';
    sum_result <= std_logic_vector(to_signed(-15, 68));
    wait for 10 ns;

    -- Test 7: Maximum 68-bit unsigned pattern
    sum_result <= x"FFFFFFFFFFFFFFFFF";
    wait for 10 ns;

    -- Test 8: Hold previous value
    acc_en <= '0';
    sum_result <= std_logic_vector(to_unsigned(123, 68));
    wait for 10 ns;

    wait;

end process;

end Behavioral;
