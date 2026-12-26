library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity rca_generic is
  generic(
      bus_width: integer := 64
  );
  
  Port ( 
     x : in std_logic_vector(bus_width-1 downto 0);
     y : in std_logic_vector(bus_width-1 downto 0);
     cin : in std_logic;
     
     s : out std_logic_vector(bus_width-1 downto 0);
     cout: out std_logic
  );
end rca_generic;

architecture Behavioral of rca_generic is

component full_adder is
  Port (
      x : in std_logic;
      y : in std_logic; 
      cin : in std_logic;
      
      s: out std_logic;
      cout: out std_logic
   );
end component;

signal carry: std_logic_vector (bus_width downto 0);

begin
--DOES NOT NEED A CLK SIGNAL: A COMBINATIONAL CIRCUIT, NOT A SEQUENTIAL ONE!!!
--BOTH RCA AND FA!!!
--use a for generate loop to port map each of the 64/68 full adder components
--ca un for loop
generate_FA: for i in 0 to bus_width-1 generate
      FA: full_adder port map(
          x => x(i),
          y => y(i),
          cin => carry(i),
      
          s => s(i),
          cout => carry(i+1)
      );
      
end generate generate_FA;    
      
carry(0) <= cin;     
cout<= carry(bus_width);

end Behavioral;
