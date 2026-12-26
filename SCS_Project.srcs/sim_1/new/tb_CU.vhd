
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

signal clk : std_logic := '0';
signal start : std_logic := '0';
signal N : std_logic_vector(4 downto 0) := (others => '0');
signal done : std_logic;

signal row_sel : std_logic_vector(3 downto 0) := (others => '0');
signal col_sel : std_logic_vector(3 downto 0) := (others => '0');

signal matrix_loader_curr_row : std_logic_vector(3 downto 0) := (others => '0');
signal matrix_loader_curr_col : std_logic_vector(3 downto 0) := (others => '0');
signal matrix_loader_load_done : std_logic := '0';
signal matrix_loader_finish : std_logic := '0';

signal matrix_loader_start : std_logic;
signal matrix_loader_next_pair : std_logic;

signal regA_read : std_logic;
signal regB_read : std_logic;
signal curr_reg_poz : std_logic_vector(3 downto 0);

signal start_mul : std_logic;
signal done_mul : std_logic := '0';

signal acc_start : std_logic;
signal acc_product_valid : std_logic;
signal acc_done : std_logic := '0';
signal acc_curr_step : std_logic_vector(4 downto 0) := (others => '0');

signal result_matrix_WE : std_logic;
signal result_matrix_wr_adrs : std_logic_vector(7 downto 0);
signal result_matrix_RE : std_logic;
signal result_matrix_rd_adrs : std_logic_vector(7 downto 0);

signal test_case : integer := 0;
signal pair_index : integer := 0;
signal product_index : integer := 0;
signal write_count : integer := 0;

begin

clk <= not clk after CLK_PERIOD / 2;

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

    procedure simulate_product(
        constant k : in integer;
        constant last_product : in boolean
    ) is
    begin

        wait until regA_read = '1';
        product_index <= k;

        wait until start_mul = '1';

        wait until falling_edge(clk);
        wait until falling_edge(clk);

        done_mul <= '1';

        wait until acc_product_valid = '1';
        wait until rising_edge(clk);
        wait until falling_edge(clk);

        done_mul <= '0';
        acc_curr_step <= std_logic_vector(to_unsigned(k + 1, 5));

        if last_product then
            acc_done <= '1';
        end if;

    end procedure;


    procedure simulate_pair(
        constant i : in integer;
        constant j : in integer;
        constant size_N : in integer;
        constant last_pair : in boolean
    ) is
    begin

        pair_index <= i * size_N + j;

        wait until falling_edge(clk);

        matrix_loader_curr_row <=
            std_logic_vector(to_unsigned(i, 4));

        matrix_loader_curr_col <=
            std_logic_vector(to_unsigned(j, 4));

        acc_curr_step <= (others => '0');
        acc_done <= '0';

        wait for 20 ns;

        matrix_loader_load_done <= '1';

        wait until acc_start = '1';

        for k in 0 to size_N - 1 loop
            simulate_product(k, k = size_N - 1);
        end loop;

        wait until result_matrix_WE = '1';
        write_count <= write_count + 1;

        wait until matrix_loader_next_pair = '1';
        wait until rising_edge(clk);
        wait until falling_edge(clk);

        matrix_loader_load_done <= '0';
        acc_done <= '0';
        acc_curr_step <= (others => '0');

        if last_pair then
            matrix_loader_finish <= '1';
        end if;

    end procedure;

begin

    -- Test 1: Initial state and start

    test_case <= 1;
    N <= std_logic_vector(to_unsigned(2, 5));

    wait until falling_edge(clk);
    start <= '1';

    wait until matrix_loader_start = '1';

    wait until falling_edge(clk);
    start <= '0';


    -- Test 2: First dot product C(0,0)

    test_case <= 2;
    simulate_pair(0, 0, 2, false);


    -- Test 3: Remaining dot products

    test_case <= 3;

    simulate_pair(0, 1, 2, false);
    simulate_pair(1, 0, 2, false);
    simulate_pair(1, 1, 2, true);

    wait until done = '1';


    -- Test 4: Result RAM read addressing

    test_case <= 4;

    wait until falling_edge(clk);

    row_sel <= "0000";
    col_sel <= "0000";

    wait for 20 ns;

    row_sel <= "0000";
    col_sel <= "0001";

    wait for 20 ns;

    row_sel <= "0001";
    col_sel <= "0000";

    wait for 20 ns;

    row_sel <= "0001";
    col_sel <= "0001";

    wait for 20 ns;

    -- Invalid position for N = 2

    row_sel <= "0010";
    col_sel <= "0000";

    wait for 20 ns;


    -- Test 5: Restart

    test_case <= 5;

    row_sel <= "0000";
    col_sel <= "0000";

    wait until falling_edge(clk);
    start <= '1';

    wait until matrix_loader_start = '1';

    wait until falling_edge(clk);
    start <= '0';

    matrix_loader_finish <= '0';

    wait;

end process;

end Behavioral;
