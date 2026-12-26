library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity Lab_2_Debauncer is
  Port (
     clk : in std_logic;
     btn : in std_logic_vector(4 downto 0);
     enable : out std_logic_vector(4 downto 0)
  );
end Lab_2_Debauncer;


architecture Behavioral of Lab_2_Debauncer is

signal s_cnt_out : integer range 0 to 999999 := 0;

signal s_en_in : std_logic := '0';

signal s_dff1_out : std_logic_vector(4 downto 0)
    := (others => '0');

signal s_dff2_out : std_logic_vector(4 downto 0)
    := (others => '0');

signal s_dff3_out : std_logic_vector(4 downto 0)
    := (others => '0');


begin


process(clk)
begin

    if rising_edge(clk) then

        if s_cnt_out = 999999 then
            s_cnt_out <= 0;
        else
            s_cnt_out <= s_cnt_out + 1;
        end if;

    end if;

end process;


s_en_in <= '1' when s_cnt_out = 999999 else '0';


process(clk)
begin

    if rising_edge(clk) then

        if s_en_in = '1' then

            s_dff1_out <= btn;

        end if;

    end if;

end process;


process(clk)
begin

    if rising_edge(clk) then

        s_dff2_out <= s_dff1_out;

    end if;

end process;


process(clk)
begin

    if rising_edge(clk) then

        s_dff3_out <= s_dff2_out;

    end if;

end process;


enable <= s_dff2_out and not s_dff3_out;


end Behavioral;