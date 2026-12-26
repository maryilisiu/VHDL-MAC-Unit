
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_acc_arithmetic is
end tb_acc_arithmetic;

architecture Behavioral of tb_acc_arithmetic is

component acc_arithmetic is
  Port (
      product : in std_logic_vector(63 downto 0);
      acc_feedback : in std_logic_vector(67 downto 0);
      acc_sum : out std_logic_vector(67 downto 0)
  );
end component;

signal product : std_logic_vector(63 downto 0) := (others => '0');
signal acc_feedback : std_logic_vector(67 downto 0) := (others => '0');
signal acc_sum : std_logic_vector(67 downto 0);

begin

UUT: acc_arithmetic port map (
    product => product,
    acc_feedback => acc_feedback,
    acc_sum => acc_sum
);

process
begin

    -- Test 1: Zero + Zero
    product <= std_logic_vector(to_signed(0, 64));
    acc_feedback <= std_logic_vector(to_signed(0, 68));
    wait for 10 ns;

    -- Test 2: Positive + Positive
    product <= std_logic_vector(to_signed(25, 64));
    acc_feedback <= std_logic_vector(to_signed(15, 68));
    wait for 10 ns;

    -- Test 3: Negative + Positive
    product <= std_logic_vector(to_signed(-10, 64));
    acc_feedback <= std_logic_vector(to_signed(25, 68));
    wait for 10 ns;

    -- Test 4: Positive + Negative
    product <= std_logic_vector(to_signed(10, 64));
    acc_feedback <= std_logic_vector(to_signed(-25, 68));
    wait for 10 ns;

    -- Test 5: Negative + Negative
    product <= std_logic_vector(to_signed(-15, 64));
    acc_feedback <= std_logic_vector(to_signed(-20, 68));
    wait for 10 ns;

    -- Test 6: Cancellation to Zero
    product <= std_logic_vector(to_signed(-100, 64));
    acc_feedback <= std_logic_vector(to_signed(100, 68));
    wait for 10 ns;

    -- Test 7: Carry propagation
    product <= std_logic_vector(to_signed(1, 64));
    acc_feedback <= x"000000000FFFFFFFF";
    wait for 10 ns;

    -- Test 8: Maximum positive 64-bit product
    product <= x"7FFFFFFFFFFFFFFF";
    acc_feedback <= std_logic_vector(to_signed(1, 68));
    wait for 10 ns;

    -- Test 9: Minimum negative 64-bit product
    product <= x"8000000000000000";
    acc_feedback <= std_logic_vector(to_signed(-1, 68));
    wait for 10 ns;

    -- Test 10: 68-bit accumulator value
    product <= std_logic_vector(to_signed(5, 64));
    acc_feedback <= x"10000000000000000";
    wait for 10 ns;

    -- Test 11: Maximum positive 68-bit accumulator
    product <= std_logic_vector(to_signed(1, 64));
    acc_feedback <= x"7FFFFFFFFFFFFFFFF";
    wait for 10 ns;

    -- Test 12: Maximum negative 68-bit accumulator
    product <= std_logic_vector(to_signed(-1, 64));
    acc_feedback <= x"80000000000000000";
    wait for 10 ns;

    wait;

end process;

end Behavioral;
