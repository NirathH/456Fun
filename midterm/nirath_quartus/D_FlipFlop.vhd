library IEEE;
use IEEE.std_logic_1164.ALL;


entity D_FlipFlop is
	port(
		D,  En, Clk: in std_logic;
		Q, notQ: out std_logic
	);
end D_FlipFlop;

architecture D_FlipFlop_arch of D_FlipFlop is

component D_Latch is
	port(
		D,  En, Clk: in std_logic;
		Q, notQ: out std_logic
	);
end component;

signal notClk, Q1_signal: std_logic;

begin

notClk <= not Clk;

D1: D_Latch port map(
	D => D,
	Clk => notClk,
	En => En,
	Q => Q1_signal
);

D2: D_Latch port map(
	D => Q1_signal,
	Clk => Clk,
	En => En,
	Q => Q,
	notQ => notQ
);


end D_FlipFlop_arch;