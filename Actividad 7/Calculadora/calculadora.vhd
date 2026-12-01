library ieee;
use ieee.numeric_std.all;       -- signal y por el shift
use ieee.math_real.all; 
use ieee.std_logic_1164.all;    

entity calculadora is
  port(
    clk : in std_logic;
    x0,x1,x2,x3,x4,x5,x6,x7 : in std_logic;
    exa : out std_logic_vector(6 downto 0);
    z : out std_logic;
  );
end entity

architecture arch of calculadora is
   signal a,b : std_logic_vector(31 downto 0);
   signal y : std_logic_vector(31 downto 0);
   signal sel_fn : std_logic_vector(3 downto 0);
   signal z_alu : std_logic;
   signal p_x4 : std_logic;
   signal p_x5 : std_logic;
   signal p_x6 : std_logic;  
   signal p_x7 : std_logic;
   signal seg : std_logic_vector(3 downto 0); 

   component alu is
      generic( 
         w : natural := 32);
      port(
         a : in std_logic_vector(w-1 downto 0);
         b : in std_logic_vector(w-1 downto 0);
         y : out std_logic_vector(w-1 downto 0);
         z : out std_logic;
         sel_fn : in std_logic_vector(3 downto 0)
      );
   end component;

   component detector_flanco is
      port(
         clk     : in  std_logic;
         s      : in  std_logic;   -- interruptor
         pulso   : out std_logic
      );
   end component;

   component dec_7seg is
      port (
         y     : in  std_logic_vector(3 downto 0);
         resultado     : out std_logic_vector(6 downto 0)  -- abcdefg
      );
   end component;
begin
    sel_fn <= x3 & x2 & x1 & x0; -- carga de la funcion a realizar en la ALU

    DF_x4 : detector_flanco port map( --cargar en A
    clk => clk, 
    s => x4, 
    pulso => p_x4
    );

    DF_x5 : detector_flanco port map( --cargar en B
    clk => clk, 
    s => x5, 
    pulso => p_x5
    );

    DF_x6 : detector_flanco port map( --cargar resultado en A
    clk => clk, 
    s => x6, 
    pulso => p_x6
    );

    DF_x7 : detector_flanco port map( -- mostrar A o B
    clk => clk,
    s => x7,
    pulso => p_x7
    );

    ALU1 : alu port map(
    a => a,
    b => b,
    y => y,
    z => z_alu,
    sel_fn => sel_fn
    );

    mostrar : dec_7seg port map(
    y => seg(3 downto 0),
    resultado => exa (6 downto 0)
    );

   process(clk)
   begin
      if rising_edge(clk) then
        -- cargar A
        if p_x4 = '1' then
            a(3 downto 0) <= x3 & x2 & x1 & x0;
            a(31 downto 4) <= (others => '0');
        end if;

        -- cargar B
        if p_x5 = '1' then
            b(3 downto 0) <= x3 & x2 & x1 & x0;
            b(31 downto 4) <= (others => '0');
        end if;

        -- cargar resultado en A
        if p_x6 = '1' then
            a <= y;
        end if;
        -- mostrar A o B
        if p_x7 = '1' then
            seg <= b(3 downto 0);
        else 
            seg <= a(3 downto 0);
        end if;
      end if;
   end process;
   z <= z_alu;

end architecture;
