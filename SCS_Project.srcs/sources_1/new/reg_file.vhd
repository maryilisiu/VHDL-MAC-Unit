library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity reg_file is
  Port (
     clk : in std_logic;
     WE: in std_logic;
     write_address: in std_logic_vector(3 downto 0); --ok to represent 16 el
     write_data    : in std_logic_vector(31 downto 0); -- from ROM
     
     RE : in std_logic;
     read_address  : in std_logic_vector(3 downto 0);
     read_data     : out std_logic_vector(31 downto 0)
   );
end reg_file;

architecture Behavioral of reg_file is

-- 16 locations, each of 32 bits (16x16)
type memory_type is array (0 to 15) of
        std_logic_vector(31 downto 0);

signal mem: memory_type;

begin

process(clk)
begin
  if rising_edge(clk) then
    --write op
     if WE ='1' then
       mem(to_integer(unsigned(write_address))) <= write_data;
     end if;
     
    --read op
     if RE ='1' then 
       read_data <= mem(to_integer(unsigned(read_address)));
     end if;
  end if;    
end process;

end Behavioral;
