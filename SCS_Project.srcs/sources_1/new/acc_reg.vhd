library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity acc_reg is
  Port ( 
     clk: in std_logic;
     acc_en: in std_logic;
     clear: in std_logic;
     sum_result : in std_logic_vector(67 downto 0);
     
     acc_result : out std_logic_vector(67 downto 0) 
  );
end acc_reg;

architecture Behavioral of acc_reg is

signal s_acc_result : std_logic_vector(67 downto 0)
    := (others => '0');

begin

acc_result <= s_acc_result;

process(clk)
begin
   
   if rising_edge(clk) then 
      if clear ='1' then
          s_acc_result <= (others =>'0');
      elsif acc_en = '1' then
          s_acc_result <= sum_result;
       end if;
   end if; 

end process;


end Behavioral;
