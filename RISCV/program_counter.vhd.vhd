library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity PC_reg is 
generic(RESET_VECTOR : std_logic_vector(31 downto 0):= x"00000000");
port(
	clk: in std_logic;
	reset: in std_logic;
	enable : in std_logic;
	next_PC:in std_logic_vector(31 downto 0);
	current_PC : out std_logic_vector(31 downto 0)
);
end entity;
architecture rtl of PC_reg is 
signal temp : unsigned(31 downto 0);
begin 
process(clk,reset)
begin
	if reset='1' then 
		temp<=unsigned(RESET_VECTOR);
	elsif rising_edge(clk) then
		if enable='1' then
			temp<=unsigned(next_pc);
		end if ;
	end if ;
end process;
current_PC<=std_logic_vector(temp);
end architecture rtl ;

		