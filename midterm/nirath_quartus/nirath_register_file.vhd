
library IEEE;
use IEEE.std_logic_1164.ALL;

library work;
use work.my_components.ALL; -- We need this for the component declarations
                           -- and the 'std_logic_2d_32_32' type

entity nirath_register_file is
	generic(N: integer := 32);
	port(
		RegWr: in std_logic; -- Write Enable signal
		Rw: in std_logic_vector( 4 downto 0); -- Write Address
		Ra: in std_logic_vector( 4 downto 0); -- Read Address 1
		Rb: in std_logic_vector( 4 downto 0); -- Read Address 2
		Clk: in std_logic;
		busW: in std_logic_vector( N-1 downto 0); -- Write Data bus
		busA: out std_logic_vector( N-1 downto 0); -- Read Data bus 1
		busB: out std_logic_vector( N-1 downto 0)  -- Read Data bus 2
	);
end nirath_register_file;


architecture Behavioral of nirath_register_file is

    -- (1) Declare the components this "box" will use internally
	component decoder is
        generic (
            N : integer := 5;  
            M : integer := 32
        );
        Port (
            A : in STD_LOGIC_VECTOR(N-1 downto 0);
            Y : out STD_LOGIC_VECTOR(M-1 downto 0)
        );
	end component;
	
	component mux_32to1 is
        Port ( 
            sel : in  std_logic_vector(4 downto 0); 
            data : in  std_logic_2d_32_32; 
            result : out std_logic_vector(31 downto 0)
        );
	end component;
	
	component n_bit_register is
        generic(N: integer := 32);
        port(
            data_in: in std_logic_vector( N-1 downto 0);
            Clk: in std_logic;
            write_en: in std_logic;
            data_out: out std_logic_vector( N-1 downto 0)
        );
	end component;
	
    -- (2) Declare the internal "wires"
    
    -- This 32-bit wire will get the output from the decoder.
    -- It will have one '1' and 31 '0's.
	signal decode_out: std_logic_vector(31 downto 0);
    
    -- This 32-bit wire will store the FINAL write enable for each register.
    signal write_enable_per_reg: std_logic_vector(31 downto 0);
	
    -- This is an array of 32 "wires", each 32-bits wide.
    -- It will hold the output of all 32 registers at once.
	signal read_regs_array: std_logic_2d_32_32;

begin

    -- (3) Build the "Write Logic"
    
    -- Instantiate the decoder. It takes the 5-bit Write Address (Rw)
    -- and lights up the one corresponding wire (from 0 to 31).
	write_decoder: decoder port map (
		A => Rw,
		Y => decode_out
	);
	
    -- This 'generate' loop creates all 32 registers
	reg_gen_loop: for i in 0 to 31 generate
	
		-- The write enable for a single register (e.g., register #5)
        -- is ONLY '1' if the main 'RegWr' signal is '1'
        -- AND the decoder has selected register #5 (decode_out(5) is '1').
		write_enable_per_reg(i) <= RegWr and decode_out(i);
		
        -- Create one 32-bit register
		reg_instance: n_bit_register port map (
			data_in   => busW, -- All regs get data from the same 'busW'
			Clk       => Clk,
			write_en  => write_enable_per_reg(i), -- Use its unique enable
			data_out  => read_regs_array(i) -- Connect its output to the array
		);
		
	end generate reg_gen_loop;
	
	
    -- (4) Build the "Read Logic"
    
    -- This is the first Read Port. It's a giant 32-to-1 multiplexer.
    -- It takes the full array of 32 register outputs as its input.
    -- The 'Ra' address selects which one to send to 'busA'.
	read_mux_A: mux_32to1 port map ( 
		data   => read_regs_array,
		sel    => Ra,
		result => busA
    );

    -- This is the second Read Port. It's an identical multiplexer.
    -- The 'Rb' address selects which register to send to 'busB'.
	read_mux_B: mux_32to1 port map ( 
		data   => read_regs_array,
		sel    => Rb,
		result => busB
    );
	
end Behavioral;