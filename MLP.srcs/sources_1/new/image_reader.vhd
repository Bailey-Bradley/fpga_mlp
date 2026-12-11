library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library xil_defaultlib;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity image_reader is
    port (
        clk : in STD_LOGIC;
        en : in STD_LOGIC;
        addr : in STD_LOGIC_VECTOR(9 downto 0);
        dout : out STD_LOGIC;
        
        sw0 : in STD_LOGIC;
        sw1 : in STD_LOGIC;
        sw2 : in STD_LOGIC;
        sw3 : in STD_LOGIC;
        sw4 : in STD_LOGIC;
        sw5 : in STD_LOGIC;
        sw6 : in STD_LOGIC;
        sw7 : in STD_LOGIC
    );
end image_reader;

architecture Behavioral of image_reader is
    signal addr_reg : STD_LOGIC_VECTOR(17 downto 0);
    signal switch_vector : STD_LOGIC_VECTOR(7 downto 0);
begin

input_mem : entity xil_defaultlib.input_mem
port map (
    clka => clk,
    ena => en,
    wea => "0",
    addra => addr_reg,
    dina => "0",
    douta(0) => dout
);

switch_vector <= sw7 & sw6 & sw5 & sw4 & sw3 & sw2 & sw1 & sw0;

process(clk)
begin
    if rising_edge(clk) then
        addr_reg <= STD_LOGIC_VECTOR(resize(resize(unsigned(addr), 18) + resize(unsigned(switch_vector), 18) * 784, 18));
    end if;
end process;

end Behavioral;
