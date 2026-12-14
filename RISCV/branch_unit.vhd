
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity branch_unit is
    port (
        operand_a   : in  std_logic_vector(31 downto 0);
        operand_b   : in  std_logic_vector(31 downto 0);

        branch_type : in  std_logic_vector(2 downto 0);

        branch_taken : out std_logic
    );
end entity branch_unit;

architecture RTL of branch_unit is
begin

    process(operand_a, operand_b, branch_type)
    begin

        branch_taken <= '0';

        case branch_type is

            -- BEQ : A = B
            when "000" =>
                if operand_a = operand_b then
                    branch_taken <= '1';
                end if;

            -- BNE : A /= B
            when "001" =>
                if operand_a /= operand_b then
                    branch_taken <= '1';
                end if;

            -- BLT : A < B (signe)
            when "100" =>
                if signed(operand_a) < signed(operand_b) then
                    branch_taken <= '1';
                end if;

            -- BGE : A >= B (signe)
            when "101" =>
                if signed(operand_a) >= signed(operand_b) then
                    branch_taken <= '1';
                end if;

            -- BLTU : A < B (non signe)
            when "110" =>
                if unsigned(operand_a) < unsigned(operand_b) then
                    branch_taken <= '1';
                end if;

            -- BGEU : A >= B (non signe)
            when "111" =>
                if unsigned(operand_a) >= unsigned(operand_b) then
                    branch_taken <= '1';
                end if;

            when others =>
                branch_taken <= '0';

        end case;

    end process;

end architecture RTL;
