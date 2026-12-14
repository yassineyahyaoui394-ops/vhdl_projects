library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_TIMER is
end entity TB_TIMER;

architecture SIM of TB_TIMER is

    constant CLK_PERIOD : time := 10 ns;

    signal clk         : std_logic := '0';
    signal reset       : std_logic := '1';
    signal start       : std_logic := '0';
    signal stop        : std_logic := '0';
    signal load        : std_logic := '0';
    signal period      : unsigned(15 downto 0) := (others => '0');
    signal auto_reload : std_logic := '0';
    signal time_out    : std_logic;
    signal busy        : std_logic;

begin

    -- Instanciation du Timer
    DUT : entity work.TIMER
        port map (
            clk         => clk,
            reset       => reset,
            start       => start,
            stop        => stop,
            load        => load,
            period      => period,
            auto_reload => auto_reload,
            time_out    => time_out,
            busy        => busy
        );

    -- Generation de l'horloge
    clk <= not clk after CLK_PERIOD / 2;

    -- Processus de verification
    stim_proc : process
    begin

        ------------------------------------------------
        -- TEST 1 : RESET
        ------------------------------------------------

        report "TEST 1 : RESET" severity note;

        reset <= '1';

        wait for 20 ns;
        wait for 1 ns;

        assert busy = '0'
            report "ECHEC : busy doit etre a 0"
            severity failure;

        assert time_out = '0'
            report "ECHEC : time_out doit etre a 0"
            severity failure;

        reset <= '0';

        wait until rising_edge(clk);
        wait for 1 ns;

        ------------------------------------------------
        -- TEST 2 : LOAD
        ------------------------------------------------

        report "TEST 2 : CHARGEMENT DE LA PERIODE"
            severity note;

        period <= to_unsigned(5, 16);
        load   <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        load <= '0';

        assert busy = '0'
            report "ECHEC : load ne doit pas demarrer le Timer"
            severity failure;

        ------------------------------------------------
        -- TEST 3 : START ET EXPIRATION
        ------------------------------------------------

        report "TEST 3 : DEMARRAGE ET EXPIRATION"
            severity note;

        start <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        start <= '0';

        assert busy = '1'
            report "ECHEC : le Timer doit etre actif"
            severity failure;

        -- Attendre l'expiration
        wait until time_out = '1';
        wait for 1 ns;

        assert busy = '0'
            report "ECHEC : le Timer doit s'arreter"
            severity failure;

        assert time_out = '1'
            report "ECHEC : impulsion timeout absente"
            severity failure;

        -- Verifier que timeout dure un cycle
        wait until rising_edge(clk);
        wait for 1 ns;

        assert time_out = '0'
            report "ECHEC : timeout doit revenir a zero"
            severity failure;

        ------------------------------------------------
        -- TEST 4 : STOP MANUEL
        ------------------------------------------------

        report "TEST 4 : ARRET MANUEL" severity note;

        period <= to_unsigned(8, 16);
        load   <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        load  <= '0';
        start <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        start <= '0';

        assert busy = '1'
            report "ECHEC : demarrage impossible"
            severity failure;

        -- Laisser compter deux cycles
        wait until rising_edge(clk);
        wait until rising_edge(clk);
        wait for 1 ns;

        stop <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        stop <= '0';

        assert busy = '0'
            report "ECHEC : stop ne desactive pas le Timer"
            severity failure;

        ------------------------------------------------
        -- TEST 5 : AUTO RELOAD
        ------------------------------------------------

        report "TEST 5 : RECHARGEMENT AUTOMATIQUE"
            severity note;

        period      <= to_unsigned(3, 16);
        auto_reload <= '1';
        load        <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        load  <= '0';
        start <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        start <= '0';

        -- Premiere expiration
        wait until time_out = '1';
        wait for 1 ns;

        assert busy = '1'
            report "ECHEC : auto_reload doit maintenir busy a 1"
            severity failure;

        -- Attendre la fin de l'impulsion
        wait until rising_edge(clk);
        wait for 1 ns;

        assert time_out = '0'
            report "ECHEC : timeout doit etre une impulsion"
            severity failure;

        -- Deuxieme expiration
        wait until time_out = '1';
        wait for 1 ns;

        assert busy = '1'
            report "ECHEC : le Timer doit continuer a compter"
            severity failure;

        -- Desactiver le Timer avant le test suivant
        wait until rising_edge(clk);
        wait for 1 ns;

        stop <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        stop <= '0';
        auto_reload <= '0';

        assert busy = '0'
            report "ECHEC : arret apres auto_reload"
            severity failure;

        ------------------------------------------------
        -- TEST 6 : PERIODE NULLE
        ------------------------------------------------

        report "TEST 6 : PERIODE NULLE" severity note;

        period <= to_unsigned(0, 16);
        load   <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        load  <= '0';
        start <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        start <= '0';

        wait until time_out = '1';
        wait for 1 ns;

        assert busy = '0'
            report "ECHEC : periode nulle doit provoquer l'expiration"
            severity failure;

        ------------------------------------------------
        -- FIN DES TESTS
        ------------------------------------------------

        report "SUCCES : TOUS LES TESTS SONT PASSES"
            severity note;

        wait;

    end process;

end architecture SIM;