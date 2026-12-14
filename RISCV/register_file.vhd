library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity register_file is
    port (
        clk        : in  std_logic;
        reset      : in  std_logic;

        rs1        : in  std_logic_vector(4 downto 0);
        rs2        : in  std_logic_vector(4 downto 0);

        rd         : in  std_logic_vector(4 downto 0);
        write_data : in  std_logic_vector(31 downto 0);
        reg_write  : in  std_logic;

        read_data1 : out std_logic_vector(31 downto 0);
        read_data2 : out std_logic_vector(31 downto 0)
    );
end entity register_file;

architecture RTL of register_file is

    type register_array is array (0 to 31)
        of std_logic_vector(31 downto 0);

    signal registers : register_array := (others => (others => '0'));

begin

    -- Port de lecture 1
    read_data1 <= (others => '0')
                  when rs1 = "00000"
                  else registers(to_integer(unsigned(rs1)));

    -- Port de lecture 2
    read_data2 <= (others => '0')
                  when rs2 = "00000"
                  else registers(to_integer(unsigned(rs2)));

    -- Port d'ecriture
    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then
                registers <= (others => (others => '0'));

            elsif reg_write = '1' and rd /= "00000" then
                registers(to_integer(unsigned(rd))) <= write_data;

            end if;

        end if;
    end process;

end architecture RTL;
