
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_top_model_new is
end tb_top_model_new;

architecture Behavioral of tb_top_model_new is

component top_model is
  Port (
     clk : in std_logic;
     start : in std_logic;
     test_sel : in std_logic_vector(1 downto 0);

     row_sel : in std_logic_vector(3 downto 0);
     col_sel : in std_logic_vector(3 downto 0);
     bit_group : in std_logic_vector(2 downto 0);

     done : out std_logic;
     led : out std_logic_vector(15 downto 0)
  );
end component;

component rom_matrices is
  Port (
     clk : in std_logic;
     addrs : in std_logic_vector(9 downto 0);
     data_out : out std_logic_vector(31 downto 0)
  );
end component;

type matrix_type is array (0 to 15, 0 to 15)
    of signed(31 downto 0);

constant CLK_PERIOD : time := 10 ns;

signal clk : std_logic := '0';
signal start : std_logic := '0';
signal test_sel : std_logic_vector(1 downto 0) := "00";

signal row_sel : std_logic_vector(3 downto 0) := (others => '0');
signal col_sel : std_logic_vector(3 downto 0) := (others => '0');
signal bit_group : std_logic_vector(2 downto 0) := (others => '0');

signal done : std_logic;
signal led : std_logic_vector(15 downto 0);

signal rom_addr_ref : std_logic_vector(9 downto 0) := (others => '0');
signal rom_data_ref : std_logic_vector(31 downto 0);

signal test_case : integer := 0;
signal checked_elements : integer := 0;
signal mismatch_count : integer := 0;
signal timeout_count : integer := 0;
signal completed_tests : integer := 0;

signal expected_result : std_logic_vector(67 downto 0) := (others => '0');
signal obtained_result : std_logic_vector(67 downto 0) := (others => '0');

begin

clk <= not clk after CLK_PERIOD / 2;

UUT: top_model port map (
    clk => clk,
    start => start,
    test_sel => test_sel,

    row_sel => row_sel,
    col_sel => col_sel,
    bit_group => bit_group,

    done => done,
    led => led
);

ROM_REFERENCE: rom_matrices port map (
    clk => clk,
    addrs => rom_addr_ref,
    data_out => rom_data_ref
);

process

    procedure read_rom(
        constant address_value : in integer;
        variable data_value : out signed(31 downto 0)
    ) is
    begin
        wait until falling_edge(clk);
        rom_addr_ref <= std_logic_vector(
            to_unsigned(address_value, 10)
        );

        wait until rising_edge(clk);
        wait for 1 ns;

        data_value := signed(rom_data_ref);
    end procedure;


    procedure run_case(
        constant case_number : in integer;
        constant selector : in integer;
        constant size_N : in integer;
        constant addr_A : in integer;
        constant addr_B : in integer
    ) is

        variable matrix_A : matrix_type;
        variable matrix_B : matrix_type;

        variable rom_value : signed(31 downto 0);
        variable multiplication : signed(63 downto 0);
        variable expected_sum : signed(67 downto 0);

        variable obtained_value : std_logic_vector(67 downto 0);

        variable errors : integer := 0;
        variable checked : integer := 0;

    begin

        test_case <= case_number;
        checked_elements <= 0;
        mismatch_count <= 0;

        wait until falling_edge(clk);
        test_sel <= std_logic_vector(to_unsigned(selector, 2));

        -- Read reference matrices from ROM
        for i in 0 to size_N - 1 loop
            for j in 0 to size_N - 1 loop
                read_rom(addr_A + i * size_N + j, rom_value);
                matrix_A(i, j) := rom_value;
            end loop;
        end loop;

        for i in 0 to size_N - 1 loop
            for j in 0 to size_N - 1 loop
                read_rom(addr_B + i * size_N + j, rom_value);
                matrix_B(i, j) := rom_value;
            end loop;
        end loop;

        -- Start the complete MAC system
        wait until falling_edge(clk);
        start <= '1';

        wait until falling_edge(clk);
        start <= '0';

        -- Wait for complete matrix multiplication
        wait until done = '1' for 5 ms;

        if done = '1' then

            -- Read and verify every result element
            for i in 0 to size_N - 1 loop
                for j in 0 to size_N - 1 loop

                    expected_sum := (others => '0');

                    for k in 0 to size_N - 1 loop
                        multiplication := matrix_A(i, k) * matrix_B(k, j);
                        expected_sum := expected_sum +
                            resize(multiplication, 68);
                    end loop;

                    expected_result <= std_logic_vector(expected_sum);

                    wait until falling_edge(clk);

                    row_sel <= std_logic_vector(to_unsigned(i, 4));
                    col_sel <= std_logic_vector(to_unsigned(j, 4));

                    -- RAM synchronous read
                    wait until rising_edge(clk);
                    wait for 1 ns;

                    obtained_value := (others => '0');

                    -- Read all 68 bits through LED groups
                    for g in 0 to 4 loop

                        bit_group <= std_logic_vector(to_unsigned(g, 3));
                        wait for 1 ns;

                        case g is

                            when 0 =>
                                obtained_value(14 downto 0) :=
                                    led(14 downto 0);

                            when 1 =>
                                obtained_value(29 downto 15) :=
                                    led(14 downto 0);

                            when 2 =>
                                obtained_value(44 downto 30) :=
                                    led(14 downto 0);

                            when 3 =>
                                obtained_value(59 downto 45) :=
                                    led(14 downto 0);

                            when 4 =>
                                obtained_value(67 downto 60) :=
                                    led(7 downto 0);

                            when others =>
                                null;

                        end case;

                    end loop;

                    obtained_result <= obtained_value;

                    checked := checked + 1;
                    checked_elements <= checked;

                    if obtained_value /= std_logic_vector(expected_sum) then
                        errors := errors + 1;
                    end if;

                    mismatch_count <= errors;

                end loop;
            end loop;

            completed_tests <= completed_tests + 1;

        else

            timeout_count <= timeout_count + 1;

        end if;

        wait for 20 ns;

    end procedure;

begin

    -- Test 1: Minimum matrix size 2x2
    run_case(1, 0, 2, 0, 4);

    -- Test 2: Odd matrix size 3x3
   -- run_case(2, 1, 3, 8, 17);

    -- Test 3: Intermediate matrix size 4x4
   -- run_case(3, 2, 4, 26, 42);

    -- Test 4: Maximum matrix size 16x16
--    run_case(4, 3, 16, 58, 314);

    wait;

end process;

end Behavioral;
