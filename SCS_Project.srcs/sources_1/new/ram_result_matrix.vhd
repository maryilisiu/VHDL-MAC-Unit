library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity ram_result_matrix is
  Port (
      clk: in std_logic;
      WE: in std_logic;
      write_address : in std_logic_vector(7 downto 0);
      write_data : in std_logic_vector(67 downto 0);
      
      RE : in std_logic;
      read_address : in std_logic_vector(7 downto 0);
      read_data : out std_logic_vector(67 downto 0)  
        
   );
end ram_result_matrix;

architecture Behavioral of ram_result_matrix is

type ram_type is array (0 to 255) of std_logic_vector(67 downto 0);
signal ram : ram_type;

signal s_read_data : std_logic_vector(67 downto 0)
    := (others => '0');

begin

read_data <= s_read_data;

process(clk)
begin

  if rising_edge(clk) then
     if WE = '1' then
         RAM(to_integer(unsigned(write_address))) <= write_data;
     end if;
     
     if RE = '1' then
         s_read_data <= RAM(to_integer(unsigned(read_address)));
     end if;
     
  end if; 

end process;


end Behavioral;
