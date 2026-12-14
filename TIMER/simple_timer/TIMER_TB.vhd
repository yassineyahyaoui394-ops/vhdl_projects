library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_TIMER is
end entity TB_TIMER;

architecture sim of TB_TIMER is

    signal clk      : std_logic := '0';
    signal reset    : std_logic := '1';
    signal start    : std_logic := '0';
    signal time_out : std_logic;
    signal busy     : std_logic;

    constant CLK_PERIOD : time := 10 ns;

begin

    -- Instanciation du Timer
    DUT : entity work.TIMER
        port map (
            clk      => clk,
            reset    => reset,
            start    => start,
            time_out => time_out,
            busy     => busy
        );

    -- Génération de l'horloge
    clk <= not clk after CLK_PERIOD / 2;

    -- Stimuli de test
    stim_proc : process
    begin

        -- 1. Maintenir le reset
        reset <= '1';
        start <= '0';
        wait for 20 ns;

        assert busy = '0'
            report "ERREUR : busy doit etre a 0 pendant le reset"
            severity error;

        assert time_out = '0'
            report "ERREUR : time_out doit etre a 0 pendant le reset"
            severity error;

        -- 2. Liberer le reset
        reset <= '0';
        wait until rising_edge(clk);
        wait for 1 ns;

        -- 3. Demarrer le Timer
        start <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        start <= '0';

        assert busy = '1'
            report "ERREUR : le Timer ne demarre pas"
            severity error;

        -- 4. Attendre l'expiration
        wait until time_out = '1';

        assert busy = '0'
            report "ERREUR : busy doit etre a 0 apres expiration"
            severity error;

        report "TEST REUSSI : Timer termine correctement"
            severity note;

        -- 5. Fin de la simulation
        wait;
    end process;

end architecture sim;