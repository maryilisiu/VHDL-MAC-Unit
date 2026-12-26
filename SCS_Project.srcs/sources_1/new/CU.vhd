
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity CU is
  Port (
     clk: in std_logic;
     start: in std_logic;
     N : in std_logic_vector(4 downto 0);
     done: out std_logic;

     --ce element din matricea rezultat selectam pt a afisa
     --se ia de la switchuri
     row_sel : in std_logic_vector(3 downto 0);
     col_sel : in std_logic_vector(3 downto 0);

    --Matrix_loader control signals
     matrix_loader_curr_row: in std_logic_vector(3 downto 0);--spune unde sa scriu rezultatul in C
     matrix_loader_curr_col: in std_logic_vector(3 downto 0);
     matrix_loader_load_done: in std_logic;--1 dot product
     matrix_loader_finish: in std_logic;--toata matricea rezultat

     matrix_loader_start: out std_logic;
     matrix_loader_next_pair: out std_logic;--zice la matrix loader sa loaduiasca next pair of row col


   --Reg_A and Reg_B control signals
    regA_read: out std_logic;
    regB_read: out std_logic;
    curr_reg_poz: out std_logic_vector(3 downto 0);--ce elem citesc din regA si regB


   --Multiplier control signals
    start_mul: out std_logic;
    done_mul: in std_logic;

   --Acc control signals
    acc_start: out std_logic;
    acc_product_valid:out std_logic;
    acc_done: in std_logic;
    acc_curr_step: in std_logic_vector(4 downto 0);


   --Result_ram control signals
    result_matrix_WE:out std_logic;
    result_matrix_wr_adrs: out std_logic_vector(7 downto 0);

    result_matrix_RE : out std_logic;
    result_matrix_rd_adrs : out std_logic_vector(7 downto 0)
  );
end CU;

architecture Behavioral of CU is

type state_type is(
    IDLE,
    START_LOADER,
    WAIT_LOADER,
    START_ACC,
    READ_REG_A_B,
    WAIT_REG,
    START_MULT,
    WAIT_MULT,
    ACCUMULATE,
    CHECK_ACC,
    WRITE_RESULT,
    NEXT_PAIR,
    WAIT_LOAD_DROP,
    WAIT_NEXT_PAIR,
    FINISHED_WAIT_RELEASE,
    FINISHED
);

signal state : state_type := IDLE;
signal s_result_address : std_logic_vector(7 downto 0);

signal valid_position : std_logic;
signal selected_address : std_logic_vector(7 downto 0);

begin

curr_reg_poz <= acc_curr_step(3 downto 0);

valid_position <= '1'
    when unsigned(row_sel) < unsigned(N)
     and unsigned(col_sel) < unsigned(N)
    else '0';


selected_address <= std_logic_vector(
    to_unsigned(
        to_integer(unsigned(row_sel)) *
        to_integer(unsigned(N)) +
        to_integer(unsigned(col_sel)),
        8
    )
);

s_result_address <= std_logic_vector(
    to_unsigned(
        to_integer(unsigned(matrix_loader_curr_row)) *
        to_integer(unsigned(N)) +
        to_integer(unsigned(matrix_loader_curr_col)),
        8
    )
);

result_matrix_wr_adrs <= s_result_address;
result_matrix_rd_adrs <= selected_address;

matrix_loader_start <= '1' when state = START_LOADER else '0';

matrix_loader_next_pair <= '1'
    when state = NEXT_PAIR
    and matrix_loader_load_done = '1'
    and matrix_loader_finish = '0'
    else '0';

regA_read <= '1' when state = READ_REG_A_B else '0';
regB_read <= '1' when state = READ_REG_A_B else '0';

start_mul <= '1' when state = START_MULT else '0';

acc_start <= '1' when state = START_ACC else '0';
acc_product_valid <= '1' when state = ACCUMULATE else '0';

result_matrix_WE <= '1' when state = WRITE_RESULT else '0';

done <= '1'
    when state = FINISHED_WAIT_RELEASE or state = FINISHED
    else '0';

result_matrix_RE <= '1'
    when (state = FINISHED_WAIT_RELEASE or state = FINISHED)
    and valid_position = '1'
    else '0';


process(clk)
begin

  if rising_edge(clk) then
     case state is

       when IDLE =>
          if start = '1' then
             state <= START_LOADER;
          end if;

       when START_LOADER =>
            state <= WAIT_LOADER;

       when WAIT_LOADER =>
            if matrix_loader_finish = '1' then
                state <= FINISHED_WAIT_RELEASE;
            elsif matrix_loader_load_done = '1' then
                state <= START_ACC;
            end if;

       when START_ACC =>
            state <= READ_REG_A_B;

       when READ_REG_A_B =>
            state <= WAIT_REG;

       when WAIT_REG =>
            state <= START_MULT;

       when START_MULT =>
            state <= WAIT_MULT;

       when WAIT_MULT =>
            if done_mul = '1' then
               state <= ACCUMULATE;
            end if;

       when ACCUMULATE =>
            state <= CHECK_ACC;

       when CHECK_ACC =>
            if acc_done = '1' then
               state <= WRITE_RESULT;
            else
               state <= READ_REG_A_B;
            end if;

       when WRITE_RESULT =>
            state <= NEXT_PAIR;

       when NEXT_PAIR =>
            state <= WAIT_LOAD_DROP;

       when WAIT_LOAD_DROP =>
            if matrix_loader_finish = '1' then
                state <= FINISHED_WAIT_RELEASE;
            elsif matrix_loader_load_done = '0' then
                state <= WAIT_NEXT_PAIR;
            end if;

       when WAIT_NEXT_PAIR =>
            if matrix_loader_finish = '1' then
                state <= FINISHED_WAIT_RELEASE;
            elsif matrix_loader_load_done = '1' then
                state <= START_ACC;
            end if;

       when FINISHED_WAIT_RELEASE =>
            if start = '0' then
                state <= FINISHED;
            end if;

       when FINISHED =>
            if start = '1' then
                state <= START_LOADER;
            end if;

     end case;
  end if;

end process;


end Behavioral;
