library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

--Fac operatia de inmultire pe abs(x) si abs(Y)
--inainte de asta vedem daca cel mult unul dintre X si Y au
--msb=1, atunci produsul lor e negativ
--Le fac produsul pt abs(x) si abs(Y), asadar produsul este >0
--verific daca ar trebui sa fie <0 si daca da, atunci 
--il convertesc sa fie <0


entity shift_add_multiplier is
  Port ( 
       clk : in std_logic;
       start : in std_logic;
         
       X: in std_logic_vector(31 downto 0);
       Y: in std_logic_vector(31 downto 0);
       product: out std_logic_vector(63 downto 0);
       
       done : out std_logic
  );
end shift_add_multiplier;

architecture Behavioral of shift_add_multiplier is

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

--states
type state_type is(
    IDLE,
    MULTIPLY,
    SIGN_CORRECTION,
    FINISHED
);

signal state : state_type := IDLE;

--signals
        
signal A: std_logic_vector(63 downto 0):= (others=>'0');
signal B: std_logic_vector(63 downto 0):= (others=>'0');
signal Q: std_logic_vector(31 downto 0):= (others=>'0');

signal N : integer range 0 to 32 := 0;
signal negative_result : std_logic := '0';

signal adder_sum : std_logic_vector(63 downto 0);
signal adder_cout : std_logic;
    
signal product_reg : std_logic_vector(63 downto 0)
        := (others => '0');
        
begin
product <= product_reg;
done <= '1' when state = FINISHED else '0';
        
        
        
 RCA_INST : rca_generic
        generic map (
            bus_width => 64
        )
        port map (
            x => A,
            y => B,
            cin => '0',
            s => adder_sum,
            cout => adder_cout
        );
        
  process(clk)
  begin
     if rising_edge(clk) then
        case state is
           when IDLE =>
              if start ='1' then
                 A <= (others => '0');
                 N <= 32;
                 negative_result <= X(31) xor Y(31);
                 
                 
                 -- INMULTIM VAL ABSOLUTA A LUI X SI Y SI APOI II APLICAM UN - DACA REZULTATUL LOR E NEGATIV
                 
                 
                 --ne trebuie val absoluta a numerelor, deci daca X este dat ca fiind negativ
                 --adicva X(31) ='1', pt  B facem zero extinsion si il concateman
                 --cu un abs(X)
                 if X(31) ='1' then
                   B <= x"00000000" & std_logic_vector(unsigned(not X) + 1);
                 else 
                    B <= x"00000000" & X;  
                 end if;
                 
                 if Y(31) ='1' then--daca Y este negativ ii transformam valoarea in val absoluta
                    Q <= std_logic_vector(unsigned(not Y) + 1);
                 else--DACA y E POZITIV, O LASAM ASA
                    Q <= std_logic_vector(unsigned(Y));
                 end if;
                 
                 state <= MULTIPLY;
              end if;
              
           when MULTIPLY =>
               --see if Q determinsed if we need to multiply
               if Q(0) = '1' then --facem ca A sa fie unsigned
                  A <=adder_sum;--adder sum este mereu pozitiv
               end if;
                  
               --shift left B   
                B <= B(62 downto 0) & '0';
                --shift right Q
                Q <= '0' & Q(31 downto 1);
                N <= N-1;
                
                if N = 1 then
                   state <= SIGN_CORRECTION;
                end if;
                
           when SIGN_CORRECTION => 
               if negative_result = '1' then
                  product_reg <= std_logic_vector(unsigned(not A) + 1); --A e mereu pozitiv, dezi daca produsul ar trebui sa fie negativ, fac converie in 2 s complement
               else 
                  product_reg <= A;   
               end if;     
               state <= FINISHED;  
           when FINISHED =>
               if start = '0' then
                    state <= IDLE;
                end if;                         
               
        end case;
     end if;
  end process;             
  
             


end Behavioral;
