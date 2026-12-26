
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_shift_multiply is
end tb_shift_multiply;

architecture Behavioral of tb_shift_multiply is

component shift_add_multiplier is
    Port (
        clk : in std_logic;
        start : in std_logic;

        X : in std_logic_vector(31 downto 0);
        Y : in std_logic_vector(31 downto 0);

        product : out std_logic_vector(63 downto 0);
        done : out std_logic
    );
end component;

constant CLK_PERIOD : time := 10 ns;

signal clk : std_logic := '0';
signal start : std_logic := '0';

signal X : std_logic_vector(31 downto 0) := (others => '0');
signal Y : std_logic_vector(31 downto 0) := (others => '0');

signal product : std_logic_vector(63 downto 0);
signal done : std_logic;

begin

clk <= not clk after CLK_PERIOD / 2;

UUT : shift_add_multiplier
port map (
    clk => clk,
    start => start,
    X => X,
    Y => Y,
    product => product,
    done => done
);

process

    procedure run_test(
        constant test_name : string;
        constant value_X : std_logic_vector(31 downto 0);
        constant value_Y : std_logic_vector(31 downto 0)
    ) is

        variable expected_product : signed(63 downto 0);

    begin

        expected_product := signed(value_X) * signed(value_Y);

        wait until falling_edge(clk);

        X <= value_X;
        Y <= value_Y;
        start <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        assert done = '0'
            report test_name & " FAILED: done asserted too early"
            severity failure;

        wait until falling_edge(clk);
        start <= '0';

        for i in 1 to 32 loop
            wait until rising_edge(clk);
            wait for 1 ns;

            assert done = '0'
                report test_name & " FAILED: multiplication finished before 32 iterations"
                severity failure;
        end loop;

        wait until rising_edge(clk);
        wait for 1 ns;

        assert done = '1'
            report test_name & " FAILED: done not asserted after sign correction"
            severity failure;

        assert signed(product) = expected_product
            report test_name & " FAILED: incorrect product"
            severity failure;

        report test_name & " PASSED"
            severity note;

        wait until rising_edge(clk);
        wait for 1 ns;

        assert done = '0'
            report test_name & " FAILED: multiplier did not return to IDLE"
            severity failure;

    end procedure;

begin

    run_test(
        "TEST 1: Positive * Positive",
        std_logic_vector(to_signed(3, 32)),
        std_logic_vector(to_signed(4, 32))
    );

    run_test(
        "TEST 2: Negative * Positive",
        std_logic_vector(to_signed(-3, 32)),
        std_logic_vector(to_signed(4, 32))
    );

    run_test(
        "TEST 3: Positive * Negative",
        std_logic_vector(to_signed(3, 32)),
        std_logic_vector(to_signed(-4, 32))
    );

    run_test(
        "TEST 4: Negative * Negative",
        std_logic_vector(to_signed(-3, 32)),
        std_logic_vector(to_signed(-4, 32))
    );

    run_test(
        "TEST 5: Zero * Positive",
        std_logic_vector(to_signed(0, 32)),
        std_logic_vector(to_signed(15, 32))
    );

    run_test(
        "TEST 6: Positive * Zero",
        std_logic_vector(to_signed(15, 32)),
        std_logic_vector(to_signed(0, 32))
    );

    run_test(
        "TEST 7: Large Positive * Positive",
        x"7FFFFFFF",
        std_logic_vector(to_signed(2, 32))
    );

    run_test(
        "TEST 8: Minimum Negative * -1",
        x"80000000",
        std_logic_vector(to_signed(-1, 32))
    );

    run_test(
        "TEST 9: Minimum Negative * Minimum Negative",
        x"80000000",
        x"80000000"
    );

    run_test(
        "TEST 10: -1 * -1",
        std_logic_vector(to_signed(-1, 32)),
        std_logic_vector(to_signed(-1, 32))
    );

    report "ALL SHIFT-AND-ADD MULTIPLIER TESTS PASSED"
        severity note;

    wait;

end process;

end Behavioral;
