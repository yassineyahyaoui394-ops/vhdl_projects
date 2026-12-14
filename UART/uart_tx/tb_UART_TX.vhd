library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_UART_TX is
end entity tb_UART_TX;

architecture sim of tb_UART_TX is

    constant TEST_CLKS_PER_BIT : positive := 4;

    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';
    signal start : std_logic := '0';

    signal DATA  : std_logic_vector(7 downto 0)
                   := x"A5";

    signal TX    : std_logic;
    signal busy  : std_logic;
    signal done  : std_logic;

begin

    -- Horloge de periode 10 ns
    clk <= not clk after 5 ns;

    -- Circuit a tester
    DUT : entity work.UART_TX
        generic map (
            CLKS_PER_BIT => TEST_CLKS_PER_BIT
        )
        port map (
            clk   => clk,
            reset => reset,
            start => start,
            DATA  => DATA,
            TX    => TX,
            busy  => busy,
            done  => done
        );

    -- Generation des entrees et verification
    process
    begin

        -- 1. Reset
        reset <= '1';
        wait for 30 ns;
        wait until falling_edge(clk);
        reset <= '0';

        -- 2. Demarrer la transmission de A5
        DATA  <= x"A5";
        start <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        assert TX = '0'
            report "ERREUR : bit de depart incorrect"
            severity failure;

        assert busy = '1'
            report "ERREUR : busy devrait etre actif"
            severity failure;

        -- Desactiver start apres la prise en compte
        wait until falling_edge(clk);
        start <= '0';

        -- 3. Verifier le bit de depart
        wait for 20 ns;

        assert TX = '0'
            report "ERREUR : bit de depart incorrect"
            severity failure;

        -- Attendre le milieu du premier bit de donnees
        wait for 21 ns;

        -- 4. Verifier les 8 bits, LSB en premier
        for i in 0 to 7 loop

            assert TX = DATA(i)
                report "ERREUR : bit de donnees incorrect"
                severity failure;

            wait for 40 ns;

        end loop;

        -- 5. Verifier le bit d'arret
        assert TX = '1'
            report "ERREUR : bit d'arret incorrect"
            severity failure;

        -- Attendre la fin de la transmission
        wait for 40 ns;

        assert done = '1'
            report "ERREUR : done absent"
            severity failure;

        report "SUCCES : transmission UART verifiee"
            severity note;

        wait;
    end process;

end architecture sim;