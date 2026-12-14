library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity riscv_datapath is
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;

        pc_debug     : out std_logic_vector(31 downto 0);
        instruction_debug : out std_logic_vector(31 downto 0);

        valid_instruction : out std_logic;

        memory_misaligned   : out std_logic;
        memory_access_fault : out std_logic
    );
end entity riscv_datapath;


architecture RTL of riscv_datapath is

    ------------------------------------------------
    -- SIGNAUX DU PC
    ------------------------------------------------

    signal pc_current : std_logic_vector(31 downto 0);
    signal pc_plus4   : std_logic_vector(31 downto 0);
    signal pc_next    : std_logic_vector(31 downto 0);


    ------------------------------------------------
    -- MEMOIRE D'INSTRUCTIONS
    ------------------------------------------------

    signal instruction : std_logic_vector(31 downto 0);


    ------------------------------------------------
    -- DECODEUR
    ------------------------------------------------

    signal opcode : std_logic_vector(6 downto 0);
    signal rd     : std_logic_vector(4 downto 0);
    signal rs1    : std_logic_vector(4 downto 0);
    signal rs2    : std_logic_vector(4 downto 0);
    signal funct3 : std_logic_vector(2 downto 0);
    signal funct7 : std_logic_vector(6 downto 0);


    ------------------------------------------------
    -- REGISTER FILE
    ------------------------------------------------

    signal rs1_data : std_logic_vector(31 downto 0);
    signal rs2_data : std_logic_vector(31 downto 0);

    signal write_data : std_logic_vector(31 downto 0);


    ------------------------------------------------
    -- IMMEDIATE
    ------------------------------------------------

    signal immediate : std_logic_vector(31 downto 0);
    signal imm_sel    : std_logic_vector(2 downto 0);


    ------------------------------------------------
    -- ALU
    ------------------------------------------------

    signal alu_operand_a : std_logic_vector(31 downto 0);
    signal alu_operand_b : std_logic_vector(31 downto 0);

    signal alu_result  : std_logic_vector(31 downto 0);
    signal alu_zero    : std_logic;


    ------------------------------------------------
    -- UNITE DE BRANCHEMENT
    ------------------------------------------------

    signal branch_taken : std_logic;


    ------------------------------------------------
    -- MEMOIRE DE DONNEES
    ------------------------------------------------

    signal memory_data : std_logic_vector(31 downto 0);


    ------------------------------------------------
    -- SIGNAUX DE CONTROLE
    ------------------------------------------------

    signal reg_write : std_logic;

    signal mem_read  : std_logic;
    signal mem_write : std_logic;

    signal mem_size      : std_logic_vector(1 downto 0);
    signal load_unsigned : std_logic;

    signal alu_a_src   : std_logic;
    signal alu_src     : std_logic;
    signal alu_control : std_logic_vector(3 downto 0);

    signal branch      : std_logic;
    signal branch_type : std_logic_vector(2 downto 0);

    signal jump : std_logic;
    signal jalr : std_logic;

    signal result_src : std_logic_vector(1 downto 0);


begin

    ------------------------------------------------
    -- 1. PROGRAM COUNTER
    ------------------------------------------------

    PC_UNIT : entity work.program_counter
        port map (
            clk        => clk,
            reset      => reset,
            enable     => '1',
            pc_next    => pc_next,
            pc_current => pc_current
        );


    ------------------------------------------------
    -- 2. PC + 4
    ------------------------------------------------

    PC_PLUS4_UNIT : entity work.pc_adder
        port map (
            pc_current => pc_current,
            pc_plus4   => pc_plus4
        );


    ------------------------------------------------
    -- 3. INSTRUCTION MEMORY
    ------------------------------------------------

    INSTRUCTION_MEM : entity work.instruction_memory
        port map (
            addr        => pc_current,
            instruction => instruction
        );


    ------------------------------------------------
    -- 4. INSTRUCTION DECODER
    ------------------------------------------------

    DECODER : entity work.instruction_decoder
        port map (
            instruction => instruction,
            opcode      => opcode,
            rd          => rd,
            funct3      => funct3,
            rs1         => rs1,
            rs2         => rs2,
            funct7      => funct7
        );


    ------------------------------------------------
    -- 5. CONTROL UNIT
    ------------------------------------------------

    CONTROL : entity work.control_unit
        port map (
            opcode      => opcode,
            funct3      => funct3,
            funct7      => funct7,

            reg_write   => reg_write,

            mem_read    => mem_read,
            mem_write   => mem_write,
            mem_size    => mem_size,
            load_unsigned => load_unsigned,

            alu_a_src   => alu_a_src,
            alu_src     => alu_src,
            alu_control => alu_control,

            imm_sel     => imm_sel,

            branch      => branch,
            branch_type => branch_type,

            jump        => jump,
            jalr        => jalr,

            result_src  => result_src,

            valid_instruction => valid_instruction
        );


    ------------------------------------------------
    -- 6. REGISTER FILE
    ------------------------------------------------

    REGISTER_FILE : entity work.register_file
        port map (
            clk        => clk,
            reset      => reset,

            rs1        => rs1,
            rs2        => rs2,
            rd         => rd,

            write_data => write_data,
            reg_write  => reg_write,

            read_data1 => rs1_data,
            read_data2 => rs2_data
        );


    ------------------------------------------------
    -- 7. IMMEDIATE GENERATOR
    ------------------------------------------------

    IMM_GENERATOR : entity work.immediate_generator
        port map (
            instruction => instruction,
            imm_sel     => imm_sel,
            immediate   => immediate
        );


    ------------------------------------------------
    -- 8. ALU INPUT MULTIPLEXERS
    ------------------------------------------------

    -- Premier opérande :
    -- 0 : rs1
    -- 1 : PC

    alu_operand_a <= pc_current
                     when alu_a_src = '1'
                     else rs1_data;


    -- Deuxième opérande :
    -- 0 : rs2
    -- 1 : immediate

    alu_operand_b <= immediate
                     when alu_src = '1'
                     else rs2_data;


    ------------------------------------------------
    -- 9. ALU
    ------------------------------------------------

    ALU_UNIT : entity work.alu
        port map (
            operand_a   => alu_operand_a,
            operand_b   => alu_operand_b,
            alu_control => alu_control,

            result      => alu_result,
            zero        => alu_zero
        );


    ------------------------------------------------
    -- 10. BRANCH UNIT
    ------------------------------------------------

    BRANCH_UNIT : entity work.branch_unit
        port map (
            operand_a   => rs1_data,
            operand_b   => rs2_data,
            branch_type => branch_type,
            branch_taken => branch_taken
        );


    ------------------------------------------------
    -- 11. DATA MEMORY
    ------------------------------------------------

    DATA_MEMORY_UNIT : entity work.data_memory
        port map (
            clk           => clk,
            reset         => reset,

            address       => alu_result,
            write_data    => rs2_data,

            mem_read      => mem_read,
            mem_write     => mem_write,

            mem_size      => mem_size,
            load_unsigned => load_unsigned,

            read_data     => memory_data,

            misaligned    => memory_misaligned,
            access_fault  => memory_access_fault
        );


    ------------------------------------------------
    -- 12. WRITE BACK
    ------------------------------------------------

    WRITE_BACK : entity work.writeback_unit
        port map (
            alu_result  => alu_result,
            memory_data => memory_data,
            pc_plus4    => pc_plus4,
            immediate_u => immediate,

            result_src  => result_src,

            write_data  => write_data
        );


    ------------------------------------------------
    -- 13. NEXT PC UNIT
    ------------------------------------------------

    NEXT_PC : entity work.next_pc_unit
        port map (
            pc_current  => pc_current,
            pc_plus4    => pc_plus4,

            immediate   => immediate,
            rs1_data    => rs1_data,

            branch      => branch,
            branch_taken => branch_taken,

            jump        => jump,
            jalr        => jalr,

            pc_next     => pc_next
        );


    ------------------------------------------------
    -- 14. DEBUG
    ------------------------------------------------

    pc_debug <= pc_current;

    instruction_debug <= instruction;

end architecture RTL;
