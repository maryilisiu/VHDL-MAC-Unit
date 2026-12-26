library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity banked_reg_file is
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
end banked_reg_file;

architecture Behavioral of banked_reg_file is

component reg_file is
  Port (
     clk : in std_logic;
     WE: in std_logic;
     write_address: in std_logic_vector(3 downto 0); --ok to represent 16 el
     write_data    : in std_logic_vector(31 downto 0); -- from ROM
     
     RE : in std_logic;
     read_address  : in std_logic_vector(3 downto 0);
     read_data     : out std_logic_vector(31 downto 0)
   );
end component; 


signal WE_0, WE_1 : std_logic;
signal RE_0, RE_1 : std_logic;

signal read_data_0 : std_logic_vector(31 downto 0);
signal read_data_1 : std_logic_vector(31 downto 0);

begin

--SELECT BANK FOR WRITING
WE_0 <= WE when write_bank = '0' else '0';
WE_1 <= WE when write_bank = '1' else '0';

--SELECT BANK FOR READING
RE_0 <= RE when read_bank = '0' else '0';
RE_1 <= RE when read_bank = '1' else '0';


--Select the output of the active bank
--din care scoatem rezultatul din care am citit
read_data <= read_data_0 when read_bank = '0'
             else read_data_1;
             
             
             
BANK_0: reg_file port map(
     clk => clk,
     WE => WE_0,
     write_address => write_address,
     write_data => write_data,
     
     RE => RE_0,
     read_address => read_address,
     read_data => read_data_0
);  


BANK_1: reg_file port map(
     clk => clk,
     WE => WE_1,
     write_address => write_address,
     write_data => write_data,
     
     RE => RE_1,
     read_address => read_address,
     read_data => read_data_1
);            

end Behavioral;
