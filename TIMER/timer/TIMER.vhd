library IEEE;
use IEEE.std_logic_1164.ALL;
use IEEE.numeric_std.ALL ;
entity TIMER is 
	port(
		clk : in std_logic;
		reset : in std_logic;
		start : in std_logic;
		stop : in std_logic;
		load : in std_logic;
		period : in unsigned(15 downto 0);
		auto_reload : in std_logic;
		time_out : out std_logic;
		busy : out std_logic
		);
end entity TIMER ;
architecture rtl of TIMER is
signal count : unsigned(15 downto 0);
signal period_reg : unsigned(15 downto 0);
signal activ : std_logic := '0';
signal result : std_logic := '0';
begin
	process(clk,reset)
	begin
		if reset='1' then 
			count<=(others=>'0');
			activ<='0';
			period_reg<=(others=>'0');
			result <= '0';
		elsif rising_edge(clk) then
			result <= '0';
            if load='1' then 
					period_reg<=period;
					count<=(others=>'0');
				elsif stop='1' then 
					activ<='0';
				elsif start = '1' and activ = '0' then
                count <= (others => '0');
                activ <= '1';
				elsif activ='1' then
					if period_reg = 0 then
                    activ  <= '0';
                    result <= '1';
                    count  <= (others => '0');
					elsif count=period_reg-1 then
							result<='1';
							count<=(others=>'0');
							if auto_reload='1' then
								activ<='1';
							else 
								activ<='0';
							end if;
					else
						count<=count+1;
					end if;
				end if ;
		end if ;
	end process;
	time_out <= result;
   busy     <= activ;
end architecture rtl;
				
