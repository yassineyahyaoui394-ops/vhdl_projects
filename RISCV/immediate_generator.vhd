library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity immediate_generator is
    port (
        instruction : in  std_logic_vector(31 downto 0);
        imm_sel     : in  std_logic_vector(2 downto 0);
        immediate   : out std_logic_vector(31 downto 0)
    );
end entity immediate_generator;

architecture RTL of immediate_generator is
begin

    process(instruction, imm_sel)
    begin

        case imm_sel is

            -- I-type
            when "000" =>
                immediate <= std_logic_vector(
                    resize(signed(instruction(31 downto 20)), 32)
                );

            -- S-type
            when "001" =>
                immediate <= std_logic_vector(
                    resize(
                        signed(instruction(31 downto 25) &
                               instruction(11 downto 7)),
                        32
                    )
                );

            -- B-type
            when "010" =>
                immediate <= std_logic_vector(
                    resize(
                        signed(instruction(31) &
                               instruction(7) &
                               instruction(30 downto 25) &
                               instruction(11 downto 8) &
                               '0'),
                        32
                    )
                );

            -- U-type
            when "011" =>
                immediate <= instruction(31 downto 12) & x"000";

            -- J-type
            when "100" =>
                immediate <= std_logic_vector(
                    resize(
                        signed(instruction(31) &
                               instruction(19 downto 12) &
                               instruction(20) &
                               instruction(30 downto 21) &
                               '0'),
                        32
                    )
                );

            when others =>
                immediate <= (others => '0');

        end case;

    end process;

end architecture RTL;
