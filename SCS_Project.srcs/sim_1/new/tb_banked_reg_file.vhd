library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity tb_banked_reg_file is
end tb_banked_reg_file;

architecture Behavioral of tb_banked_reg_file is

constant CLK_PERIOD : time := 10 ns;
signal clk : std_logic := '0';
signal write_bank : std_logic := '0';
signal read_bank : std_logic := '0';

signal WE : std_logic := '0';
signal write_address : std_logic_vector(3 downto 0) := (others => '0');
signal write_data : std_logic_vector(31 downto 0) := (others => '0');

signal RE : std_logic := '0';
signal read_address : std_logic_vector(3 downto 0) := (others => '0');
signal read_data : std_logic_vector(31 downto 0);

signal test_case : integer := 0;
signal completed_tests : integer := 0;
signal simulation_finished : boolean := false;

begin

clk <= not clk after CLK_PERIOD / 2
       when not simulation_finished else '0';
       
UUT: entity work.banked_reg_file port map (
    clk=> clk,
    
    write_bank=> write_bank,
    read_bank => read_bank,
    
    WE => WE,
    write_address => write_address,
    write_data => write_data,
    
    RE => RE,
    read_address => read_address,
    read_data => read_data
   );    
   
   
process
begin

  --TEST 1: WRITE 11 in BANK_0
   wait until falling_edge(clk);
   test_case <= 1;
   write_bank <= '0';
   write_address <= "0000";
   WE <= '1';
   write_data <= x"0000000B";
   wait until rising_edge(clk);
   
   
   --TEST 2: Write 22 in Bank 1
   wait until falling_edge(clk);
   test_case <= 2;
   write_bank <= '1';
   WE <= '1';
   write_data <= x"00000016";
   wait until rising_edge(clk);
   
   --TEST 3: Read Bank 0 while writing in Bank 1
   wait until falling_edge(clk);
   test_case <= 3;
   read_bank <= '0';
   RE <= '1';
   read_address <= "0000";
   
   write_bank <= '1';
   WE <= '1';
   write_data <= x"00000021";
   wait until rising_edge(clk);
   wait for 1 ns;
   
   assert read_data = x"0000000B"
        report "Bank 0 read failed"
        severity failure;

    completed_tests <= completed_tests + 1;
    
  
  --TEST 4: Read Bank 1 while writing in Bank 0
    wait until falling_edge(clk);
    test_case <= 4;
    read_bank <= '1';
    RE <= '1';
    write_bank <= '0';
    WE <= '1';
    write_data <= x"0000002C";
    wait until rising_edge(clk);
    wait for 1 ns;

    assert read_data = x"00000021"
        report "Bank 1 read failed"
        severity failure;
        
    completed_tests <= completed_tests + 1;
    
       
   
    --TEST 5: Verify the new value in Bank 0
    wait until falling_edge(clk);
    test_case <= 5;
    WE <= '0';

    read_bank <= '0';
    RE <= '1';

    wait until rising_edge(clk);
    wait for 1 ns;

    assert read_data = x"0000002C"
        report "Bank 0 verification failed"
        severity failure;

    completed_tests <= completed_tests + 1;
    
    
    --TEST 6: Verify Bank 1 was not overwritten
    wait until falling_edge(clk);

    test_case <= 6;

    read_bank <= '1';
    
    wait until rising_edge(clk);
    wait for 1 ns;

   --daca expresia verificata este falsa => se da acel raport
   -- ce este in dreapta lui = este rezultatul asteptat
    assert read_data = x"00000021"
        report "Bank 1 verification failed"
        severity failure;

    completed_tests <= completed_tests + 1;
    
    wait until falling_edge(clk);
    
    WE <= '0';
    RE <= '0';
    
    report "All banking tests passed" severity note;

    simulation_finished <= true;

    wait;
   



end process;      


end Behavioral;
