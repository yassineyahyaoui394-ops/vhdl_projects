
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity program_counter is

    generic (
        RESET_VECTOR : std_logic_vector(31 downto 0)
            := x"00000000"
    );

    port (
        clk        : in  std_logic;
        reset      : in  std_logic;
        enable     : in  std_logic;

        pc_next    : in  std_logic_vector(31 downto 0);
        pc_current : out std_logic_vector(31 downto 0)
    );

end entity program_counter;


architecture RTL of program_counter is

    signal pc_reg : unsigned(31 downto 0);

begin

    process(clk)
    begin

        if rising_edge(clk) then

            if reset = '1' then

                pc_reg <= unsigned(RESET_VECTOR);

            elsif enable = '1' then

                pc_reg <= unsigned(pc_next);

            end if;

        end if;

    end process;

    pc_current <= std_logic_vector(pc_reg);

end architecture RTL;
