
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity next_pc_unit is
    port (
        pc_current : in std_logic_vector(31 downto 0);
        pc_plus4   : in std_logic_vector(31 downto 0);

        immediate : in std_logic_vector(31 downto 0);
        rs1_data  : in std_logic_vector(31 downto 0);

        branch      : in std_logic;
        branch_taken : in std_logic;

        jump : in std_logic;
        jalr : in std_logic;

        pc_next : out std_logic_vector(31 downto 0)
    );
end entity next_pc_unit;


architecture RTL of next_pc_unit is

    signal branch_target : std_logic_vector(31 downto 0);
    signal jal_target    : std_logic_vector(31 downto 0);
    signal jalr_target   : std_logic_vector(31 downto 0);

begin

    -- Cible du branchement
    branch_target <= std_logic_vector(
        unsigned(pc_current) + unsigned(immediate)
    );

    -- Cible du JAL
    jal_target <= std_logic_vector(
        unsigned(pc_current) + unsigned(immediate)
    );

    -- Cible du JALR
    jalr_target <= std_logic_vector(
        (unsigned(rs1_data) + unsigned(immediate))
        and x"FFFFFFFE"
    );

    -- Selection du prochain PC
    process(pc_plus4, branch, branch_taken,
            jump, jalr, branch_target,
            jal_target, jalr_target)
    begin

        if jump = '1' then

            if jalr = '1' then
                pc_next <= jalr_target;
            else
                pc_next <= jal_target;
            end if;

        elsif branch = '1' and branch_taken = '1' then

            pc_next <= branch_target;

        else

            pc_next <= pc_plus4;

        end if;

    end process;

end architecture RTL;
