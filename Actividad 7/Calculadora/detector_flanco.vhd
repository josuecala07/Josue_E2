library ieee;
use ieee.std_logic_1164.all;

entity detector_flanco is
    port(
        clk     : in  std_logic;
        s      : in  std_logic;   -- interruptor
        pulso   : out std_logic
    );
end detector_flanco;

architecture arch of detector_flanco is
    signal sw_anterior : std_logic := '0';
begin

    process(clk)
    begin
        if rising_edge(clk) then

            -- Detecta transición 0 -> 1
            if s = '1' and sw_anterior = '0' then
                pulso <= '1';
            else
                pulso <= '0';
            end if;

            sw_anterior <= s;

        end if;
    end process;

end arch;