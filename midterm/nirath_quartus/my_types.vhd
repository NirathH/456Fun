library IEEE;
use IEEE.std_logic_1164.ALL;

package my_types is

	type std_logic_2d_2_8 is array(0 to 1) of std_logic_vector( 7 downto 0);

end package my_types;