
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity instruction_decoder is

    port (
        instruction : in std_logic_vector(31 downto 0);

        opcode      : out std_logic_vector(6 downto 0);
        rd          : out std_logic_vector(4 downto 0);
        funct3      : out std_logic_vector(2 downto 0);
        rs1         : out std_logic_vector(4 downto 0);
        rs2         : out std_logic_vector(4 downto 0);
        funct7      : out std_logic_vector(6 downto 0)
    );

end entity instruction_decoder;


architecture RTL of instruction_decoder is

begin

    opcode <= instruction(6 downto 0);

    rd     <= instruction(11 downto 7);

    funct3 <= instruction(14 downto 12);

    rs1    <= instruction(19 downto 15);

    rs2    <= instruction(24 downto 20);

    funct7 <= instruction(31 downto 25);

end architecture RTL;
