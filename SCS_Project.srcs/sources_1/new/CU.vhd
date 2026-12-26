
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
     
     
    --BANK control
    read_bank: out std_logic;
    write_bank: out std_logic;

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
    WAIT_BANK,
    START_ACC,
    START_MULT,
    PREFETCH_NEXT,
    WAIT_MULT,
    CHECK_ACC,
    WRITE_RESULT,
    FINISHED_WAIT_RELEASE,
    FINISHED
);

signal state : state_type := IDLE;
signal s_result_address : std_logic_vector(7 downto 0):= (others => '0');

signal valid_position : std_logic;
signal selected_address : std_logic_vector(7 downto 0);

--det cate inmultiri am pornit deja in cadrul dot product ului curecnt
signal issued_count : unsigned(4 downto 0) := (others => '0');

--La inceput: matrix loader incarca in Bank0,
--apoi cat timp se fac calculele cu el din Bank0, incarcam in Bank1
signal s_read_bank : std_logic := '0';
signal s_write_bank : std_logic := '0';

--Indicates the last element of matrix C
signal last_pair : std_logic := '0';

--LE FACEM INDEPENDENTE UNA DE ALTA PT EFICIENTA
--issued_count: Numarul de inmultiri pornite
--acc_curr_step: Numrul de produse acumulate

--de exp cat timp facem A0*B0
--am pornit prima inmultire => issued_count = 1
--inca nu am acumulat nimic => acc_curr_step = 0
-- incepem sa citim urm operanzi => curr_reg_poz = 1

begin

read_bank <= s_read_bank;
write_bank <= s_write_bank;

--adresa urmatorilor operanzi care trebuie cititi
curr_reg_poz <= std_logic_vector(issued_count(3 downto 0));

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


result_matrix_wr_adrs <= s_result_address;
result_matrix_rd_adrs <= selected_address;

matrix_loader_start <= '1' when state = START_LOADER else '0';

matrix_loader_next_pair <= '1'
    when state = START_ACC
    and matrix_loader_load_done = '1'
    else '0';

regA_read <= '1' when state = START_ACC--incepe un nou dot product
                 or (state = PREFETCH_NEXT and issued_count < unsigned(N))--multiplicatorul este deja pornit si citim urm pereche
                 else '0';

regB_read <= '1' when state = START_ACC
                 or (state = PREFETCH_NEXT and issued_count < unsigned(N))
                 else '0';

start_mul <= '1' when state = START_MULT else '0';

acc_start <= '1' when state = START_ACC else '0';
acc_product_valid <= '1' when state = WAIT_MULT and done_mul = '1'
                         else '0';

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
             s_read_bank <= '0';
             s_write_bank <= '0';

             last_pair <= '0';
             issued_count <= (others => '0');

             state <= START_LOADER;
          end if;

       when START_LOADER =>
            state <= WAIT_BANK;

       when WAIT_BANK =>
            if matrix_loader_load_done = '1' then--am terminat de scris datele pt 1 dot product
                --The loaded bank becomes the active read bank
                --citim din cel in care am scris last time(fie el 0 sau 1)
                s_read_bank <= s_write_bank;
                --The other bank becomes available for loading
                --urmeaza sa scriem in cel in care nu am scris ultima data
                --cel in care am scris ultima data este citit
                s_write_bank <= not s_write_bank;
                
                issued_count <= (others => '0');
                
                --Save the address of the current result
                s_result_address <= std_logic_vector(
                    to_unsigned(
                        to_integer(unsigned(matrix_loader_curr_row)) *
                        to_integer(unsigned(N)) +
                        to_integer(unsigned(matrix_loader_curr_col)),
                        8
                    )
                );
                
                 --Check if this is the last result element
                 if unsigned(matrix_loader_curr_row) = unsigned(N) - 1
                   and unsigned(matrix_loader_curr_col) = unsigned(N) - 1 
                 then
                   last_pair <= '1';
                 else 
                   last_pair <= '0';
                 end if;
                 
                 state <= START_ACC;
                 
               end if;    

       when START_ACC =>
            --start accumulator and read the 1st operands
            --and request loading of the next bank
            state <= START_MULT;

       when START_MULT  =>
            --Start the multiplication using the loaded operands
            issued_count <= issued_count + 1;
            state <= PREFETCH_NEXT;

       when PREFETCH_NEXT  =>--suprapunere, citesc urm operanzi cat timp astept sa se inmulteasca cei precedenti
             --Load the next operands during multiplication
            state <= WAIT_MULT;


       when WAIT_MULT =>
            if done_mul = '1' then
               --The current product is sent to the accumulator
               if issued_count = unsigned(N) then
                  state <= CHECK_ACC;
               else
                  --The next operands are already available
                  state <= START_MULT;
               end if;
            end if;

       when CHECK_ACC =>
            if acc_done = '1' then
               state <= WRITE_RESULT;
            end if;

       when WRITE_RESULT =>
          if last_pair = '1' then
            state <= FINISHED_WAIT_RELEASE;
          else
            state <= WAIT_BANK;
          end if;    

       when FINISHED_WAIT_RELEASE =>
            if start = '0' then
                state <= FINISHED;
            end if;

       when FINISHED =>
            if start = '1' then
                s_read_bank <= '0';
                s_write_bank <= '0';

                last_pair <= '0';
                issued_count <= (others => '0');
                state <= START_LOADER;
            end if;

     end case;
  end if;

end process;


end Behavioral;
