library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_SPI_SLAVE is
end entity TB_SPI_SLAVE;

architecture test of TB_SPI_SLAVE is

    -- Signaux du testbench
    signal reset      : std_logic := '1';
    signal sclk       : std_logic := '0';
    signal cs_n       : std_logic := '1';
    signal mosi       : std_logic := '0';
    signal miso       : std_logic;
    signal tx_data    : std_logic_vector(7 downto 0) := "10110010";
    signal rx_data    : std_logic_vector(7 downto 0);
    signal data_valid : std_logic;

    constant CLK_PERIOD : time := 10 ns;

begin

    -- Instanciation du SPI Slave
    DUT : entity work.SPI_slave
        port map (
            reset      => reset,
            sclk       => sclk,
            cs_n       => cs_n,
            mosi       => mosi,
            miso       => miso,
            tx_data    => tx_data,
            rx_data    => rx_data,
            data_valid => data_valid
        );

    -- Processus de test
    STIMULUS : process

        variable received_data : std_logic_vector(7 downto 0);

        constant MOSI_DATA : std_logic_vector(7 downto 0)
                            := "11001010";

    begin

        ------------------------------------------------
        -- 1. RESET
        ------------------------------------------------

        reset <= '1';
        cs_n <= '1';
        sclk <= '0';

        wait for 20 ns;

        reset <= '0';

        wait for 10 ns;

        ------------------------------------------------
        -- 2. SELECTION DU SLAVE
        ------------------------------------------------

        cs_n <= '0';

        wait for 10 ns;

        ------------------------------------------------
        -- 3. TRANSMISSION ET RECEPTION DE 8 BITS
        ------------------------------------------------

        for i in 7 downto 0 loop

            -- Le Master place MOSI avant le front montant
            mosi <= MOSI_DATA(i);

            wait for 5 ns;

            -- Front montant : échantillonnage SPI mode 0
            sclk <= '1';

            wait for 2 ns;

            -- Lecture du bit MISO
            received_data(i) := miso;

            wait for 3 ns;

            -- Front descendant
            sclk <= '0';

            wait for 5 ns;

        end loop;

        ------------------------------------------------
        -- 4. VERIFICATION DES DONNEES RECUES
        ------------------------------------------------

        wait for 2 ns;

        assert rx_data = MOSI_DATA
            report "ERREUR : donnees MOSI incorrectes"
            severity error;

        assert data_valid = '1'
            report "ERREUR : data_valid n'est pas actif"
            severity error;

        ------------------------------------------------
        -- 5. VERIFICATION DES DONNEES TRANSMISES
        ------------------------------------------------

        assert received_data = tx_data
            report "ERREUR : donnees MISO incorrectes"
            severity error;

        ------------------------------------------------
        -- 6. FIN DE TRANSACTION
        ------------------------------------------------

        cs_n <= '1';

        wait for 20 ns;

        report "FIN DU TESTBENCH" severity note;

        wait;

    end process;

end architecture test;