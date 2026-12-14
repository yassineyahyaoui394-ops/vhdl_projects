library IEEE ;
use IEEE.std_logic_1164.all ;
entity UART_TX is
	generic(
		CLKS_PER_BIT : positive := 5208
		);
	port(
		clk : in std_logic ;
		reset : in std_logic ;
		start : in std_logic ;
		DATA : in std_logic_vector (7 downto 0) ;
		TX : out std_logic ;
		busy : out std_logic ;
		done : out std_logic 
	);
end entity UART_TX ;
architecture rtl of UART_TX is 
type state_type is (IDLE,START_BIT,DATA_BITS,STOP_BIT,fin);
signal state : state_type := IDLE;
signal next_state : state_type := IDLE;
signal baud_count : integer range 0 to CLKS_PER_BIT - 1:= 0;
signal bit_count : integer range 0 to 7:= 0;
signal shift_reg :std_logic_vector (7 downto 0):=(others=>'0');
begin 
	process(clk,reset)
	begin
		if reset='1' then
			state<=IDLE;
			baud_count<=0;
			bit_count<=0;
			shift_reg<=(others=>'0');
		elsif rising_edge(clk) then
			state <= next_state;
			case state is
			when IDLE =>
            baud_count <= 0;
            bit_count  <= 0;

            if start = '1' then
                shift_reg <= DATA;
            end if;
          when START_BIT =>
            if baud_count = CLKS_PER_BIT - 1 then
                baud_count <= 0;
            else
                baud_count <= baud_count + 1;
            end if;

          when DATA_BITS =>
            if baud_count = CLKS_PER_BIT - 1 then

                        baud_count <= 0;

                        if bit_count < 7 then
                            bit_count <= bit_count + 1;
                            shift_reg <= '0' & shift_reg(7 downto 1);
                        end if;

              else
                        baud_count <= baud_count + 1;
              end if;

          when STOP_BIT =>
            if baud_count = CLKS_PER_BIT - 1 then
                        baud_count <= 0;
            else
                        baud_count <= baud_count + 1;
            end if;

          when fin =>
            baud_count <= 0;
            bit_count  <= 0;

    end case;
	end if;

	end process ;
	process(state, start, baud_count, bit_count)
	begin
    next_state <= state;

    case state is

        when IDLE =>
            if start = '1' then
                next_state <= START_BIT;
            else
                next_state <= IDLE;
            end if;

        when START_BIT =>
            if baud_count = CLKS_PER_BIT - 1 then
                next_state <= DATA_BITS;
            else
                next_state <= START_BIT;
            end if;

        when DATA_BITS =>
            if baud_count = CLKS_PER_BIT - 1 and bit_count = 7 then
						next_state <= STOP_BIT;
			   else
						next_state <= DATA_BITS;
				end if;

        when STOP_BIT =>
            if baud_count = CLKS_PER_BIT - 1 then
                next_state <= fin;
            else
                next_state <= STOP_BIT;
            end if;


        when fin =>
             next_state <= IDLE;

    end case;
	end process;
	process(state, shift_reg)
    begin

        TX   <= '1';
        busy <= '0';
        done <= '0';

        case state is

            when IDLE =>

                TX   <= '1';
                busy <= '0';

            when START_BIT =>

                TX   <= '0';
                busy <= '1';

            when DATA_BITS =>

                TX   <= shift_reg(0);
                busy <= '1';

            when STOP_BIT =>

                TX   <= '1';
                busy <= '1';

            when fin =>

                TX   <= '1';
                busy <= '0';
                done <= '1';

        end case;

    end process;
end architecture rtl;