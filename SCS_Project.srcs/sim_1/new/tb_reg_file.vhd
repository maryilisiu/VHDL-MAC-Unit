library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity tb_reg_file is
end tb_reg_file;

architecture Behavioral of tb_reg_file is

component reg_file is
  Port (
     clk : in std_logic;
     WE: in std_logic;
     write_address: in std_logic_vector(7 downto 0);
     write_data    : in std_logic_vector(31 downto 0);
     
     RE : in std_logic;
     read_address  : in std_logic_vector(7 downto 0);
     read_data     : out std_logic_vector(31 downto 0)
   );
end component;

signal clk : std_logic := '0';
signal WE:  std_logic := '0';
signal write_address: std_logic_vector(7 downto 0):= (others =>'0');
signal write_data :  std_logic_vector(31 downto 0) := (others =>'0');
     
signal RE :  std_logic := '0';
signal read_address : std_logic_vector(7 downto 0):= (others =>'0');
signal read_data :  std_logic_vector(31 downto 0);

constant T_clk : time := 10 ns;

begin

DUT: reg_file
port map(
    clk => clk,
     WE => WE,
     write_address => write_address,
     write_data    => write_data,
     RE => RE,
     read_address => read_address,
     read_data  => read_data
);

clk <= not clk after T_clk / 2;

process
begin 

--TEST 1: write val 5 at adrs 0
WE <= '1';
RE <= '0';
write_address <= std_logic_vector(to_unsigned(0, 8)); --select adrs
write_data <= x"00000005"; --select value to write
wait until rising_edge(clk);
wait for 1 ns;
WE <= '0';
 
 
 --TEST 2: read from adrs 0
WE <= '0';
RE <= '1';
read_address <= std_logic_vector(to_unsigned(0, 8));
wait until rising_edge(clk);
wait for 1 ns;
RE <= '0';

--Test 3: write a value <0 at adress 3
WE <= '1';
RE <= '0';
write_address <= std_logic_vector(to_unsigned(3, 8)); --select adrs
write_data <=x"FFFFFFFE"; -- -2
wait until rising_edge(clk);
wait for 1 ns;
WE <= '0';


--Test 4: read from adrs 3
WE <= '0';
RE <= '1';
read_address <= std_logic_vector(to_unsigned(3, 8));
wait until rising_edge(clk);
wait for 1 ns;
RE <= '0';


-- Test 5: Verify WE = 0 does not modify memory
RE <= '0';
WE <= '0';

write_address <= std_logic_vector(to_unsigned(0, 8));
write_data <= x"00000063"; -- 99

wait until rising_edge(clk);
wait for 1 ns;

RE <= '1';
read_address <= std_logic_vector(to_unsigned(0, 8));

 wait until rising_edge(clk);
wait for 1 ns;

-- Test 6: Verify RE = 0 holds previous output
RE <= '0';
read_address <= std_logic_vector(to_unsigned(3, 8));

wait until rising_edge(clk);
wait for 1 ns;

std.env.finish;
end process;

end Behavioral;
