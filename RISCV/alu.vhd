library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu is
    port (
        operand_a   : in  std_logic_vector(31 downto 0);
        operand_b   : in  std_logic_vector(31 downto 0);

        alu_control : in  std_logic_vector(3 downto 0);

        result      : out std_logic_vector(31 downto 0);
        zero        : out std_logic
    );
end entity alu;

architecture RTL of alu is

    signal result_internal : std_logic_vector(31 downto 0);

begin

    process(operand_a, operand_b, alu_control)
        variable shift_amount : integer range 0 to 31;
    begin

        shift_amount := to_integer(unsigned(operand_b(4 downto 0)));

        case alu_control is

            -- ADD
            when "0000" =>
                result_internal <= std_logic_vector(
                    unsigned(operand_a) + unsigned(operand_b)
                );

            -- SUB
            when "0001" =>
                result_internal <= std_logic_vector(
                    unsigned(operand_a) - unsigned(operand_b)
                );

            -- AND
            when "0010" =>
                result_internal <= operand_a and operand_b;

            -- OR
            when "0011" =>
                result_internal <= operand_a or operand_b;

            -- XOR
            when "0100" =>
                result_internal <= operand_a xor operand_b;

            -- SLL
            when "0101" =>
                result_internal <= std_logic_vector(
                    shift_left(unsigned(operand_a), shift_amount)
                );

            -- SRL
            when "0110" =>
                result_internal <= std_logic_vector(
                    shift_right(unsigned(operand_a), shift_amount)
                );

            -- SRA
            when "0111" =>
                result_internal <= std_logic_vector(
                    shift_right(signed(operand_a), shift_amount)
                );

            -- SLT : comparaison signee
            when "1000" =>
                if signed(operand_a) < signed(operand_b) then
                    result_internal <= x"00000001";
                else
                    result_internal <= x"00000000";
                end if;

            -- SLTU : comparaison non signee
            when "1001" =>
                if unsigned(operand_a) < unsigned(operand_b) then
                    result_internal <= x"00000001";
                else
                    result_internal <= x"00000000";
                end if;

            when others =>
                result_internal <= (others => '0');

        end case;

    end process;

    result <= result_internal;

    zero <= '1' when result_internal = x"00000000"
            else '0';

end architecture RTL;
