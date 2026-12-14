library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity pc_adder is

    port (
        pc_current : in  std_logic_vector(31 downto 0);
        pc_plus4   : out std_logic_vector(31 downto 0)
    );

end entity pc_adder;


architecture RTL of pc_adder is

begin

    pc_plus4 <= std_logic_vector(unsigned(pc_current) + to_unsigned(4, 32));

end architecture RTL;