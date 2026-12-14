library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity SPI_slave is
    port(
        reset   : in  std_logic;
        sclk    : in  std_logic;
        cs_n    : in  std_logic;
        mosi    : in  std_logic;
        miso    : out std_logic;
        tx_data : in  std_logic_vector(7 downto 0);
        rx_data : out std_logic_vector(7 downto 0);
        data_valid : out std_logic
    );
end entity SPI_slave;
architecture rtl of SPI_slave is 
type state_type is (IDLE,TRANSFER,DONE);
signal state : state_type := IDLE;
signal tx_shift : std_logic_vector(7 downto 0):=(others=>'0');
signal rx_shift : std_logic_vector(7 downto 0):=(others=>'0');
signal count : integer range 0 to 7 :=0 ;
signal tx_count : integer range 0 to 7 := 0;
signal miso_reg : std_logic:='0';
signal valid_reg:std_logic:='0';
begin
	miso<= miso_reg;
   data_valid<=valid_reg;
	process(sclk,reset,cs_n)
	begin
		if reset='1' then
			rx_data <= (others => '0');
			rx_shift<=(others=>'0');
			count<=0;
			state<=IDLE;
			valid_reg<='0';
		elsif cs_n='1' then
        count<=0;
        rx_shift<=(others=>'0');
		  state<=IDLE;
		  valid_reg<='0';
		elsif rising_edge(sclk) then
		case state is 
			when IDLE =>
				state <= TRANSFER;
            valid_reg <= '0';
				rx_shift <= rx_shift(6 downto 0) & mosi;
            count <= 1;
			when TRANSFER =>
				rx_shift <= rx_shift(6 downto 0) & mosi;
				if count=7 then 
					state<=DONE;
					rx_data <= rx_shift(6 downto 0) & mosi;
					valid_reg <= '1';
				else 
					count<=count+1;
				end if;
			when DONE =>
				valid_reg <= '1';
			end case;
		end if ;
	end process;
process(sclk, reset, cs_n)
begin

    if reset = '1' then

        tx_shift <= (others => '0');
        tx_count <= 0;
        miso_reg <= '0';

    elsif cs_n = '1' then

        tx_shift <= tx_data;
        tx_count <= 0;
        miso_reg <= '0';

    elsif falling_edge(sclk) then

        case state is

            when IDLE =>

                tx_count <= 0;
                miso_reg <= tx_data(7);

            when TRANSFER =>

                if tx_count < 7 then
                    tx_count <= tx_count + 1;
                    miso_reg <= tx_data(6 - tx_count);
                end if;

            when DONE =>

                miso_reg <= tx_data(0);

        end case;

    end if;

end process;
end architecture rtl;
					
				
			
			
			


