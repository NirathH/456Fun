library IEEE;
use IEEE.std_logic_1164.ALL;

entity nirath_control_unit is
    port(
        instruction: in std_logic_vector( 31 downto 0);
        Rw: out std_logic_vector( 4 downto 0); -- Destination Register
        Ra: out std_logic_vector( 4 downto 0); -- Source Register 'rs'
        Rb: out std_logic_vector( 4 downto 0); -- Source Register 'rt'
        ALUCtr: out std_logic; -- '1' for SUB, '0' for ADD
        RegW: out std_logic    -- '1' to write to a register
    );
end nirath_control_unit;


architecture Behavioral of nirath_control_unit is
begin
    
    -- This is just "splitting the bits" as the PDF said.
    -- We are following the PDF's diagram (Figure 1) and the professor's
    -- example code for which bits go where.
    
    -- Register addresses (using VHDL parentheses)
    Ra     <= instruction(25 downto 21);
    Rb     <= instruction(20 downto 16);
    Rw     <= instruction(15 downto 11);
    
    -- Control signals (from the 'funct' field)
    RegW   <= instruction(5);
    ALUCtr <= instruction(1);
    
end Behavioral;