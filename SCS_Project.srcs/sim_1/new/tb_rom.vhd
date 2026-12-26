library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library STD;
use STD.ENV.ALL;

entity tb_rom is
end tb_rom;

architecture Behavioral of tb_rom is

--component to test
component rom_matrices is
  Port (
     clk: in std_logic;
     addrs: in std_logic_vector(9 downto 0);
     data_out: out std_logic_vector(31 downto 0)
   );
end component;

--tb signals
signal clk: std_logic := '0';
signal addrs: std_logic_vector(9 downto 0) := (others => '0');
signal data_out : std_logic_vector(31 downto 0);

--clk period = 10 ns
constant T_clk: time :=10 ns;

 -- Arrays for storing the matrices
    type matrix_2x2 is array (0 to 3) of
        std_logic_vector(31 downto 0);

    type matrix_3x3 is array (0 to 8) of
        std_logic_vector(31 downto 0);

    type matrix_4x4 is array (0 to 15) of
        std_logic_vector(31 downto 0);

    type matrix_16x16 is array (0 to 255) of
        std_logic_vector(31 downto 0);
        
  -- Eight matrices
   signal matrix_A1, matrix_B1 : matrix_2x2;
   signal matrix_A2, matrix_B2 : matrix_3x3;
   signal matrix_A3, matrix_B3 : matrix_4x4;
   signal matrix_A4, matrix_B4 : matrix_16x16;      

begin

--inst rom
DUT: rom_matrices
port map(
     clk => clk,
     addrs => addrs,
     data_out => data_out
);

--clk generation => face ca semnalul clk sa alterneze intre 0 si 1 la fiecare 
-- 5 ns (T/2)
--cum nu facem conexiunea la placuta, nu avem un clk, deci trebuie sa 
--generam noi un clk signal
clk <= not clk after T_clk/2;

process
begin

--read each ROM location

for i in 0 to 569 loop
   addrs <= std_logic_vector(to_unsigned(i, 10));
   --asteptam pana la urmatorul rising edge
   wait until rising_edge(clk);
   --asteptam o secunda sa make sure ca s a stabilizat valoarea de la data_out din rom
   --care e determinata de inputul addrs
   wait for 1 ns;
   
   
   -- TEST 1
    if i <= 3 then
       matrix_A1(i) <= data_out;
    elsif i <= 7 then
       matrix_B1(i - 4) <= data_out;
       
   -- TEST 2
    elsif i <= 16 then
        matrix_A2(i - 8) <= data_out;
    elsif i <= 25 then
        matrix_B2(i - 17) <= data_out;    
        
    -- TEST 3
    elsif i <= 41 then
        matrix_A3(i - 26) <= data_out;
    elsif i <= 57 then
       matrix_B3(i - 42) <= data_out;    
    
    -- TEST 4
    elsif i <= 313 then
      matrix_A4(i - 58) <= data_out;   
      
    else
      matrix_B4(i - 314) <= data_out;  
    end if;  
       
end loop;
              
wait for 1 ns;
std.env.finish; --ajuta sa nu mia ruleze simularea la infinit

end process;


end Behavioral;
