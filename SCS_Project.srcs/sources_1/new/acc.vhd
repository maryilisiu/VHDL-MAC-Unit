library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity acc is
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
end acc;

architecture Behavioral of acc is

--  COMPONENTS

component acc_CU is
  Port (
      clk: in std_logic; 
      start : in std_logic;
      steps: in std_logic_vector(4 downto 0);
      product_valid : in std_logic;
      
      acc_en: out std_logic;
      acc_clear: out std_logic;
      acc_done : out std_logic;
      current_step : out std_logic_vector(4 downto 0)
   );
end component; 

component acc_arithmetic is
  Port (
      product: in std_logic_vector(63 downto 0);
      acc_feedback : in std_logic_vector(67 downto 0);
      acc_sum: out std_logic_vector(67 downto 0)
   );
end component; 

component acc_reg is
  Port ( 
     clk: in std_logic;
     acc_en: in std_logic;
     clear: in std_logic;
     sum_result : in std_logic_vector(67 downto 0);
     
     acc_result : out std_logic_vector(67 downto 0) 
  );
end component ;


--SIGNALS
signal s_en: std_logic;
signal s_clear:std_logic;
signal done: std_logic;
signal s_current_step:std_logic_vector(4 downto 0);

signal intermediar_sum: std_logic_vector(67 downto 0);
signal acc_reg_result:std_logic_vector(67 downto 0);


begin

acc_done <= done;
current_step <= s_current_step;
acc_result <= acc_reg_result;



--INSTANTIERI
ACC_CU_INST: acc_CU port map(
      clk => clk, 
      start => start,
      steps => steps,
      product_valid => product_valid,
      
      acc_en => s_en,
      acc_clear => s_clear,
      acc_done => done,
      current_step => s_current_step
);

ACC_ARITHMETIC_INST: acc_arithmetic port map(
      product => product,
      acc_feedback => acc_reg_result,
      acc_sum => intermediar_sum
);

ACC_REG_INST: acc_reg port map(
     clk => clk,
     acc_en => s_en,
     clear => s_clear,
     sum_result => intermediar_sum,
     
     acc_result => acc_reg_result
);

  
 


end Behavioral;
