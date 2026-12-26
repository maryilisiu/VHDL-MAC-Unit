library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity acc_arithmetic is
  Port (
      product: in std_logic_vector(63 downto 0);
      acc_feedback : in std_logic_vector(67 downto 0);
      acc_sum: out std_logic_vector(67 downto 0)
   );
end acc_arithmetic;

architecture Behavioral of acc_arithmetic is

--  COMPONENTS

component sign_ext is
  Port ( 
    input_NB: in std_logic_vector(63 downto 0);
    output_NB: out std_logic_vector(67 downto 0)
  );
end component; 

component rca_generic is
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
end component; 


--SIGNALS


signal s_ext_product: std_logic_vector(67 downto 0);
signal rca_cout : std_logic;

begin

--INSTANTIERI
INST_rca: rca_generic   
   generic map(
      bus_width => 68
  )
  port map ( 
     x => s_ext_product,
     y => acc_feedback,
     cin => '0',  
     s => acc_sum,
     cout => rca_cout
  );
  
INST_sign_ext:sign_ext
    port map ( 
    input_NB => product,
    output_NB => s_ext_product
  );

end Behavioral;
