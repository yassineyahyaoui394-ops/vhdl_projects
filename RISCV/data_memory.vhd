
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity data_memory is
    generic (
        MEM_BYTES : positive := 1024
    );

    port (
        clk           : in  std_logic;
        reset         : in  std_logic;

        address       : in  std_logic_vector(31 downto 0);
        write_data    : in  std_logic_vector(31 downto 0);

        mem_read      : in  std_logic;
        mem_write     : in  std_logic;

        mem_size      : in  std_logic_vector(1 downto 0);
        load_unsigned : in  std_logic;

        read_data     : out std_logic_vector(31 downto 0);

        misaligned    : out std_logic;
        access_fault  : out std_logic
    );
end entity data_memory;


architecture RTL of data_memory is

    -- 1024 octets = 256 mots de 32 bits
    constant MEM_WORDS : positive := MEM_BYTES / 4;

    type memory_array is array (0 to MEM_WORDS-1)
        of std_logic_vector(31 downto 0);

    signal data_mem : memory_array;

    -- Initialisation depuis le fichier MIF
    attribute ram_init_file : string;
    attribute ram_init_file of data_mem : signal
        is "data_memory.mif";

begin

    assert MEM_BYTES >= 4 and MEM_BYTES mod 4 = 0
        report "MEM_BYTES must be a multiple of 4"
        severity failure;


    ------------------------------------------------
    -- LECTURE ASYNCHRONE
    ------------------------------------------------

    process(address, mem_read, mem_size,
            load_unsigned, data_mem)

        variable byte_index  : integer;
        variable word_index  : integer;
        variable byte_offset : integer;

        variable raw_byte    : std_logic_vector(7 downto 0);
        variable raw_half    : std_logic_vector(15 downto 0);
        variable raw_word    : std_logic_vector(31 downto 0);

        variable bad_align   : boolean;
        variable bad_access  : boolean;

    begin

        read_data <= (others => '0');
        misaligned <= '0';
        access_fault <= '0';

        byte_index := 0;
        word_index := 0;
        byte_offset := 0;

        raw_byte := (others => '0');
        raw_half := (others => '0');
        raw_word := (others => '0');

        bad_align := false;
        bad_access := false;

        if mem_read = '1' then

            ------------------------------------------------
            -- VERIFICATION DE L'ALIGNEMENT
            ------------------------------------------------

            case mem_size is

                when "00" => -- BYTE
                    null;

                when "01" => -- HALFWORD
                    if address(0) /= '0' then
                        bad_align := true;
                    end if;

                when "10" => -- WORD
                    if address(1 downto 0) /= "00" then
                        bad_align := true;
                    end if;

                when others =>
                    bad_access := true;

            end case;


            ------------------------------------------------
            -- VERIFICATION DES LIMITES MEMOIRE
            ------------------------------------------------

            if unsigned(address) >= to_unsigned(MEM_BYTES, 32) then

                bad_access := true;

            else

                byte_index := to_integer(unsigned(address));

                case mem_size is

                    when "00" =>
                        null;

                    when "01" =>
                        if byte_index + 1 >= MEM_BYTES then
                            bad_access := true;
                        end if;

                    when "10" =>
                        if byte_index + 3 >= MEM_BYTES then
                            bad_access := true;
                        end if;

                    when others =>
                        bad_access := true;

                end case;

            end if;


            if bad_align then
                misaligned <= '1';
            end if;

            if bad_access then
                access_fault <= '1';
            end if;


            ------------------------------------------------
            -- LECTURE SI L'ACCES EST VALIDE
            ------------------------------------------------

            if not bad_align and not bad_access then

                word_index := byte_index / 4;
                byte_offset := byte_index mod 4;

                raw_word := data_mem(word_index);

                case mem_size is

                    ----------------------------------------
                    -- LB / LBU
                    ----------------------------------------

                    when "00" =>

                        raw_byte :=
                            raw_word(
                                8*byte_offset+7 downto
                                8*byte_offset
                            );

                        if load_unsigned = '1' then

                            read_data <=
                                x"000000" & raw_byte;

                        else

                            read_data <= std_logic_vector(
                                resize(signed(raw_byte), 32)
                            );

                        end if;


                    ----------------------------------------
                    -- LH / LHU
                    ----------------------------------------

                    when "01" =>

                        raw_half :=
                            raw_word(
                                8*byte_offset+15 downto
                                8*byte_offset
                            );

                        if load_unsigned = '1' then

                            read_data <=
                                x"0000" & raw_half;

                        else

                            read_data <= std_logic_vector(
                                resize(signed(raw_half), 32)
                            );

                        end if;


                    ----------------------------------------
                    -- LW
                    ----------------------------------------

                    when "10" =>

                        read_data <= raw_word;


                    when others =>

                        read_data <= (others => '0');

                end case;

            end if;

        end if;

    end process;


    ------------------------------------------------
    -- ECRITURE SYNCHRONE
    ------------------------------------------------

    process(clk)

        variable byte_index  : integer;
        variable word_index  : integer;
        variable byte_offset : integer;

        variable bad_align   : boolean;
        variable bad_access  : boolean;

    begin

        if rising_edge(clk) then

            if mem_write = '1' then

                bad_align := false;
                bad_access := false;

                byte_index := 0;
                word_index := 0;
                byte_offset := 0;


                --------------------------------------------
                -- VERIFICATION DE L'ALIGNEMENT
                --------------------------------------------

                case mem_size is

                    when "00" =>
                        null;

                    when "01" =>
                        if address(0) /= '0' then
                            bad_align := true;
                        end if;

                    when "10" =>
                        if address(1 downto 0) /= "00" then
                            bad_align := true;
                        end if;

                    when others =>
                        bad_access := true;

                end case;


                --------------------------------------------
                -- VERIFICATION DES LIMITES
                --------------------------------------------

                if unsigned(address) >= to_unsigned(MEM_BYTES, 32) then

                    bad_access := true;

                else

                    byte_index := to_integer(unsigned(address));

                    case mem_size is

                        when "00" =>
                            null;

                        when "01" =>
                            if byte_index + 1 >= MEM_BYTES then
                                bad_access := true;
                            end if;

                        when "10" =>
                            if byte_index + 3 >= MEM_BYTES then
                                bad_access := true;
                            end if;

                        when others =>
                            bad_access := true;

                    end case;

                end if;


                --------------------------------------------
                -- ECRITURE SI L'ACCES EST VALIDE
                --------------------------------------------

                if not bad_align and not bad_access then

                    word_index := byte_index / 4;
                    byte_offset := byte_index mod 4;

                    case mem_size is

                        ------------------------------------
                        -- SB : STORE BYTE
                        ------------------------------------

                        when "00" =>

                            data_mem(word_index)(
                                8*byte_offset+7 downto
                                8*byte_offset
                            ) <= write_data(7 downto 0);


                        ------------------------------------
                        -- SH : STORE HALFWORD
                        ------------------------------------

                        when "01" =>

                            data_mem(word_index)(
                                8*byte_offset+15 downto
                                8*byte_offset
                            ) <= write_data(15 downto 0);


                        ------------------------------------
                        -- SW : STORE WORD
                        ------------------------------------

                        when "10" =>

                            data_mem(word_index) <= write_data;


                        when others =>
                            null;

                    end case;

                end if;

            end if;

        end if;

    end process;

end architecture RTL;
