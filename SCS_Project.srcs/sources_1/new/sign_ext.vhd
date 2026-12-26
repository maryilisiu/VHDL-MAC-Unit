library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity sign_ext is
  Port ( 
    input_NB: in std_logic_vector(63 downto 0);
    output_NB: out std_logic_vector(67 downto 0)
  );
end sign_ext;

architecture Behavioral of sign_ext is

begin

output_NB <= x"F" & input_NB when input_NB(63) = '1'
             else x"0" & input_NB;



end Behavioral;
