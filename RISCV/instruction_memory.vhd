library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity instruction_memory is
    port (
        addr        : in  std_logic_vector(31 downto 0);
        instruction : out std_logic_vector(31 downto 0)
    );
end entity instruction_memory;

architecture RTL of instruction_memory is

    type memory_array is array (0 to 255)
        of std_logic_vector(31 downto 0);

    signal ROM : memory_array;

    attribute ram_init_file : string;
    attribute ram_init_file of ROM : signal
        is "instruction_memory.mif";

begin

    process(addr)
        variable index : integer range 0 to 255;
    begin

        if addr(1 downto 0) /= "00" then
            instruction <= (others => '0');

        elsif unsigned(addr(31 downto 10)) /= 0 then
            instruction <= (others => '0');

        else
            index := to_integer(unsigned(addr(9 downto 2)));
            instruction <= ROM(index);

        end if;

    end process;

end architecture RTL;
