library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top_model is
  Port (
     clk: in std_logic;
     start: in std_logic;
     test_sel : in std_logic_vector(1 downto 0);
     
     --basys 3 switches 
     row_sel : in std_logic_vector(3 downto 0);
     col_sel : in std_logic_vector(3 downto 0);
     bit_group : in std_logic_vector(2 downto 0);
     
     --output leds
     done : out std_logic;
     led : out std_logic_vector(15 downto 0)
   );
end top_model;

architecture Behavioral of top_model is

--COMPONENTS

component test_config is
  Port ( 
      test_sel : in std_logic_vector(1 downto 0);
      N : out std_logic_vector(4 downto 0);
      base_A: out std_logic_vector(9 downto 0);
      base_B: out std_logic_vector(9 downto 0)
  );
end component; 

component matrix_loader is
  Port ( 
     clk : in std_logic;
     start : in std_logic;
     
     N : in std_logic_vector(4 downto 0); --matrix size
     --the starting position from the ROM of 
     base_A : in std_logic_vector(9 downto 0);
     base_B : in std_logic_vector(9 downto 0);
     
     next_pair : in std_logic; -- se activeaza numa dupa ce am scris rezultatul MAC pe poz matricii C
     
     WE_A: out std_logic;
     write_address_A: out std_logic_vector(3 downto 0);
     
     WE_B: out std_logic;
     write_address_B: out std_logic_vector(3 downto 0);
     
     --rom_adress ii spune lui rom de la ce adresa sa citeasca
     rom_adress: out std_logic_vector(9 downto 0);
     
     --zic unde scriu in C, adica adresele
     current_row : out std_logic_vector(3 downto 0);
     current_col : out std_logic_vector(3 downto 0);
     
     load_done : out std_logic;
     finish : out std_logic  
  );
end component;

component rom_matrices is
  Port (
     clk: in std_logic;
     addrs: in std_logic_vector(9 downto 0);
     data_out: out std_logic_vector(31 downto 0)
   );
end component;  

component banked_reg_file is
  Port (
    clk: in std_logic;
    
    write_bank: in std_logic;
    read_bank: in std_logic;
    
    WE : in std_logic;
    write_address : in std_logic_vector(3 downto 0);
    write_data : in std_logic_vector(31 downto 0);
    
    RE : in std_logic;
    read_address : in std_logic_vector(3 downto 0);
    read_data : out std_logic_vector(31 downto 0)
   );
end component; 


component shift_add_multiplier is
  Port ( 
       clk : in std_logic;
       start : in std_logic;
         
       X: in std_logic_vector(31 downto 0);
       Y: in std_logic_vector(31 downto 0);
       product: out std_logic_vector(63 downto 0);
       
       done : out std_logic
  );
end component;

component acc is
  Port (
      clk: in std_logic; 
      start : in std_logic;
      steps: in std_logic_vector(4 downto 0);
      product_valid : in std_logic;
      product: in std_logic_vector(63 downto 0);
      
      acc_done : out std_logic;
      current_step : out std_logic_vector(4 downto 0);
      acc_result: out std_logic_vector(67 downto 0)
   );
end component;


component ram_result_matrix is
  Port (
      clk: in std_logic;
      WE: in std_logic;
      write_address : in std_logic_vector(7 downto 0);
      write_data : in std_logic_vector(67 downto 0);
      
      RE : in std_logic;
      read_address : in std_logic_vector(7 downto 0);
      read_data : out std_logic_vector(67 downto 0)  
        
   );
end component;


component result_display is
  Port ( 
      done : in std_logic;
      bit_group : in std_logic_vector(2 downto 0);
      result_read_data : in std_logic_vector(67 downto 0);
      led : out std_logic_vector(15 downto 0)
  );
end component; 


component CU is
  Port (
     clk: in std_logic;
     start: in std_logic;
     N : in std_logic_vector(4 downto 0);
     done: out std_logic;

     --ce element din matricea rezultat selectam pt a afisa
     row_sel : in std_logic_vector(3 downto 0);
     col_sel : in std_logic_vector(3 downto 0);

     --Matrix_loader control signals
     matrix_loader_curr_row: in std_logic_vector(3 downto 0);
     matrix_loader_curr_col: in std_logic_vector(3 downto 0);
     matrix_loader_load_done: in std_logic;
     matrix_loader_finish: in std_logic;

     matrix_loader_start: out std_logic;
     matrix_loader_next_pair: out std_logic;


     --Bank control signals
     read_bank : out std_logic;
     write_bank : out std_logic;


     --Reg_A and Reg_B control signals
     regA_read: out std_logic;
     regB_read: out std_logic;
     curr_reg_poz: out std_logic_vector(3 downto 0);


     --Multiplier control signals
     start_mul: out std_logic;
     done_mul: in std_logic;


     --Acc control signals
     acc_start: out std_logic;
     acc_product_valid: out std_logic;
     acc_done: in std_logic;
     acc_curr_step: in std_logic_vector(4 downto 0);


     --Result_ram control signals
     result_matrix_WE: out std_logic;
     result_matrix_wr_adrs: out std_logic_vector(7 downto 0);

     result_matrix_RE: out std_logic;
     result_matrix_rd_adrs: out std_logic_vector(7 downto 0)
  );
end component;   



--ROM SIGNALS
signal rom_adress: std_logic_vector(9 downto 0);
signal rom_data : std_logic_vector (31 downto 0);

--TEST CONFIG SIGNALS
signal N : std_logic_vector(4 downto 0);
signal base_A, base_B : std_logic_vector(9 downto 0);

--BANK SIGNALS
signal read_bank : std_logic;
signal write_bank : std_logic;


--REG FILE WRITE SIGNALS
signal WE_A, WE_B: std_logic;
signal write_address_A: std_logic_vector(3 downto 0);
signal write_address_B: std_logic_vector(3 downto 0);

--REG FILE READ SIGNALS
signal RE_A, RE_B : std_logic;
signal curr_reg_poz : std_logic_vector(3 downto 0);
signal operand_A : std_logic_vector(31 downto 0);
signal operand_B : std_logic_vector(31 downto 0);


--Matrix Loader Signals
signal curr_row: std_logic_vector(3 downto 0);
signal curr_col: std_logic_vector(3 downto 0);
signal load_done: std_logic;
signal load_finish: std_logic;
signal loader_start : std_logic;
signal next_pair : std_logic;


-- MULTIPLIER SIGNALS
signal start_mul: std_logic;
signal done_mul: std_logic;
signal product: std_logic_vector(63 downto 0);


-- ACCUMULATOR SIGNALS
signal start_acc: std_logic;
signal product_valid: std_logic;
signal acc_done: std_logic;
signal current_step: std_logic_vector(4 downto 0); 
signal acc_result: std_logic_vector(67 downto 0);


-- RESULT RAM SIGNALS
signal result_WE : std_logic;
signal result_wr_adrs : std_logic_vector(7 downto 0);
signal result_RE : std_logic;
signal result_rd_adrs : std_logic_vector(7 downto 0);
signal result_read_data : std_logic_vector(67 downto 0);


-- MAIN CU SIGNALS
signal s_done : std_logic;

      
begin

done <= s_done;

--imitializations

TEST_CONFIG_INST: test_config port map(
      test_sel => test_sel,
      N => N,
      base_A => base_A,
      base_B => base_B
);

ROM_inst: rom_matrices port map(
       clk => clk,
       addrs => rom_adress,
       data_out => rom_data
);

MATRIX_LOADER_INST: matrix_loader port map(
     clk => clk,
     start => loader_start,
     N => N,
     base_A => base_A,
     base_B => base_B,
     next_pair => next_pair,
     WE_A => WE_A,
     write_address_A => write_address_A,
     WE_B => WE_B,
     write_address_B => write_address_B,
     rom_adress => rom_adress,
     current_row => curr_row,
     current_col => curr_col,
     
     load_done => load_done,
     finish => load_finish
);


BANKED_REG_A: banked_reg_file port map(
    clk=> clk,
    
    write_bank => write_bank,
    read_bank => read_bank,
    
    WE => WE_A,
    write_address => write_address_A,
    write_data => rom_data,
    
    RE => RE_A,
    read_address => curr_reg_poz,
    read_data => operand_A
);


BANKED_REG_B: banked_reg_file port map(
    clk=> clk,
    
    write_bank => write_bank,
    read_bank => read_bank,
    
    WE => WE_B,
    write_address => write_address_B,
    write_data => rom_data,
    
    RE => RE_B,
    read_address => curr_reg_poz,
    read_data => operand_B
);


MULTIPLIER_INST: shift_add_multiplier port map(
    clk => clk,
    start => start_mul,
    X => operand_A,
    Y => operand_B,
    product => product,
    done => done_mul
);

ACC_INST: acc port map (
      clk => clk,
      start => start_acc,
      steps => N,
      product_valid => product_valid,
      product => product,
      acc_done => acc_done,
      current_step => current_step,
      acc_result => acc_result
);

RESULT_RAM_INST: ram_result_matrix port map (
      clk => clk,
      WE => result_WE,
      write_address => result_wr_adrs, 
      write_data => acc_result,
      RE => result_RE,
      read_address => result_rd_adrs, 
      read_data => result_read_data
);

RESULT_DISPLAY_INST: result_display port map ( 
      done => s_done,
      bit_group => bit_group,
      result_read_data => result_read_data,
      led => led
);

CU_INST: CU port map( 
     clk => clk,
     start => start,
     N => N,
     done => s_done,
     row_sel => row_sel,
     col_sel => col_sel,
  
    --Matrix_loader control signals
     matrix_loader_curr_row => curr_row,
     matrix_loader_curr_col => curr_col,
     matrix_loader_load_done => load_done,
     matrix_loader_finish => load_finish,
     matrix_loader_start => loader_start,
     matrix_loader_next_pair => next_pair,
     
     --Bank control signals
      read_bank => read_bank,
      write_bank => write_bank,
     
   --Reg_A and Reg_B control signals 
    regA_read => RE_A,
    regB_read => RE_B,
    curr_reg_poz => curr_reg_poz,
    
    
   --Multiplier control signals
    start_mul => start_mul,
    done_mul => done_mul,
    
   --Acc control signals
    acc_start => start_acc,
    acc_product_valid => product_valid,
    acc_done => acc_done,
    acc_curr_step => current_step,
    
   
   --Result_ram control signals
    result_matrix_WE => result_WE,
    result_matrix_wr_adrs => result_wr_adrs,
    result_matrix_RE => result_RE,
    result_matrix_rd_adrs => result_rd_adrs
);

end Behavioral;