library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity nvic_simple is
    generic (
        NUM_IRQ : integer := 8;          -- nombre de sources d'interruption
        PRIO_WIDTH : integer := 3        -- largeur de bits de priorité (0-7, plus petit = plus prioritaire)
    );
    port (
        clk         : in  std_logic;
        rst_n       : in  std_logic;

        -- Signaux d'interruption externes (pulse ou level, échantillonnés sur front montant)
        irq_in      : in  std_logic_vector(NUM_IRQ-1 downto 0);

        -- Interface de configuration (simplifiée : écriture directe via des signaux)
        irq_en      : in  std_logic_vector(NUM_IRQ-1 downto 0);  -- 1 = activé
        irq_prio    : in  std_logic_vector(NUM_IRQ*PRIO_WIDTH-1 downto 0); -- priorité de chaque IRQ

        -- Sortie vers le cœur (simplifié : un seul signal d'interruption + numéro)
        irq_out     : out std_logic;
        irq_id      : out std_logic_vector(3 downto 0); -- numéro de l'interruption en cours

        -- Acquittement (le cœur signale qu'il a pris en charge l'interruption)
        irq_ack     : in  std_logic
    );
end entity;

architecture rtl of nvic_simple is
    -- Registres internes
    signal pending  : std_logic_vector(NUM_IRQ-1 downto 0) := (others => '0');
    signal active   : std_logic_vector(NUM_IRQ-1 downto 0) := (others => '0');
    signal irq_prev : std_logic_vector(NUM_IRQ-1 downto 0) := (others => '0');

    -- Fonction pour extraire la priorité d'une IRQ donnée
    function get_prio(idx : integer; prio_vec : std_logic_vector) return unsigned is
        variable p : unsigned(PRIO_WIDTH-1 downto 0);
    begin
        p := unsigned(prio_vec(idx*PRIO_WIDTH + PRIO_WIDTH-1 downto idx*PRIO_WIDTH));
        return p;
    end function;

begin
    process(clk, rst_n)
        variable best_irq : integer range -1 to NUM_IRQ-1;
        variable best_prio : unsigned(PRIO_WIDTH-1 downto 0);
        variable cur_prio  : unsigned(PRIO_WIDTH-1 downto 0);
        variable found     : boolean;
    begin
        if rst_n = '0' then
            pending  <= (others => '0');
            active   <= (others => '0');
            irq_prev <= (others => '0');
            irq_out  <= '0';
            irq_id   <= (others => '0');
        elsif rising_edge(clk) then
            -- 1. Détection de front montant (pulse) -> pending
            for i in 0 to NUM_IRQ-1 loop
                if irq_in(i) = '1' and irq_prev(i) = '0' and irq_en(i) = '1' then
                    pending(i) <= '1';
                end if;
            end loop;
            irq_prev <= irq_in;

            -- 2. Acquittement : si le cœur acquitte, on active le bit correspondant et on efface pending
            if irq_ack = '1' then
                for i in 0 to NUM_IRQ-1 loop
                    if pending(i) = '1' then
                        -- On suppose que le cœur acquitte l'IRQ en cours (celle qui a le plus haut priorité)
                        -- Pour simplifier, on acquitte la première trouvée (dans un vrai NVIC, c'est le matériel qui gère)
                        pending(i) <= '0';
                        active(i)  <= '1';
                        exit;
                    end if;
                end loop;
            end if;

            -- 3. Fin d'interruption (simplifiée : si irq_in revient à 0 et active est à 1, on désactive)
            -- (Dans un vrai NVIC, l'effacement de active se fait via un registre dédié ou lors du retour d'interruption)
            for i in 0 to NUM_IRQ-1 loop
                if active(i) = '1' and irq_in(i) = '0' then
                    active(i) <= '0';
                end if;
            end loop;

            -- 4. Sélection de l'interruption la plus prioritaire parmi les pending non active
            best_irq := -1;
            best_prio := (others => '1');
            for i in 0 to NUM_IRQ-1 loop
                if pending(i) = '1' and active(i) = '0' then
                    cur_prio := get_prio(i, irq_prio);
                    if cur_prio < best_prio then
                        best_prio := cur_prio;
                        best_irq := i;
                    end if;
                end if;
            end loop;

            -- 5. Sortie
            if best_irq >= 0 then
                irq_out <= '1';
                irq_id  <= std_logic_vector(to_unsigned(best_irq, 4));
            else
                irq_out <= '0';
                irq_id  <= (others => '0');
            end if;
        end if;
    end process;
end architecture;
