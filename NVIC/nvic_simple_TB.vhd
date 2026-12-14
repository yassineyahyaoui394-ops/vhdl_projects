library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_nvic_simple is
end entity;

architecture sim of tb_nvic_simple is
    constant NUM_IRQ : integer := 8;
    constant PRIO_WIDTH : integer := 3;
    constant CLK_PERIOD : time := 10 ns;

    signal clk     : std_logic := '0';
    signal rst_n   : std_logic := '0';
    signal irq_in  : std_logic_vector(NUM_IRQ-1 downto 0) := (others => '0');
    signal irq_en  : std_logic_vector(NUM_IRQ-1 downto 0) := (others => '1'); -- tout activé par défaut
    signal irq_prio: std_logic_vector(NUM_IRQ*PRIO_WIDTH-1 downto 0) := (others => '0');
    signal irq_out : std_logic;
    signal irq_id  : std_logic_vector(3 downto 0);
    signal irq_ack : std_logic := '0';

    -- Signaux pour l'observation
    signal sim_done : boolean := false;
begin
    -- Génération d'horloge
    clk <= not clk after CLK_PERIOD/2 when not sim_done else '0';

    -- Instance du DUT
    dut: entity work.nvic_simple
        generic map (NUM_IRQ => NUM_IRQ, PRIO_WIDTH => PRIO_WIDTH)
        port map (
            clk => clk, rst_n => rst_n,
            irq_in => irq_in, irq_en => irq_en, irq_prio => irq_prio,
            irq_out => irq_out, irq_id => irq_id, irq_ack => irq_ack
        );

    -- Processus de stimulus et assertions
    stim_proc: process
        -- Procédure utilitaire pour définir la priorité d'une IRQ
        procedure set_prio(irq_idx : integer; prio_val : integer) is
        begin
            irq_prio(irq_idx*PRIO_WIDTH + PRIO_WIDTH-1 downto irq_idx*PRIO_WIDTH) <=
                std_logic_vector(to_unsigned(prio_val, PRIO_WIDTH));
        end procedure;

        -- Procédure pour générer une impulsion sur une ligne IRQ
        procedure pulse_irq(irq_idx : integer; duration : time := CLK_PERIOD) is
        begin
            irq_in(irq_idx) <= '1';
            wait for duration;
            irq_in(irq_idx) <= '0';
            wait for CLK_PERIOD;
        end procedure;
    begin
        -- Initialisation
        rst_n <= '0';
        wait for 2*CLK_PERIOD;
        rst_n <= '1';
        wait for CLK_PERIOD;

        -- Configuration des priorités : IRQ0 = 2, IRQ1 = 1, IRQ2 = 3
        set_prio(0, 2);
        set_prio(1, 1);
        set_prio(2, 3);
        wait for CLK_PERIOD;

        -- Test 1 : Une seule IRQ, vérifier pending -> irq_out
        report "Test 1: Single IRQ";
        pulse_irq(0);  -- IRQ0 pulse
        wait for CLK_PERIOD;

        -- Vérifier que irq_out est actif et irq_id = 0
        assert irq_out = '1' report "Test1 FAIL: irq_out should be '1'" severity error;
        assert irq_id = "0000" report "Test1 FAIL: irq_id should be 0" severity error;

        -- Acquittement
        irq_ack <= '1';
        wait for CLK_PERIOD;
        irq_ack <= '0';
        wait for CLK_PERIOD;

        -- Après acquittement et retour de irq_in à 0, active doit être effacé (dans ce modèle simplifié)
        -- On vérifie que irq_out redevient 0
        assert irq_out = '0' report "Test1 FAIL: irq_out should be '0' after ack" severity error;

        -- Test 2 : Priorité. IRQ2 (prio 3) et IRQ1 (prio 1) en attente, IRQ1 doit gagner.
        report "Test 2: Priority";
        -- D'abord IRQ2 pulse
        pulse_irq(2);
        wait for CLK_PERIOD;
        -- Ensuite IRQ1 pulse
        pulse_irq(1);
        wait for CLK_PERIOD;

        -- IRQ1 a la priorité plus haute (1 < 3), donc irq_id doit être 1
        assert irq_out = '1' report "Test2 FAIL: irq_out should be '1'" severity error;
        assert irq_id = "0001" report "Test2 FAIL: irq_id should be 1 (highest priority)" severity error;

        -- Acquitter IRQ1
        irq_ack <= '1';
        wait for CLK_PERIOD;
        irq_ack <= '0';
        wait for CLK_PERIOD;

        -- Maintenant IRQ2 devrait être présentée (si toujours pending)
        assert irq_out = '1' report "Test2 FAIL: irq_out should be '1' for IRQ2" severity error;
        assert irq_id = "0010" report "Test2 FAIL: irq_id should be 2" severity error;

        -- Acquitter IRQ2
        irq_ack <= '1';
        wait for CLK_PERIOD;
        irq_ack <= '0';
        wait for CLK_PERIOD;

        -- Test 3 : IRQ désactivée ne doit pas générer d'interruption
        report "Test 3: Disabled IRQ";
        irq_en <= (others => '1');
        irq_en(3) <= '0';  -- désactiver IRQ3
        wait for CLK_PERIOD;

        pulse_irq(3);
        wait for CLK_PERIOD;
        assert irq_out = '0' report "Test3 FAIL: disabled IRQ should not trigger" severity error;

        -- Fin de simulation
        report "All tests completed successfully." severity note;
        sim_done <= true;
        wait;
    end process;
end architecture;
