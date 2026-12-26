library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity full_adder is
  Port (
      x : in std_logic;
      y : in std_logic; 
      cin : in std_logic;
      
      s: out std_logic;
      cout: out std_logic
   );
end full_adder;

architecture Behavioral of full_adder is

begin
 
   s <= x xor y xor cin;
   cout <= (x and y) or ((x or y) and cin);

end Behavioral;
