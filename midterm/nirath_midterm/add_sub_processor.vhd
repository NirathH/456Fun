
library IEEE;
use IEEE.std_logic_1164.ALL;
library work;
use work.my_components.ALL;

-- This is the top-level "wrapper" for your processor
entity add_sub_processor is
    port(
        Clk: in std_logic;
        instruction: in std_logic_vector(31 downto 0);
        
        -- We can add outputs to "see" the buses, optional
        busA_out: out std_logic_vector(31 downto 0);
        busB_out: out std_logic_vector(31 downto 0)
    );
end add_sub_processor;


architecture Behavioral of add_sub_processor is

    -- (1) Declare all the components
    component nirath_control_unit is
        port(
            instruction: in std_logic_vector( 31 downto 0);
            Rw: out std_logic_vector( 4 downto 0);
            Ra: out std_logic_vector( 4 downto 0);
            Rb: out std_logic_vector( 4 downto 0);
            ALUCtr: out std_logic;
            RegW: out std_logic
        );
    end component;
    
    component nirath_register_file is
        generic(N: integer := 32);
        port(
            RegWr: in std_logic;
            Rw: in std_logic_vector( 4 downto 0);
            Ra: in std_logic_vector( 4 downto 0);
            Rb: in std_logic_vector( 4 downto 0);
            Clk: in std_logic;
            busW: in std_logic_vector( N-1 downto 0);
            busA: out std_logic_vector( N-1 downto 0);
            busB: out std_logic_vector( N-1 downto 0)
        );
    end component;

    component nbit_add_sub is
        Generic( N: integer := 32 );
        Port ( 
            A : in  std_logic_vector(N-1 downto 0);
            B : in  std_logic_vector(N-1 downto 0);
            CarryIn: in std_logic;
            Add_Sub: in std_logic;
            Sum : out  std_logic_vector(N-1 downto 0);
            -- (other ports omitted)
            overflow : out  std_logic
        );
    end component;

    -- (2) Declare all the "wires"
    signal Rw, Ra, Rb: std_logic_vector(4 downto 0);
    signal RegW, ALUCtr: std_logic;
    signal busA_internal, busB_internal, alu_result: std_logic_vector(31 downto 0);

begin

    -- (3) Instantiate (connect) all the components
    
    CU: nirath_control_unit port map(
        instruction => instruction,
        Rw => Rw,
        Ra => Ra,
        Rb => Rb,
        ALUCtr => ALUCtr,
        RegW => RegW
    );

    RegFile: nirath_register_file port map(
        RegWr => RegW,
        Rw => Rw,
        Ra => Ra,
        Rb => Rb,
        Clk => Clk,
        busW => alu_result, -- Connect ALU result directly to Write bus
        busA => busA_internal,
        busB => busB_internal
    );

    ALU: nbit_add_sub port map(
        A       => busA_internal,
        B       => busB_internal,
        CarryIn => '0',
        Add_Sub => ALUCtr,
        Sum     => alU_result
    );
    
    -- Connect internal buses to outside world
    busA_out <= busA_internal;
    busB_out <= busB_internal;

end Behavioral;