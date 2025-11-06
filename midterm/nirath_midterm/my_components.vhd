
library IEEE;
use IEEE.std_logic_1164.ALL;

library work;
use work.my_types.ALL;

package my_components is

    -- (1) Types from your package_file.vhd
    type std_logic_2d_32_32 is array (0 to 31) of std_logic_vector(31 DOWNTO 0);
    type std_logic_2d_4_32  is array (0 to 3)  of std_logic_vector(31 DOWNTO 0);
    type std_logic_2d_2_32  is array (0 to 1)  of std_logic_vector(31 DOWNTO 0);

    -- (2) Components from your my_components.vhd
    component n_bit_register is
    generic(N: integer := 32);
    port( data_in: in std_logic_vector(N-1 downto 0);
            Clk: in std_logic;
            write_en: in std_logic;
            data_out: out std_logic_vector(N-1 downto 0)
    );
    end component;

    component register_8bit is
    port( data_in: in std_logic_vector(7 downto 0);
            Clk: in std_logic;
            write_en: in std_logic;
            data_out: out std_logic_vector(7 downto 0)
    );
    end component;
    
    component add_sub_8bit is
    port(
        A, B: in std_logic_vector(7 downto 0);
        Sum: out std_logic_vector(7 downto 0);
        sub: in std_logic;
        Cout: out std_logic
    );
    end component;
    
    component ram_1p IS
    PORT
    (
        address		: IN STD_LOGIC_VECTOR (7 DOWNTO 0);
        clock		: IN STD_LOGIC  := '1';
        data		: IN STD_LOGIC_VECTOR (7 DOWNTO 0);
        wren		: IN STD_LOGIC ;
        q		: OUT STD_LOGIC_VECTOR (7 DOWNTO 0)
    );
    END component;
    
    component mux2to1_8bit is
    port(
        sel: in std_logic;
        data_in: in std_logic_2d_2_8;
        data_out: out std_logic_vector(7 downto 0)
    );
    end component;
    
    component demux1to2_8bit is
    port(
        sel: in std_logic;
        data_in: in std_logic_vector(7 downto 0);
        data_out: out std_logic_2d_2_8
    );
    end component;

end package my_components;