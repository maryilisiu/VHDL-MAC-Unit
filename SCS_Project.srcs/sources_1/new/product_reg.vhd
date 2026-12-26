library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity product_reg is
  Port (
     clk : in std_logic;
     WE: in std_logic;
     --nu ne mai trebuie write adress pt ca aici am avea o singura adresa unde sa scriem
     write_data    : in std_logic_vector(63 downto 0); 
     read_data     : out std_logic_vector(63 downto 0)
   );
end product_reg;

architecture Behavioral of product_reg is

signal product: std_logic_vector(63 downto 0):= (others => '0');

begin

--read op
read_data <= product;

process(clk)
begin
  if rising_edge(clk) then
    --write op
     if WE ='1' then
      product <= write_data;
     end if;
  end if;    
end process;

end Behavioral;
