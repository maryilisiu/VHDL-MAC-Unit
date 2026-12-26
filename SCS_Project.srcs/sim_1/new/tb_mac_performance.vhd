library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_mac_performance is
end tb_mac_performance;

architecture Behavioral of tb_mac_performance is

    constant CLK_PERIOD : time := 10 ns;
    constant MAX_CYCLES : integer := 500000;

    signal clk : std_logic := '0';
    signal start : std_logic := '0';

    signal test_sel : std_logic_vector(1 downto 0) := "00";
    signal row_sel : std_logic_vector(3 downto 0) := (others => '0');
    signal col_sel : std_logic_vector(3 downto 0) := (others => '0');
    signal bit_group : std_logic_vector(2 downto 0) := (others => '0');

    signal done : std_logic;
    signal led : std_logic_vector(15 downto 0);

    signal cycle_count : integer := 0;
    signal test_case : integer := 0;

    signal cycles_2x2 : integer := 0;
    signal cycles_3x3 : integer := 0;
    signal cycles_4x4 : integer := 0;
    signal cycles_16x16 : integer := 0;

    signal simulation_finished : boolean := false;

begin

    clk <= not clk after CLK_PERIOD / 2
           when not simulation_finished else '0';

    UUT: entity work.top_model
        port map (
            clk => clk,
            start => start,
            test_sel => test_sel,
            row_sel => row_sel,
            col_sel => col_sel,
            bit_group => bit_group,
            done => done,
            led => led
        );

    process

        procedure run_test(
            constant selector : in integer;
            constant matrix_size : in integer;
            signal result_cycles : out integer
        ) is

            variable cycles : integer := 0;

        begin

            wait until falling_edge(clk);

            test_sel <= std_logic_vector(to_unsigned(selector, 2));
            test_case <= matrix_size;
            cycle_count <= 0;

            wait until falling_edge(clk);

            start <= '1';

            wait until rising_edge(clk);
            wait for 1 ns;

            assert done = '0'
                report "MAC did not start correctly"
                severity failure;

            wait until falling_edge(clk);

            start <= '0';

            while done /= '1' loop

                wait until rising_edge(clk);
                wait for 1 ns;

                cycles := cycles + 1;
                cycle_count <= cycles;

                assert cycles < MAX_CYCLES
                    report "MAC execution timeout"
                    severity failure;

            end loop;

            result_cycles <= cycles;

            report "Matrix "
                & integer'image(matrix_size)
                & "x"
                & integer'image(matrix_size)
                & " - Clock cycles: "
                & integer'image(cycles)
                severity note;

            wait for 3 * CLK_PERIOD;

        end procedure;

    begin

        run_test(0, 2, cycles_2x2);
        run_test(1, 3, cycles_3x3);
        run_test(2, 4, cycles_4x4);
        run_test(3, 16, cycles_16x16);

        report "Performance measurements completed"
            severity note;

        simulation_finished <= true;

        wait;

    end process;

end Behavioral;