library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


library STD;
use STD.ENV.ALL;


entity tb_rca is
end tb_rca;

architecture Behavioral of tb_rca is

component  rca_generic is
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

constant WIDTH : integer := 68;
signal x : std_logic_vector(WIDTH-1 downto 0):= (others => '0');
        
signal y : std_logic_vector(WIDTH-1 downto 0):= (others => '0');
        
signal cin : std_logic := '0';
signal s : std_logic_vector(WIDTH-1 downto 0);
signal cout : std_logic;


begin

DUT: rca_generic 
generic map(
    bus_width => WIDTH
)
port map
(
   x => x,
   y => y,
   cin => cin,
   s => s,
   cout => cout
);

process
begin
  -- TEST 1: 0 + 0 = 0
   x <= (others => '0');
   y <= (others => '0');
   cin <= '0';
   wait for 10 ns;
   
   -- TEST 2: 1 + 1 = 2
   x <= x"00000000000000001";
   y <= x"00000000000000001";
   cin <= '0';
   wait for 10 ns;
   
    -- TEST 3: 5 + 3 = 8
    x <= x"00000000000000005";
    y <= x"00000000000000003";
    cin <= '0';
    wait for 10 ns;


    -- TEST 4: 5 + 3 + 1 = 9
     x <= x"00000000000000005";
     y <= x"00000000000000003";
     cin <= '1';
     wait for 10 ns;
     
      -- TEST 5: Propagate carry through all 68 bits
      -- Maximum unsigned value + 1
      x <= (others => '1');
      y <= x"00000000000000001";
      cin <= '0';
      wait for 10 ns;
      
      
      -- TEST 6: 0 + 0 + cin = 1
      x <= (others => '0');
      y <= (others => '0');
      cin <= '1';
      wait for 10 ns;


      -- TEST 7: Signed addition (-1) + 1 = 0
      x <= (others => '1');
      y <= x"00000000000000001";
      cin <= '0';
      wait for 10 ns;


      -- TEST 8: Signed addition (-3) + 2 = -1
      x <= x"FFFFFFFFFFFFFFFFD";
      y <= x"00000000000000002";
      cin <= '0';
      wait for 10 ns;
      
   --std.env.finish;
   wait;
   
end process;


end Behavioral;
