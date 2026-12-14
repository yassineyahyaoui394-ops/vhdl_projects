library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity FIFO is
    generic (
        DATA_WIDTH : positive := 8;
        DEPTH      : positive := 4
    );
    port (
        clk      : in  std_logic;
        reset    : in  std_logic;
        wr_en    : in  std_logic;
        rd_en    : in  std_logic;
        data_in  : in  std_logic_vector(DATA_WIDTH-1 downto 0);
        data_out : out std_logic_vector(DATA_WIDTH-1 downto 0);
        full     : out std_logic;
        empty    : out std_logic
    );
end entity FIFO;

architecture rtl of FIFO is

    function clog2(n : positive) return positive is
        variable value  : natural := n - 1;
        variable result : positive := 1;
    begin
        while value > 1 loop
            value  := value / 2;
            result := result + 1;
        end loop;
        return result;
    end function;

    constant ADDR_WIDTH : positive := clog2(DEPTH);

    type memory_type is array (0 to DEPTH-1) of
        std_logic_vector(DATA_WIDTH-1 downto 0);

    signal memory : memory_type;

    signal wr_ptr : unsigned(ADDR_WIDTH-1 downto 0) := (others => '0');
    signal rd_ptr : unsigned(ADDR_WIDTH-1 downto 0) := (others => '0');

    signal count : integer range 0 to DEPTH := 0;

    signal data_out_reg : std_logic_vector(DATA_WIDTH-1 downto 0)
                        := (others => '0');

begin

    assert DEPTH >= 2
        report "DEPTH doit etre au moins egal a 2"
        severity failure;

    assert 2**ADDR_WIDTH = DEPTH
        report "DEPTH doit etre une puissance de deux"
        severity failure;

    full     <= '1' when count = DEPTH else '0';
    empty    <= '1' when count = 0 else '0';
    data_out <= data_out_reg;

    process(clk, reset)
        variable write_ok : boolean;
        variable read_ok  : boolean;
    begin
        if reset = '1' then
            wr_ptr       <= (others => '0');
            rd_ptr       <= (others => '0');
            count        <= 0;
            data_out_reg <= (others => '0');

        elsif rising_edge(clk) then

            write_ok := (wr_en = '1') and (count < DEPTH);
            read_ok  := (rd_en = '1') and (count > 0);

            if write_ok then
                memory(to_integer(wr_ptr)) <= data_in;
                wr_ptr <= wr_ptr + 1;
            end if;

            if read_ok then
                data_out_reg <= memory(to_integer(rd_ptr));
                rd_ptr <= rd_ptr + 1;
            end if;

            if write_ok and not read_ok then
                count <= count + 1;
            elsif read_ok and not write_ok then
                count <= count - 1;
            end if;

        end if;
    end process;

end architecture rtl;
