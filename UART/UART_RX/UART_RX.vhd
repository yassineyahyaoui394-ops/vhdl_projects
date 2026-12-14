library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity UART_RX is

    generic (
        CLK_FREQ  : integer := 50000000;
        BAUD_RATE : integer := 9600
    );

    port (
        clk        : in  std_logic;
        reset      : in  std_logic;
        rx         : in  std_logic;

        data_out   : out std_logic_vector(7 downto 0);
        data_valid : out std_logic
    );

end entity UART_RX;


architecture rtl of UART_RX is

    -- FSM states
    type state_type is (
        IDLE,
        START_BIT,
        DATA_BITS,
        STOP_BIT,
        fin
    );

    signal state : state_type := IDLE;

    -- Baud rate counter
    constant CLK_PER_BIT : integer := CLK_FREQ / BAUD_RATE;

    signal baud_count : integer range 0 to CLK_PER_BIT-1 := 0;

    -- Bit counter
    signal bit_count : integer range 0 to 7 := 0;

    -- Data register
    signal data_reg : std_logic_vector(7 downto 0) := (others => '0');

    -- RX synchronizer
    signal rx_sync1 : std_logic := '1';
    signal rx_sync2 : std_logic := '1';

begin

    -- 1. RX Synchronizer
    process(clk, reset)
    begin
        if reset = '1' then
            rx_sync1 <= '1';
            rx_sync2 <= '1';

        elsif rising_edge(clk) then
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
        end if;
    end process;


    -- 2. UART Receiver FSM
    process(clk, reset)
    begin
        if reset = '1' then

            state      <= IDLE;
            baud_count <= 0;
            bit_count  <= 0;
            data_reg   <= (others => '0');
            data_out   <= (others => '0');
            data_valid <= '0';

        elsif rising_edge(clk) then

            -- Default value
            data_valid <= '0';

            case state is

                when IDLE =>

                    baud_count <= 0;
                    bit_count  <= 0;

                    if rx_sync2 = '0' then
                        state <= START_BIT;
                    end if;


                when START_BIT =>

                    if baud_count = (CLK_PER_BIT / 2)-1 then

                        baud_count <= 0;

                        if rx_sync2 = '0' then
                            state <= DATA_BITS;
                        else
                            state <= IDLE;
                        end if;

                    else
                        baud_count <= baud_count + 1;
                    end if;


                when DATA_BITS =>

                    if baud_count = CLK_PER_BIT-1 then

                        baud_count <= 0;

                        data_reg(bit_count) <= rx_sync2;

                        if bit_count = 7 then
                            bit_count <= 0;
                            state <= STOP_BIT;
                        else
                            bit_count <= bit_count + 1;
                        end if;

                    else
                        baud_count <= baud_count + 1;
                    end if;


                when STOP_BIT =>

                    if baud_count = CLK_PER_BIT-1 then

                        baud_count <= 0;

                        if rx_sync2 = '1' then
                            data_out <= data_reg;
                            state <= fin;
                        else
                            state <= IDLE;
                        end if;

                    else
                        baud_count <= baud_count + 1;
                    end if;


                when fin =>

                    data_valid <= '1';
                    state <= IDLE;


            end case;

        end if;
    end process;

end architecture rtl;
