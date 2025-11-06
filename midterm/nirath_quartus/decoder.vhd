library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.numeric_std.ALL;

entity decoder is
    generic (
        N : integer := 5;  -- number of input bits
        M : integer := 32   -- number of output lines
    );
    Port (
        A : in STD_LOGIC_VECTOR(N-1 downto 0);
        Y : out STD_LOGIC_VECTOR(M-1 downto 0)
    );
end decoder;

architecture Behavioral of decoder is
begin
    process(A)
    begin
        -- Initialize all outputs to '0'
        Y <= (others => '0');
        
        if (to_integer(unsigned(A)) < M) then
            Y(to_integer(unsigned(A))) <= '1';
        end if;
    end process;
end Behavioral;
