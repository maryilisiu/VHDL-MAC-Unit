library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity tb_CU is
end tb_CU;


architecture Behavioral of tb_CU is

component CU is
  Port (
     clk : in std_logic;
     start : in std_logic;
     N : in std_logic_vector(4 downto 0);
     done : out std_logic;

     row_sel : in std_logic_vector(3 downto 0);
     col_sel : in std_logic_vector(3 downto 0);

     matrix_loader_curr_row : in std_logic_vector(3 downto 0);
     matrix_loader_curr_col : in std_logic_vector(3 downto 0);
     matrix_loader_load_done : in std_logic;
     matrix_loader_finish : in std_logic;

     matrix_loader_start : out std_logic;
     matrix_loader_next_pair : out std_logic;

     read_bank : out std_logic;
     write_bank : out std_logic;

     regA_read : out std_logic;
     regB_read : out std_logic;
     curr_reg_poz : out std_logic_vector(3 downto 0);

     start_mul : out std_logic;
     done_mul : in std_logic;

     acc_start : out std_logic;
     acc_product_valid : out std_logic;
     acc_done : in std_logic;
     acc_curr_step : in std_logic_vector(4 downto 0);

     result_matrix_WE : out std_logic;
     result_matrix_wr_adrs : out std_logic_vector(7 downto 0);
     result_matrix_RE : out std_logic;
     result_matrix_rd_adrs : out std_logic_vector(7 downto 0)
  );
end component;


constant CLK_PERIOD : time := 10 ns;
constant SIZE_N : integer := 2;

signal clk : std_logic := '0';
signal start : std_logic := '0';
signal N : std_logic_vector(4 downto 0)
    := std_logic_vector(to_unsigned(SIZE_N, 5));

signal done : std_logic;

signal row_sel : std_logic_vector(3 downto 0) := (others => '0');
signal col_sel : std_logic_vector(3 downto 0) := (others => '0');

signal matrix_loader_curr_row : std_logic_vector(3 downto 0)
    := (others => '0');

signal matrix_loader_curr_col : std_logic_vector(3 downto 0)
    := (others => '0');

signal matrix_loader_load_done : std_logic := '0';
signal matrix_loader_finish : std_logic := '0';

signal matrix_loader_start : std_logic;
signal matrix_loader_next_pair : std_logic;

signal read_bank : std_logic;
signal write_bank : std_logic;

signal regA_read : std_logic;
signal regB_read : std_logic;
signal curr_reg_poz : std_logic_vector(3 downto 0);

signal start_mul : std_logic;
signal done_mul : std_logic := '0';

signal acc_start : std_logic;
signal acc_product_valid : std_logic;
signal acc_done : std_logic := '0';

signal acc_curr_step : std_logic_vector(4 downto 0)
    := (others => '0');

signal result_matrix_WE : std_logic;
signal result_matrix_wr_adrs : std_logic_vector(7 downto 0);
signal result_matrix_RE : std_logic;
signal result_matrix_rd_adrs : std_logic_vector(7 downto 0);

signal test_case : integer := 0;
signal pair_index : integer := 0;
signal product_index : integer := 0;
signal write_count : integer := 0;

signal simulation_finished : boolean := false;


begin

clk <= not clk after CLK_PERIOD / 2
       when not simulation_finished else '0';


UUT: CU port map (

    clk => clk,
    start => start,
    N => N,
    done => done,

    row_sel => row_sel,
    col_sel => col_sel,

    matrix_loader_curr_row => matrix_loader_curr_row,
    matrix_loader_curr_col => matrix_loader_curr_col,
    matrix_loader_load_done => matrix_loader_load_done,
    matrix_loader_finish => matrix_loader_finish,

    matrix_loader_start => matrix_loader_start,
    matrix_loader_next_pair => matrix_loader_next_pair,

    read_bank => read_bank,
    write_bank => write_bank,

    regA_read => regA_read,
    regB_read => regB_read,
    curr_reg_poz => curr_reg_poz,

    start_mul => start_mul,
    done_mul => done_mul,

    acc_start => acc_start,
    acc_product_valid => acc_product_valid,
    acc_done => acc_done,
    acc_curr_step => acc_curr_step,

    result_matrix_WE => result_matrix_WE,
    result_matrix_wr_adrs => result_matrix_wr_adrs,
    result_matrix_RE => result_matrix_RE,
    result_matrix_rd_adrs => result_matrix_rd_adrs

);


process

    --Advance one clock cycle and allow signals to update
    procedure tick is
    begin

        wait until rising_edge(clk);
        wait for 1 ns;

    end procedure;


    procedure simulate_pair(
        constant p : in integer;
        constant expected_bank : in std_logic;
        constant early_ready : in boolean
    ) is

    begin

        pair_index <= p;

        --Accept the loaded bank
        tick;

        assert read_bank = expected_bank
            report "Incorrect read bank"
            severity failure;

        assert write_bank = not expected_bank
            report "Incorrect write bank"
            severity failure;

        assert result_matrix_wr_adrs =
            std_logic_vector(to_unsigned(p, 8))
            report "Incorrect saved result address"
            severity failure;

        assert acc_start = '1'
            report "Accumulator did not start"
            severity failure;

        assert regA_read = '1' and regB_read = '1'
            report "First operands were not loaded"
            severity failure;

        assert curr_reg_poz = "0000"
            report "Incorrect first operand address"
            severity failure;

        assert matrix_loader_next_pair = '1'
            report "Next bank loading was not requested"
            severity failure;


        --START_ACC is executed
        tick;

        matrix_loader_load_done <= '0';

        acc_done <= '0';
        acc_curr_step <= (others => '0');


        --Simulate the matrix loader advancing
        --while the current dot product is being computed
        if p < SIZE_N * SIZE_N - 1 then

            matrix_loader_curr_row <=
                std_logic_vector(to_unsigned((p + 1) / SIZE_N, 4));

            matrix_loader_curr_col <=
                std_logic_vector(to_unsigned((p + 1) mod SIZE_N, 4));

        else

            matrix_loader_finish <= '1';

        end if;


        --Simulate the multiplications of the current dot product
        for k in 0 to SIZE_N - 1 loop

            product_index <= k;

            assert start_mul = '1'
                report "Multiplier was not started"
                severity failure;


            --Enter PREFETCH_NEXT
            tick;

            matrix_loader_finish <= '0';

            if k < SIZE_N - 1 then

                assert regA_read = '1' and regB_read = '1'
                    report "Operand prefetch failed"
                    severity failure;

                assert curr_reg_poz =
                    std_logic_vector(to_unsigned(k + 1, 4))
                    report "Incorrect prefetch address"
                    severity failure;

            else

                assert regA_read = '0' and regB_read = '0'
                    report "Unnecessary operand read"
                    severity failure;

            end if;


            --Enter WAIT_MULT
            tick;


            --Simulate the next bank becoming ready
            --before the current dot product finishes
            if k = 0 and early_ready
               and p < SIZE_N * SIZE_N - 1 then

                matrix_loader_load_done <= '1';

            end if;


            --Banks must not change during computation
            assert read_bank = expected_bank
                report "Read bank changed during computation"
                severity failure;

            assert write_bank = not expected_bank
                report "Write bank changed during computation"
                severity failure;


            --Result address must remain unchanged
            assert result_matrix_wr_adrs =
                std_logic_vector(to_unsigned(p, 8))
                report "Result address changed during computation"
                severity failure;


            assert done = '0'
                report "MAC finished too early"
                severity failure;


            --Simulate multiplication completion
            done_mul <= '1';

            wait for 1 ns;

            assert acc_product_valid = '1'
                report "Product was not sent to accumulator"
                severity failure;


            --Accumulator accepts the product
            tick;

            done_mul <= '0';

            acc_curr_step <=
                std_logic_vector(to_unsigned(k + 1, 5));


            if k = SIZE_N - 1 then

                acc_done <= '1';

            end if;


            assert acc_product_valid = '0'
                report "Product_valid remained active"
                severity failure;

        end loop;


        --CHECK_ACC -> WRITE_RESULT
        tick;

        assert result_matrix_WE = '1'
            report "Result write was not enabled"
            severity failure;

        assert result_matrix_wr_adrs =
            std_logic_vector(to_unsigned(p, 8))
            report "Incorrect result write address"
            severity failure;

        assert done = '0'
            report "MAC finished before writing the result"
            severity failure;


        --Write the result
        tick;

        write_count <= write_count + 1;


        if p = SIZE_N * SIZE_N - 1 then

            assert done = '1'
                report "MAC did not finish after the last result"
                severity failure;

        else

            assert done = '0'
                report "MAC finished before all results were computed"
                severity failure;

        end if;

    end procedure;


    procedure check_result_address(
        constant i : in integer;
        constant j : in integer
    ) is

    begin

        row_sel <= std_logic_vector(to_unsigned(i, 4));
        col_sel <= std_logic_vector(to_unsigned(j, 4));

        wait for 1 ns;

        assert result_matrix_RE = '1'
            report "Result RAM read was not enabled"
            severity failure;

        assert result_matrix_rd_adrs =
            std_logic_vector(to_unsigned(i * SIZE_N + j, 8))
            report "Incorrect result read address"
            severity failure;

    end procedure;


begin

    --TEST 1: Initial state and start

    test_case <= 1;

    wait until falling_edge(clk);

    start <= '1';

    tick;

    assert matrix_loader_start = '1'
        report "Matrix loader did not start"
        severity failure;

    assert write_bank = '0'
        report "Initial write bank is incorrect"
        severity failure;

    start <= '0';

    tick;


    --TEST 2: First dot product C(0,0)

    test_case <= 2;

    matrix_loader_curr_row <= "0000";
    matrix_loader_curr_col <= "0000";

    matrix_loader_load_done <= '1';

    simulate_pair(0, '0', true);


    --TEST 3: Remaining dot products

    test_case <= 3;

    simulate_pair(1, '1', false);


    --Check that the MAC waits if the next bank is not ready

    for k in 0 to 1 loop

        tick;

        assert read_bank = '1' and write_bank = '0'
            report "Banks changed before loading was complete"
            severity failure;

        assert start_mul = '0' and acc_start = '0'
            report "Computation started before bank was ready"
            severity failure;

    end loop;


    matrix_loader_load_done <= '1';

    simulate_pair(2, '0', true);

    simulate_pair(3, '1', false);


    tick;

    assert write_count = 4
        report "Incorrect number of written results"
        severity failure;


    --TEST 4: Result RAM read addressing

    test_case <= 4;

    check_result_address(0, 0);
    check_result_address(0, 1);
    check_result_address(1, 0);
    check_result_address(1, 1);


    --Invalid position for N = 2

    row_sel <= "0010";
    col_sel <= "0000";

    wait for 1 ns;

    assert result_matrix_RE = '0'
        report "Invalid result address was accepted"
        severity failure;


    --TEST 5: Restart

    test_case <= 5;

    row_sel <= "0000";
    col_sel <= "0000";

    wait until falling_edge(clk);

    start <= '1';

    tick;

    assert matrix_loader_start = '1'
        report "MAC restart failed"
        severity failure;

    assert read_bank = '0' and write_bank = '0'
        report "Banks were not reset"
        severity failure;

    assert done = '0'
        report "Done was not cleared"
        severity failure;

    start <= '0';


    report "All CU banking tests passed"
        severity note;

    simulation_finished <= true;

    wait;

end process;


end Behavioral;