library IEEE;
use IEEE.std_logic_1164.ALL;

entity n_bit_register is
	generic(N: integer := 32);
	port( data_in: in std_logic_vector(N-1 downto 0);
			Clk: in std_logic;
			write_en: in std_logic;
			data_out: out std_logic_vector(N-1 downto 0)
	);

end n_bit_register;

architecture n_bit_register_arch of n_bit_register is

component D_FlipFlop is
	port(
		D,  En, Clk: in std_logic;
		Q, notQ: out std_logic
	);
end component;

begin

	generate_n_register: for i in 0 to N-1 generate
		D_FF: D_FlipFlop port map(
			D => data_in(i),
			En => write_en,
			Clk => Clk,
			Q => data_out(i)
		);
	end generate generate_n_register;

end n_bit_register_arch;