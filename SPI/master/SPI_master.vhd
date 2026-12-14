library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity SPI_MASTER is
    port(
        clk      : in  std_logic;
        reset    : in  std_logic;

        -- Interface utilisateur
        start    : in  std_logic;
        tx_data  : in  std_logic_vector(7 downto 0);
        rx_data  : out std_logic_vector(7 downto 0);

        -- Interface SPI
        miso     : in  std_logic;
        mosi     : out std_logic;
        sclk     : out std_logic;
        cs_n     : out std_logic;

        -- Indicateurs
        busy     : out std_logic;
        done     : out std_logic
    );
end entity SPI_MASTER;


architecture RTL of SPI_MASTER is

    ----------------------------------------------------------------
    -- 1. Configuration du SPI
    ----------------------------------------------------------------

    constant SPI_DIV : unsigned(15 downto 0)
                       := to_unsigned(25, 16);


    ----------------------------------------------------------------
    -- 2. Machine à états
    ----------------------------------------------------------------

    type state_type is (
        IDLE,
        LOAD_TIMER,
        START_TIMER,
        TRANSFER,
        STOP_TIMER,
        FINISH
    );

    signal state : state_type := IDLE;


    ----------------------------------------------------------------
    -- 3. Signaux de commande du timer
    ----------------------------------------------------------------

    signal timer_start : std_logic := '0';
    signal timer_stop  : std_logic := '0';
    signal timer_load  : std_logic := '0';

    signal timer_tick  : std_logic;
    signal timer_busy  : std_logic;


    ----------------------------------------------------------------
    -- 4. Registres de transmission et réception
    ----------------------------------------------------------------

    signal tx_shift : std_logic_vector(7 downto 0)
                      := (others => '0');

    signal rx_shift : std_logic_vector(7 downto 0)
                      := (others => '0');


    ----------------------------------------------------------------
    -- 5. Compteur de bits
    ----------------------------------------------------------------

    signal bit_count : integer range 0 to 7 := 0;


    ----------------------------------------------------------------
    -- 6. Registres des sorties SPI
    ----------------------------------------------------------------

    signal sclk_reg : std_logic := '0';
    signal mosi_reg : std_logic := '0';
    signal cs_n_reg : std_logic := '1';


begin

    ----------------------------------------------------------------
    -- 7. Instanciation du TIMER
    ----------------------------------------------------------------

    TIMER_SPI : entity work.TIMER

        port map(
            clk         => clk,
            reset       => reset,

            start       => timer_start,
            stop        => timer_stop,
            load        => timer_load,

            period      => SPI_DIV,
            auto_reload => '1',

            time_out    => timer_tick,
            busy        => timer_busy
        );


    ----------------------------------------------------------------
    -- 8. Affectation des sorties
    ----------------------------------------------------------------

    sclk <= sclk_reg;
    mosi <= mosi_reg;
    cs_n <= cs_n_reg;

    busy <= '0' when state = IDLE else '1';


    ----------------------------------------------------------------
    -- 9. Machine à états du SPI Master
    ----------------------------------------------------------------

    process(clk, reset)

    begin

        if reset = '1' then

            state <= IDLE;

            timer_start <= '0';
            timer_stop  <= '0';
            timer_load  <= '0';

            tx_shift <= (others => '0');
            rx_shift <= (others => '0');

            bit_count <= 0;

            sclk_reg <= '0';
            mosi_reg <= '0';
            cs_n_reg <= '1';

            rx_data <= (others => '0');

            done <= '0';


        elsif rising_edge(clk) then

            -- Commandes du timer inactives par défaut
            timer_start <= '0';
            timer_stop  <= '0';
            timer_load  <= '0';

            -- done est une impulsion d'un cycle
            done <= '0';


            case state is


                ----------------------------------------------------
                -- ETAT IDLE
                -- Attente d'une demande de transmission
                ----------------------------------------------------

                when IDLE =>

                    sclk_reg <= '0';
                    cs_n_reg <= '1';

                    if start = '1' then

                        -- Chargement des données à transmettre
                        tx_shift <= tx_data;

                        -- Initialisation de la réception
                        rx_shift <= (others => '0');

                        -- Premier bit : MSB
                        mosi_reg <= tx_data(7);

                        -- Initialisation du compteur
                        bit_count <= 0;

                        -- Activation du Slave
                        cs_n_reg <= '0';

                        state <= LOAD_TIMER;

                    end if;


                ----------------------------------------------------
                -- ETAT LOAD_TIMER
                -- Chargement de la période du timer
                ----------------------------------------------------

                when LOAD_TIMER =>

                    timer_load <= '1';

                    state <= START_TIMER;


                ----------------------------------------------------
                -- ETAT START_TIMER
                -- Démarrage du timer
                ----------------------------------------------------

                when START_TIMER =>

                    timer_start <= '1';

                    state <= TRANSFER;


                ----------------------------------------------------
                -- ETAT TRANSFER
                -- Transmission et réception des 8 bits
                ----------------------------------------------------

                when TRANSFER =>

                    if timer_tick = '1' then

                        ------------------------------------------------
                        -- FRONT MONTANT DE SCLK
                        ------------------------------------------------

                        if sclk_reg = '0' then

                            sclk_reg <= '1';

                            -- Lecture du bit reçu sur MISO
                            rx_shift <= rx_shift(6 downto 0) & miso;


                        ------------------------------------------------
                        -- FRONT DESCENDANT DE SCLK
                        ------------------------------------------------

                        else

                            sclk_reg <= '0';

                            if bit_count = 7 then

                                -- Les 8 bits sont transmis et reçus
                                state <= STOP_TIMER;

                            else

                                -- Passage au bit suivant
                                bit_count <= bit_count + 1;

                                -- Décalage du registre TX
                                tx_shift <= tx_shift(6 downto 0) & '0';

                                -- Préparation du prochain bit MOSI
                                mosi_reg <= tx_shift(6);

                            end if;

                        end if;

                    end if;


                ----------------------------------------------------
                -- ETAT STOP_TIMER
                -- Arrêt du timer et désactivation du Slave
                ----------------------------------------------------

                when STOP_TIMER =>

                    timer_stop <= '1';

                    cs_n_reg <= '1';

                    -- Transfert du résultat vers la sortie
                    rx_data <= rx_shift;

                    state <= FINISH;


                ----------------------------------------------------
                -- ETAT FINISH
                -- Signalement de la fin du transfert
                ----------------------------------------------------

                when FINISH =>

                    done <= '1';

                    state <= IDLE;


                ----------------------------------------------------
                -- SECURITE
                ----------------------------------------------------

                when others =>

                    state <= IDLE;

            end case;

        end if;

    end process;

end architecture RTL;

