
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity control_unit is
    port (
        -- Champs de l'instruction
        opcode      : in std_logic_vector(6 downto 0);
        funct3      : in std_logic_vector(2 downto 0);
        funct7      : in std_logic_vector(6 downto 0);

        -- Commandes des registres
        reg_write   : out std_logic;

        -- Commandes mémoire
        mem_read      : out std_logic;
        mem_write     : out std_logic;
        mem_size      : out std_logic_vector(1 downto 0);
        load_unsigned : out std_logic;

        -- Sélection des opérandes ALU
        alu_a_src   : out std_logic;
        alu_src     : out std_logic;
        alu_control : out std_logic_vector(3 downto 0);

        -- Génération de l'immédiat
        imm_sel     : out std_logic_vector(2 downto 0);

        -- Branchement et saut
        branch      : out std_logic;
        branch_type : out std_logic_vector(2 downto 0);
        jump        : out std_logic;
        jalr        : out std_logic;

        -- Write Back
        result_src  : out std_logic_vector(1 downto 0);

        -- Vérification de l'instruction
        valid_instruction : out std_logic
    );
end entity control_unit;


architecture RTL of control_unit is

begin

    process(opcode, funct3, funct7)

        variable valid_v : std_logic;

    begin

        -- Valeurs par défaut
        valid_v := '0';

        reg_write <= '0';

        mem_read <= '0';
        mem_write <= '0';
        mem_size <= "00";
        load_unsigned <= '0';

        alu_a_src <= '0';
        alu_src <= '0';
        alu_control <= "0000";

        imm_sel <= "000";

        branch <= '0';
        branch_type <= "000";
        jump <= '0';
        jalr <= '0';

        result_src <= "00";


        case opcode is

            ------------------------------------------------
            -- R-TYPE
            ------------------------------------------------

            when "0110011" =>

                case funct3 is

                    when "000" =>
                        if funct7 = "0000000" then
                            alu_control <= "0000";
                            reg_write <= '1';
                            valid_v := '1';

                        elsif funct7 = "0100000" then
                            alu_control <= "0001";
                            reg_write <= '1';
                            valid_v := '1';
                        end if;

                    when "001" =>
                        if funct7 = "0000000" then
                            alu_control <= "0101";
                            reg_write <= '1';
                            valid_v := '1';
                        end if;

                    when "010" =>
                        if funct7 = "0000000" then
                            alu_control <= "1000";
                            reg_write <= '1';
                            valid_v := '1';
                        end if;

                    when "011" =>
                        if funct7 = "0000000" then
                            alu_control <= "1001";
                            reg_write <= '1';
                            valid_v := '1';
                        end if;

                    when "100" =>
                        if funct7 = "0000000" then
                            alu_control <= "0100";
                            reg_write <= '1';
                            valid_v := '1';
                        end if;

                    when "101" =>
                        if funct7 = "0000000" then
                            alu_control <= "0110";
                            reg_write <= '1';
                            valid_v := '1';

                        elsif funct7 = "0100000" then
                            alu_control <= "0111";
                            reg_write <= '1';
                            valid_v := '1';
                        end if;

                    when "110" =>
                        if funct7 = "0000000" then
                            alu_control <= "0011";
                            reg_write <= '1';
                            valid_v := '1';
                        end if;

                    when "111" =>
                        if funct7 = "0000000" then
                            alu_control <= "0010";
                            reg_write <= '1';
                            valid_v := '1';
                        end if;

                    when others =>
                        null;

                end case;


            ------------------------------------------------
            -- I-TYPE ARITHMETIQUE
            ------------------------------------------------

            when "0010011" =>

                alu_src <= '1';
                imm_sel <= "000";

                case funct3 is

                    when "000" =>
                        alu_control <= "0000";
                        reg_write <= '1';
                        valid_v := '1';

                    when "010" =>
                        alu_control <= "1000";
                        reg_write <= '1';
                        valid_v := '1';

                    when "011" =>
                        alu_control <= "1001";
                        reg_write <= '1';
                        valid_v := '1';

                    when "100" =>
                        alu_control <= "0100";
                        reg_write <= '1';
                        valid_v := '1';

                    when "110" =>
                        alu_control <= "0011";
                        reg_write <= '1';
                        valid_v := '1';

                    when "111" =>
                        alu_control <= "0010";
                        reg_write <= '1';
                        valid_v := '1';

                    when "001" =>
                        if funct7 = "0000000" then
                            alu_control <= "0101";
                            reg_write <= '1';
                            valid_v := '1';
                        end if;

                    when "101" =>
                        if funct7 = "0000000" then
                            alu_control <= "0110";
                            reg_write <= '1';
                            valid_v := '1';

                        elsif funct7 = "0100000" then
                            alu_control <= "0111";
                            reg_write <= '1';
                            valid_v := '1';
                        end if;

                    when others =>
                        null;

                end case;


            ------------------------------------------------
            -- LOAD
            ------------------------------------------------

            when "0000011" =>

                alu_control <= "0000";
                alu_src <= '1';
                imm_sel <= "000";

                case funct3 is

                    when "000" => -- LB
                        mem_size <= "00";
                        load_unsigned <= '0';
                        valid_v := '1';

                    when "001" => -- LH
                        mem_size <= "01";
                        load_unsigned <= '0';
                        valid_v := '1';

                    when "010" => -- LW
                        mem_size <= "10";
                        load_unsigned <= '0';
                        valid_v := '1';

                    when "100" => -- LBU
                        mem_size <= "00";
                        load_unsigned <= '1';
                        valid_v := '1';

                    when "101" => -- LHU
                        mem_size <= "01";
                        load_unsigned <= '1';
                        valid_v := '1';

                    when others =>
                        null;

                end case;

                if valid_v = '1' then
                    mem_read <= '1';
                    reg_write <= '1';
                    result_src <= "01";
                end if;


            ------------------------------------------------
            -- STORE
            ------------------------------------------------

            when "0100011" =>

                alu_control <= "0000";
                alu_src <= '1';
                imm_sel <= "001";

                case funct3 is

                    when "000" => -- SB
                        mem_size <= "00";
                        valid_v := '1';

                    when "001" => -- SH
                        mem_size <= "01";
                        valid_v := '1';

                    when "010" => -- SW
                        mem_size <= "10";
                        valid_v := '1';

                    when others =>
                        null;

                end case;

                if valid_v = '1' then
                    mem_write <= '1';
                end if;


            ------------------------------------------------
            -- BRANCH
            ------------------------------------------------

            when "1100011" =>

                imm_sel <= "010";

                case funct3 is

                    when "000" |
                         "001" |
                         "100" |
                         "101" |
                         "110" |
                         "111" =>

                        branch <= '1';
                        branch_type <= funct3;
                        valid_v := '1';

                    when others =>
                        null;

                end case;


            ------------------------------------------------
            -- JAL
            ------------------------------------------------

            when "1101111" =>

                jump <= '1';
                jalr <= '0';

                imm_sel <= "100";

                reg_write <= '1';
                result_src <= "10";

                valid_v := '1';


            ------------------------------------------------
            -- JALR
            ------------------------------------------------

            when "1100111" =>

                if funct3 = "000" then

                    jump <= '1';
                    jalr <= '1';

                    imm_sel <= "000";

                    reg_write <= '1';
                    result_src <= "10";

                    valid_v := '1';

                end if;


            ------------------------------------------------
            -- LUI
            ------------------------------------------------

            when "0110111" =>

                imm_sel <= "011";

                reg_write <= '1';
                result_src <= "11";

                valid_v := '1';


            ------------------------------------------------
            -- AUIPC
            ------------------------------------------------

            when "0010111" =>

                imm_sel <= "011";

                alu_a_src <= '1';
                alu_src <= '1';
                alu_control <= "0000";

                reg_write <= '1';
                result_src <= "00";

                valid_v := '1';


            ------------------------------------------------
            -- FENCE
            ------------------------------------------------

            when "0001111" =>

                if funct3 = "000" then
                    valid_v := '1';
                end if;


            ------------------------------------------------
            -- AUTRES INSTRUCTIONS
            ------------------------------------------------

            when others =>
                null;

        end case;

        -- Affectation finale du port de sortie
        valid_instruction <= valid_v;

    end process;

end architecture RTL;
