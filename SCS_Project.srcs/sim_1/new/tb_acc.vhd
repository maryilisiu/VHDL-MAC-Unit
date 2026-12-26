
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_acc is
end tb_acc;

architecture Behavioral of tb_acc is

component acc is
  Port (
      clk : in std_logic;
      start : in std_logic;
      steps : in std_logic_vector(4 downto 0);
      product_valid : in std_logic;
      product : in std_logic_vector(63 downto 0);

      acc_done : out std_logic;
      current_step : out std_logic_vector(4 downto 0);
      acc_result : out std_logic_vector(67 downto 0)
  );
end component;

signal clk : std_logic := '0';
signal start : std_logic := '0';
signal steps : std_logic_vector(4 downto 0) := (others => '0');
signal product_valid : std_logic := '0';
signal product : std_logic_vector(63 downto 0) := (others => '0');

signal acc_done : std_logic;
signal current_step : std_logic_vector(4 downto 0);
signal acc_result : std_logic_vector(67 downto 0);

signal test_case : integer := 0;
signal expected_result : std_logic_vector(67 downto 0) := (others => '0');

constant CLK_PERIOD : time := 10 ns;

begin

UUT: acc port map (
    clk => clk,
    start => start,
    steps => steps,
    product_valid => product_valid,
    product => product,

    acc_done => acc_done,
    current_step => current_step,
    acc_result => acc_result
);

clk <= not clk after CLK_PERIOD / 2;

process

    procedure start_dot_product(
        constant n_steps : in natural
    ) is
    begin
        wait until falling_edge(clk);

        steps <= std_logic_vector(to_unsigned(n_steps, 5));
        start <= '1';

        wait until falling_edge(clk);
        start <= '0';

        wait until falling_edge(clk);
        wait until falling_edge(clk);
    end procedure;


    procedure send_product(
        constant value : in std_logic_vector(63 downto 0)
    ) is
    begin
        product <= value;
        product_valid <= '1';

        wait until falling_edge(clk);
        product_valid <= '0';

        wait until falling_edge(clk);
    end procedure;

begin

    wait for 10 ns;


    -- Test 1: Two positive products
    -- 10 + 20 = 30

    test_case <= 1;
    expected_result <= std_logic_vector(to_signed(30, 68));

    start_dot_product(2);

    send_product(std_logic_vector(to_signed(10, 64)));
    send_product(std_logic_vector(to_signed(20, 64)));

    wait for 20 ns;


    -- Test 2: Three products with mixed signs
    -- 25 + (-10) + 5 = 20

    test_case <= 2;
    expected_result <= std_logic_vector(to_signed(20, 68));

    start_dot_product(3);

    send_product(std_logic_vector(to_signed(25, 64)));
    send_product(std_logic_vector(to_signed(-10, 64)));
    send_product(std_logic_vector(to_signed(5, 64)));

    wait for 20 ns;


    -- Test 3: Four negative products
    -- (-5) + (-10) + (-15) + (-20) = -50

    test_case <= 3;
    expected_result <= std_logic_vector(to_signed(-50, 68));

    start_dot_product(4);

    send_product(std_logic_vector(to_signed(-5, 64)));
    send_product(std_logic_vector(to_signed(-10, 64)));
    send_product(std_logic_vector(to_signed(-15, 64)));
    send_product(std_logic_vector(to_signed(-20, 64)));

    wait for 20 ns;


    -- Test 4: Zero products
    -- 0 + 0 = 0

    test_case <= 4;
    expected_result <= std_logic_vector(to_signed(0, 68));

    start_dot_product(2);

    send_product(std_logic_vector(to_signed(0, 64)));
    send_product(std_logic_vector(to_signed(0, 64)));

    wait for 20 ns;


    -- Test 5: Positive and negative cancellation
    -- 100 + (-100) + 50 + (-50) = 0

    test_case <= 5;
    expected_result <= std_logic_vector(to_signed(0, 68));

    start_dot_product(4);

    send_product(std_logic_vector(to_signed(100, 64)));
    send_product(std_logic_vector(to_signed(-100, 64)));
    send_product(std_logic_vector(to_signed(50, 64)));
    send_product(std_logic_vector(to_signed(-50, 64)));

    wait for 20 ns;


    -- Test 6: Maximum number of steps
    -- 1 + 2 + ... + 16 = 136

    test_case <= 6;
    expected_result <= std_logic_vector(to_signed(136, 68));

    start_dot_product(16);

    for i in 1 to 16 loop
        send_product(std_logic_vector(to_signed(i, 64)));
    end loop;

    wait for 20 ns;


    -- Test 7: Large positive accumulation
    -- 16 * (2^63 - 1) = 2^67 - 16

    test_case <= 7;
    expected_result <= x"7FFFFFFFFFFFFFFF0";

    start_dot_product(16);

    for i in 1 to 16 loop
        send_product(x"7FFFFFFFFFFFFFFF");
    end loop;

    wait for 20 ns;


    -- Test 8: Large negative accumulation
    -- 16 * (-2^63) = -2^67

    test_case <= 8;
    expected_result <= x"80000000000000000";

    start_dot_product(16);

    for i in 1 to 16 loop
        send_product(x"8000000000000000");
    end loop;

    wait for 20 ns;


    -- Test 9: Restart after large accumulation
    -- 7 + 3 = 10

    test_case <= 9;
    expected_result <= std_logic_vector(to_signed(10, 68));

    start_dot_product(2);

    send_product(std_logic_vector(to_signed(7, 64)));
    send_product(std_logic_vector(to_signed(3, 64)));

    wait for 20 ns;

    wait;

end process;

end Behavioral;
