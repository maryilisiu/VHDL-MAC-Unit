
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_matrix_loader_again is
end tb_matrix_loader_again;

architecture Behavioral of tb_matrix_loader_again is

component matrix_loader is
    Port (
        clk : in std_logic;
        start : in std_logic;

        N : in std_logic_vector(4 downto 0);
        base_A : in std_logic_vector(9 downto 0);
        base_B : in std_logic_vector(9 downto 0);

        next_pair : in std_logic;

        WE_A : out std_logic;
        write_address_A : out std_logic_vector(3 downto 0);

        WE_B : out std_logic;
        write_address_B : out std_logic_vector(3 downto 0);

        rom_adress : out std_logic_vector(9 downto 0);

        current_row : out std_logic_vector(3 downto 0);
        current_col : out std_logic_vector(3 downto 0);

        load_done : out std_logic;
        finish : out std_logic
    );
end component;

constant CLK_PERIOD : time := 10 ns;

signal clk : std_logic := '0';
signal start : std_logic := '0';

signal N : std_logic_vector(4 downto 0) := (others => '0');
signal base_A : std_logic_vector(9 downto 0) := (others => '0');
signal base_B : std_logic_vector(9 downto 0) := (others => '0');

signal next_pair : std_logic := '0';

signal WE_A, WE_B : std_logic;
signal write_address_A : std_logic_vector(3 downto 0);
signal write_address_B : std_logic_vector(3 downto 0);

signal rom_adress : std_logic_vector(9 downto 0);
signal rom_data : std_logic_vector(31 downto 0) := (others => '0');

signal current_row : std_logic_vector(3 downto 0);
signal current_col : std_logic_vector(3 downto 0);

signal load_done, finish : std_logic;

type memory_type is array (0 to 15) of std_logic_vector(31 downto 0);

signal RF_A : memory_type := (others => (others => '0'));
signal RF_B : memory_type := (others => (others => '0'));

signal writes_A : integer := 0;
signal writes_B : integer := 0;

signal test_case : integer := 0;
signal pair_index : integer := 0;

signal observed_writes_A : integer := 0;
signal observed_writes_B : integer := 0;

signal expected_writes_A : integer := 0;
signal expected_writes_B : integer := 0;

signal sample_A_first : std_logic_vector(31 downto 0) := (others => '0');
signal sample_A_last : std_logic_vector(31 downto 0) := (others => '0');
signal sample_B_first : std_logic_vector(31 downto 0) := (others => '0');
signal sample_B_last : std_logic_vector(31 downto 0) := (others => '0');

begin

clk <= not clk after CLK_PERIOD / 2;

UUT : matrix_loader
port map (
    clk => clk,
    start => start,

    N => N,
    base_A => base_A,
    base_B => base_B,

    next_pair => next_pair,

    WE_A => WE_A,
    write_address_A => write_address_A,

    WE_B => WE_B,
    write_address_B => write_address_B,

    rom_adress => rom_adress,

    current_row => current_row,
    current_col => current_col,

    load_done => load_done,
    finish => finish
);

-- Synchronous ROM model
process(clk)
begin
    if rising_edge(clk) then
        rom_data <= std_logic_vector(
            to_unsigned(to_integer(unsigned(rom_adress)), 32)
        );
    end if;
end process;

-- Register files model
process(clk)
begin
    if rising_edge(clk) then

        if WE_A = '1' then
            RF_A(to_integer(unsigned(write_address_A))) <= rom_data;
            writes_A <= writes_A + 1;
        end if;

        if WE_B = '1' then
            RF_B(to_integer(unsigned(write_address_B))) <= rom_data;
            writes_B <= writes_B + 1;
        end if;

    end if;
end process;

process

    procedure run_case(
        constant case_number : integer;
        constant size_N : integer;
        constant addr_A : integer;
        constant addr_B : integer
    ) is

        variable initial_writes_A : integer;
        variable initial_writes_B : integer;

    begin

        wait until falling_edge(clk);

        test_case <= case_number;
        pair_index <= 0;

        N <= std_logic_vector(to_unsigned(size_N, 5));
        base_A <= std_logic_vector(to_unsigned(addr_A, 10));
        base_B <= std_logic_vector(to_unsigned(addr_B, 10));

        initial_writes_A := writes_A;
        initial_writes_B := writes_B;

        expected_writes_A <= size_N * size_N;
        expected_writes_B <= size_N * size_N * size_N;

        observed_writes_A <= 0;
        observed_writes_B <= 0;

        start <= '1';

        wait until falling_edge(clk);
        start <= '0';

        for i in 0 to size_N - 1 loop
            for j in 0 to size_N - 1 loop

                wait until load_done = '1';
                wait for 1 ns;

                pair_index <= i * size_N + j;

                sample_A_first <= RF_A(0);
                sample_A_last <= RF_A(size_N - 1);

                sample_B_first <= RF_B(0);
                sample_B_last <= RF_B(size_N - 1);

                -- Corner case: READY must hold without next_pair
                if i = 0 and j = 0 then
                    wait for 30 ns;
                end if;

                wait until falling_edge(clk);
                next_pair <= '1';

                wait until falling_edge(clk);
                next_pair <= '0';

            end loop;
        end loop;

        wait for 1 ns;

        observed_writes_A <= writes_A - initial_writes_A;
        observed_writes_B <= writes_B - initial_writes_B;

        wait until rising_edge(clk);
        wait until rising_edge(clk);
        wait for 1 ns;

    end procedure;

begin

    -- Test 1: Minimum matrix size
    run_case(1, 2, 0, 4);

    -- Test 2: Odd matrix size
    run_case(2, 3, 8, 17);

    -- Test 3: Intermediate matrix size
    run_case(3, 4, 26, 42);

    -- Test 4: Maximum matrix size
    run_case(4, 16, 58, 314);

    wait;

end process;

end Behavioral;
