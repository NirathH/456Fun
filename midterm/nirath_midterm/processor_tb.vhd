
library IEEE;
use IEEE.std_logic_1164.ALL;
use IEEE.numeric_std.ALL;

library work;
use work.my_components.ALL; -- For components and 2D types

entity processor_tb is
end processor_tb;

architecture Behavioral of processor_tb is

    -- Declare all connecting components
    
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
            CarryOut : out  std_logic;
            overflow : out  std_logic
        );
    end component;
    
    component mux_2to1 is
        Port ( 
            sel : in  std_logic; 
            data : in  std_logic_2d_2_32;
            result : out std_logic_vector(31 downto 0)
        );
    end component;


    -- Declare all the "wires" to connect them
    
    -- Clock and Instruction
    signal Clk: std_logic := '0';
    signal instruction: std_logic_vector(31 downto 0);

    -- Wires between Control Unit and Register File
    signal Rw, Ra, Rb: std_logic_vector(4 downto 0);
    signal RegW, ALUCtr: std_logic;

    -- Data buses
    signal busA, busB: std_logic_vector(31 downto 0);
    signal busW: std_logic_vector(31 downto 0); -- Input to Register File
    
    -- Wires for the test mux
    signal alu_result: std_logic_vector(31 downto 0);
    signal test_mux_select: std_logic := '0'; -- '0' = ALU, '1' = Manual
    signal test_value: std_logic_vector(31 downto 0);
    signal test_mux_data: std_logic_2d_2_32;


begin

    -- Create Clock
    clock_process: process
    begin
        Clk <= '1';
        wait for 5 ns;
        Clk <= '0';
        wait for 5 ns;
    end process;


    -- Instantiate (connect) all components
    
    -- Register File's 'busW' input will come from here.
    test_mux_data(0) <= alu_result; -- Input 0 is the ALU's result
    test_mux_data(1) <= test_value; -- Input 1 is our manual test value
    
    test_mux: mux_2to1 port map(
        sel    => test_mux_select,
        data   => test_mux_data,
        result => busW
    );

    -- Connect the Control Unit
    CU: nirath_control_unit port map(
        instruction => instruction,
        Rw => Rw,
        Ra => Ra,
        Rb => Rb,
        ALUCtr => ALUCtr,
        RegW => RegW
    );

    -- Connect the Register File
    RegFile: nirath_register_file port map(
        RegWr => RegW,
        Rw => Rw,
        Ra => Ra,
        Rb => Rb,
        Clk => Clk,
        busW => busW,
        busA => busA,
        busB => busB
    );

    -- Connect the ALU
    ALU: nbit_add_sub port map(
        A       => busA,
        B       => busB,
        CarryIn => '0',
        Add_Sub => ALUCtr,
        Sum     => alu_result
        -- (We can leave CarryOut and overflow disconnected)
    );

    -- Main Test Process
    -- Control the simulation
    test_process: process
    begin
        -- initializing some registers
        wait for 1 ns; -- Let everything settle
        
        -- **TEST 1: Write 5 to Register R1**
        test_mux_select <= '1'; -- Enable manual writing
        test_value <= std_logic_vector(to_unsigned(5, 32));
        -- Op=0, rs=0, rt=0, rd(Rw)=1, funct=add
        instruction <= "00000000000000000000100000100000";
        wait for 10 ns; -- Wait for one full clock cycle

        -- **TEST 2: Write 10 to Register R2**
        test_value <= std_logic_vector(to_unsigned(10, 32));
        -- Op=0, rs=0, rt=0, rd(Rw)=2, funct=add
        instruction <= "00000000000000000001000000100000";
        wait for 10 ns;
        
        -- **TEST 3: Perform ADD (R3 = R1 + R2)**
        test_mux_select <= '0'; -- Switch to normal mode (use ALU result)
        -- Op=0, rs(Ra)=1, rt(Rb)=2, rd(Rw)=3, funct=add(100000)
        instruction <= "00000000001000100001100000100000";
        wait for 10 ns; 
        -- **Check Waveforms:** After this, R3 should contain 15.
        
        -- **TEST 4: Perform SUB (R4 = R2 - R1)**
        -- Op=0, rs(Ra)=2, rt(Rb)=1, rd(Rw)=4, funct=sub(100010)
        instruction <= "00000000010000010010000000100010";
        wait for 10 ns;
        -- **Check Waveforms:** After this, R4 should contain 5.
        
        -- **TEST 5: Do nothing and end**
        instruction <= (others => '0');
        wait; -- Stop the process

    end process;

end Behavioral;