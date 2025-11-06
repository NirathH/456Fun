library IEEE;
use IEEE.std_logic_1164.ALL;

entity full_adder is
	port(
		A, B, CarryIn: in std_logic;
		Sum, CarryOut: out std_logic
	);

end full_adder;

architecture full_adder_arch of full_adder is

component half_adder is
	port(
		A, B: in std_logic;
		Sum, Cout: out std_logic
	);

end component;

signal Cout1, Cout2, Sum1: std_logic;

begin

ha1: half_adder port map(
	A => A,
	B => B,
	Sum => Sum1,
	Cout => Cout1
);

ha2: half_adder port map(
	A => Sum1,
	B => CarryIn,
	Sum => Sum,
	Cout => Cout2
);

CarryOut <= Cout1 or Cout2;


end full_adder_arch;