library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity matrix_loader is
  Port ( 
     clk : in std_logic;
     start : in std_logic;
     
     N : in std_logic_vector(4 downto 0); --matrix size
     --the starting position from the ROM of 
     base_A : in std_logic_vector(9 downto 0);
     base_B : in std_logic_vector(9 downto 0);
     
     next_pair : in std_logic; -- se activeaza numa dupa ce am scris rezultatul MAC pe poz matricii C
     
     WE_A: out std_logic;
     write_address_A: out std_logic_vector(3 downto 0);
     
     WE_B: out std_logic;
     write_address_B: out std_logic_vector(3 downto 0);
     
     --rom_adress ii spune lui rom de la ce adresa sa citeasca
     rom_adress: out std_logic_vector(9 downto 0);
     
     --zic unde scriu in C, adica adresele
     current_row : out std_logic_vector(3 downto 0);
     current_col : out std_logic_vector(3 downto 0);
     
     load_done : out std_logic;
     finish : out std_logic  
  );
end matrix_loader;

architecture Behavioral of matrix_loader is

type state_type is (
    IDLE,
    ISSUE_A, --prep rom adress
    WAIT_A,  --rom reads on rising edge
    WRITE_A, --activate WE_A and reg file of A writes on the falling edge
    NEXT_A,--says that we are done loading the current line of A, and only after this state we can begin to load B
    
    ISSUE_B,
    WAIT_B,
    WRITE_B,
    NEXT_B,
    READY,
    FINISHED
);

signal state : state_type := IDLE;

signal row_B : integer range 0 to 15 := 0; --row of B
signal col_B : integer range 0 to 15 := 0; --collumn of B

--these two determine the current row and column for which we need to calculate the element of
--current position of matrix C coincides with current position of matrix A
signal row_A : integer range 0 to 15 := 0; --current row position in result matrix C
signal col_A : integer range 0 to 15 := 0; --current column position in result matrix C

signal matrix_size : integer range 2 to 16 := 2;
signal addr_base_A : integer range 0 to 1023 := 0;
signal addr_base_B : integer range 0 to 1023 := 0;

signal rom_addr_reg : std_logic_vector(9 downto 0):= (others => '0');
        

begin

rom_adress <= rom_addr_reg;--output takes internal signal

--WRITE ENABLE
WE_A <= '1' when state = WRITE_A else '0';
WE_B <= '1' when state = WRITE_B else '0';

--reg file size = 256 (16 x 16) => 8 bits is enough
--linie si coloana
write_address_A <= std_logic_vector(to_unsigned(col_A, 4));--se vor rescrie elementele din reg dupa ce nu le mai folosim
--coloana si linie
write_address_B <= std_logic_vector(to_unsigned(row_B, 4));
        
current_row <= std_logic_vector(to_unsigned(row_A, 4));
current_col <= std_logic_vector(to_unsigned(col_B, 4));

load_done <= '1' when state = READY else '0';--adica am terminat de introdus in reg_A toata linia si in reg_B toata coloana
finish <= '1' when state = FINISHED else '0';--am ajuns a finalul introducerii matricii

process(clk)
begin
  if rising_edge(clk) then 
     case state is
       when IDLE => --prep starting positions
            if start ='1' then
              matrix_size <= to_integer(unsigned(N));
              addr_base_A <= to_integer(unsigned(base_A));
              addr_base_B <= to_integer(unsigned(base_B));
              
              row_A <= 0;
              col_A <= 0;
              
              row_B <= 0;
              col_B <= 0;
           
              state <= ISSUE_A;
            end if;
            
       when ISSUE_A =>
            rom_addr_reg <=std_logic_vector(to_unsigned(addr_base_A + row_A* matrix_size + col_A, 10));--,10 adica pe cati biti vrem sa reprezentam nr
            state <= WAIT_A;
      
      when WAIT_A =>--asteptam sa se faca citirea din rom pe rising edge
            state <= WRITE_A;     
       
      when WRITE_A =>
           state <= NEXT_A;
      
      when NEXT_A =>--urm element din matricea A
           if col_A = matrix_size - 1 then 
               col_A <= 0;
               row_B <= 0;  
               state <= ISSUE_B;
           else
               col_A <= col_A + 1;
               state <= ISSUE_A;
           end if;         
     
      
      when ISSUE_B =>  
           rom_addr_reg <=std_logic_vector(to_unsigned(addr_base_B + row_B  * matrix_size + col_B , 10));--,10 adica pe cati biti vrem sa reprezentam nr
           state <= WAIT_B;  
           
           
      when WAIT_B =>
            state <= WRITE_B; 
            
            
      when WRITE_B => 
           state <= NEXT_B;
           
           
      when NEXT_B =>--urm element din matricea B
           if row_B  = matrix_size - 1 then 
               row_B <= 0;  
               state <= READY;
           else
               row_B <= row_B + 1;
               state <= ISSUE_B;
           end if;         
       
      when READY =>
           if next_pair = '1' then
              if col_B = matrix_size - 1 then--daca am parcurs toate coloanele din B
                  if row_A = matrix_size - 1 then --daca am parcurs toqate linile din A
                      state <= FINISHED; --atunci am terminat
                  else    
                      row_A <= row_A + 1;--daca nu atunci calculam urm linie din A si reluam coloanele de la B
                      col_A <= 0;
                      row_B <= 0;
                      col_B <= 0;
                      state <= ISSUE_A;
                  end if;
               else--daca nu am terminat coloanele din B trecem la urm coloana din B
                  col_B <= col_B + 1;
                  col_A <= 0;
                  row_B <= 0;   
                  state <= ISSUE_A;
               end if;  
            end if;   
            
       when FINISHED =>        
           if start = '0' then   
              state <= IDLE;
           end if;     
              
     end case;      
  end if;
end process;

end Behavioral;
