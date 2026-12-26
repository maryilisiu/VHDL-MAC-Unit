
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity acc_CU is
  Port (
      clk: in std_logic; 
      start : in std_logic;
      steps: in std_logic_vector(4 downto 0);
      product_valid : in std_logic;
      
      acc_en: out std_logic;--enable to write in acc_reg
      acc_clear: out std_logic;--tot pt acc_reg
      acc_done : out std_logic;
      current_step : out std_logic_vector(4 downto 0)--pasul actual din dot product
   );
end acc_CU;

architecture Behavioral of acc_CU is

type state_type is (
    IDLE,
    CLEAR_ACC,
    ACCUMULATE,
    FINISHED
);

signal state : state_type := IDLE;
signal s_cnt: std_logic_vector(4 downto 0):=(others =>'0');

begin

current_step <= std_logic_vector(s_cnt);

acc_clear <= '1' when state = CLEAR_ACC else '0';
acc_en <='1' when state = ACCUMULATE and product_valid = '1' else '0';
acc_done <='1' when state = FINISHED else '0';


process(clk)
begin

  if rising_edge(clk) then
     case state is
     
        when IDLE =>
           if start ='1' then --incepe un nou dot product
              s_cnt <= (others => '0');
              state <= CLEAR_ACC;
           end if;
           
        when CLEAR_ACC =>
              state <= ACCUMULATE;
              
        when ACCUMULATE =>       
           if product_valid ='1' then
              s_cnt <= std_logic_vector(unsigned (s_cnt) + 1);
              if s_cnt =std_logic_vector( unsigned(steps) - 1) then
                    state <= FINISHED;
              end if;
           end if;
           
        when FINISHED =>--adica am terminat un intreg dot product dintr un row si un col
            if start = '0' then
                state <= IDLE;
            end if;   
              
     end case;
  end if; 


end process;


end Behavioral;
