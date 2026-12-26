
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_acc_CU is
end tb_acc_CU;

architecture Behavioral of tb_acc_CU is

component acc_CU is
  Port (
      clk : in std_logic;
      start : in std_logic;
      steps : in std_logic_vector(4 downto 0);
      product_valid : in std_logic;

      acc_en : out std_logic;
      acc_clear : out std_logic;
      acc_done : out std_logic;
      current_step : out std_logic_vector(4 downto 0)
  );
end component;

signal clk : std_logic := '0';
signal start : std_logic := '0';
signal steps : std_logic_vector(4 downto 0) := (others => '0');
signal product_valid : std_logic := '0';

signal acc_en : std_logic;
signal acc_clear : std_logic;
signal acc_done : std_logic;
signal current_step : std_logic_vector(4 downto 0);

constant CLK_PERIOD : time := 10 ns;

begin

UUT: acc_CU port map (
    clk => clk,
    start => start,
    steps => steps,
    product_valid => product_valid,

    acc_en => acc_en,
    acc_clear => acc_clear,
    acc_done => acc_done,
    current_step => current_step
);

clk <= not clk after CLK_PERIOD / 2;

process
begin

    -- Test 1: Initial IDLE state
    wait for 10 ns;

    -- Test 2: Start dot product with 2 steps
    steps <= std_logic_vector(to_unsigned(2, 5));
    start <= '1';
    wait for 10 ns;

    start <= '0';
    wait for 20 ns;

    -- Test 3: First valid product
    product_valid <= '1';
    wait for 10 ns;

    -- Test 4: No valid product, counter holds
    product_valid <= '0';
    wait for 20 ns;

    -- Test 5: Second valid product, accumulation finishes
    product_valid <= '1';
    wait for 10 ns;

    product_valid <= '0';
    wait for 20 ns;

    -- Test 6: New dot product with 3 steps
    steps <= std_logic_vector(to_unsigned(3, 5));
    start <= '1';
    wait for 10 ns;

    start <= '0';
    wait for 20 ns;

    -- Test 7: Three consecutive valid products
    for i in 1 to 3 loop
        product_valid <= '1';
        wait for 10 ns;

        product_valid <= '0';
        wait for 10 ns;
    end loop;

    wait for 20 ns;

    -- Test 8: Maximum matrix size, 16 steps
    steps <= std_logic_vector(to_unsigned(16, 5));
    start <= '1';
    wait for 10 ns;

    start <= '0';
    wait for 20 ns;

    for i in 1 to 16 loop
        product_valid <= '1';
        wait for 10 ns;

        product_valid <= '0';
        wait for 10 ns;
    end loop;

    wait for 20 ns;

    -- Test 9: Restart with 2 steps
    steps <= std_logic_vector(to_unsigned(2, 5));
    start <= '1';
    wait for 10 ns;

    start <= '0';
    wait for 20 ns;

    for i in 1 to 2 loop
        product_valid <= '1';
        wait for 10 ns;

        product_valid <= '0';
        wait for 10 ns;
    end loop;

    wait;

end process;

end Behavioral;
