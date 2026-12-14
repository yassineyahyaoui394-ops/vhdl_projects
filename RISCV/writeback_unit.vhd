
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity writeback_unit is
    port (
        alu_result : in std_logic_vector(31 downto 0);
        memory_data : in std_logic_vector(31 downto 0);
        pc_plus4 : in std_logic_vector(31 downto 0);
        immediate_u : in std_logic_vector(31 downto 0);

        result_src : in std_logic_vector(1 downto 0);

        write_data : out std_logic_vector(31 downto 0)
    );
end entity writeback_unit;


architecture RTL of writeback_unit is
begin

    process(alu_result, memory_data,
            pc_plus4, immediate_u, result_src)
    begin

        case result_src is

            -- Resultat ALU
            when "00" =>
                write_data <= alu_result;

            -- Donnee memoire
            when "01" =>
                write_data <= memory_data;

            -- PC + 4
            when "10" =>
                write_data <= pc_plus4;

            -- Immediate U
            when "11" =>
                write_data <= immediate_u;

            when others =>
                write_data <= (others => '0');

        end case;

    end process;

end architecture RTL;
