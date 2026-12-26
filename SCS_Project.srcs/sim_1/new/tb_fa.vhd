library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity tb_fa is
end tb_fa;

architecture Behavioral of tb_fa is

component full_adder is
  Port (
      x : in std_logic;
      y : in std_logic; 
      cin : in std_logic;
      
      s: out std_logic;
      cout: out std_logic
   );
end component;

signal x : std_logic;
signal y : std_logic; 
signal cin : std_logic;
      
signal s: std_logic;
signal cout: std_logic;

begin

DUT: full_adder
port map(
    x => x,
    y => y,
    cin => cin,
    s => s,
    cout => cout
);


process
begin

--Test 1 x=0, y=0 cin ==0
    x <= '0';
    y <= '0';
    cin <= '0';
    wait for 10 ns;
    
--Test 2 x=0, y=0 cin==1
    x <= '0';
    y <= '0';
    cin <= '1';
    wait for 10 ns;
    
--Test 3 x=0, y=1 cin==0
    x <= '0';
    y <= '1';
    cin <= '0';
    wait for 10 ns;          

--Test 4 x=0, y=1 cin==1
    x <= '0';
    y <= '1';
    cin <= '1';
    wait for 10 ns;  
    
--Test 5 x=1, y=0 cin==0
    x <= '1';
    y <= '0';
    cin <= '0';
    wait for 10 ns;
    
    
--Test 6 x=1, y=0 cin==1
    x <= '1';
    y <= '0';
    cin <= '1';
    wait for 10 ns;        
 
 --Test 7 x=1, y=1 cin==0
    x <= '1';
    y <= '1';
    cin <= '0';
    wait for 10 ns;  
    
  --Test 7 x=1, y=1 cin==1
    x <= '1';
    y <= '1';
    cin <= '1';
    wait for 10 ns;   

wait;     
end process;


end Behavioral;
