library IEEE;
use IEEE.std_logic_1164.ALL;
use IEEE.numeric_std.ALL ;
entity TIMER is 
	port(
		clk : in std_logic;
		reset : in std_logic;
		start : in std_logic;
		time_out : out std_logic;
		busy : out std_logic
		);
end entity TIMER ;
architecture rtl of TIMER is
signal count : integer range 0 to 9;
signal activ : std_logic := '0';
signal result : std_logic := '0';
begin
	process(clk,reset)
	begin
		if reset='1' then 
			count<=0;
			activ<='0';
			result <= '0';
		elsif rising_edge(clk) then
			result <= '0';

            if activ = '0' then
                if start = '1' then
                    count <= 0;
                    activ <= '1';
                end if;

            else
                if count = 9 then
                    count  <= 0;
                    activ  <= '0';
                    result <= '1';
                else
                    count <= count + 1;
                end if;
            end if;
		end if ;
	end process;
	time_out <= result;
   busy     <= activ;
end architecture rtl;
				
