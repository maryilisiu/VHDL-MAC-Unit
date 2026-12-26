library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity basys3_mac_top is
  Port (
     clk: in std_logic;
     sw: in std_logic_vector(15 downto 0);
     btn: in std_logic_vector(4 downto 0);
     led : out std_logic_vector(15 downto 0)
   );
end basys3_mac_top;

architecture Behavioral of basys3_mac_top is

component top_model is
  Port (
     clk: in std_logic;
     start: in std_logic;
     test_sel : in std_logic_vector(1 downto 0);
     
     --basys 3 switches 
     row_sel : in std_logic_vector(3 downto 0);
     col_sel : in std_logic_vector(3 downto 0);
     bit_group : in std_logic_vector(2 downto 0);
     
     --output leds
     done : out std_logic;
     led : out std_logic_vector(15 downto 0)
   );
end component;

component Lab_2_Debauncer is
  Port (
     clk : in std_logic;
     btn : in std_logic_vector(4 downto 0);
     enable : out std_logic_vector(4 downto 0)
  );
end component;


--signals
signal btn_enable : std_logic_vector(4 downto 0);

begin

DEBOUNCER_INST: Lab_2_Debauncer port map(
    clk => clk,
    btn => btn,
    enable => btn_enable
);

TOP_INST: top_model 
port map(
  clk => clk,
  start => btn_enable(0),
  test_sel => sw(1 downto 0),
     
  row_sel => sw(5 downto 2),
  col_sel => sw(9 downto 6),
  bit_group => sw(12 downto 10),
     
     
  done => open,
  led => led
);


end Behavioral;
