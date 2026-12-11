----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/12/2026 10:09:33 PM
-- Design Name: 
-- Module Name: top_test - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity top_test is
end top_test;

architecture Behavioral of top_test is
    signal clk : STD_LOGIC := '0';
    signal go : STD_LOGIC := '0';
    
    signal sw0: std_logic := '0';
    signal sw1: std_logic := '0';
    signal sw2: std_logic := '0';
    signal sw3: std_logic := '0';
    signal sw4: std_logic := '0';
    signal sw5: std_logic := '0';
    signal sw6: std_logic := '0';
    signal sw7: std_logic := '0';
    
    signal led : STD_LOGIC_VECTOR(7 DOWNTO 0);
    
    type predictions is array (0 to 15) of integer;
    constant GOLDEN : predictions := (7, 2, 1, 0, 4, 1, 4, 9, 5, 9, 0, 6, 9, 0, 1, 5);
begin

top : entity work.top
    port map (
        clk => clk,
        go => go,
        
        sw0 => sw0,
        sw1 => sw1,
        sw2 => sw2,
        sw3 => sw3,
        sw4 => sw4,
        sw5 => sw5,
        sw6 => sw6,
        sw7 => sw7,
        led => led
    );
    
process 
    variable img : STD_LOGIC_VECTOR(7 DOWNTO 0);
    variable result : integer := 0;
    variable pass : integer := 0;
begin
    for n in 0 to 15 loop
        img := STD_LOGIC_VECTOR(to_unsigned(n, 8));
        sw7 <= img(7);
        sw6 <= img(6);
        sw5 <= img(5);
        sw4 <= img(4);
        sw3 <= img(3);
        sw2 <= img(2);
        sw1 <= img(1);
        sw0 <= img(0);

        go <= '1';
        clk <= '0';
        wait for 1 ns;
        clk <= '1';
        wait for 1 ns;
        go <= '0';

        for i in 1 to 360000 loop
            clk <= '0';
            wait for 1 ns;
            clk <= '1';
            wait for 1 ns;
        end loop;
        
        result := to_integer(UNSIGNED(led(3 DOWNTO 0)));
        if result = GOLDEN(n) then
            pass := pass + 1;
            report "PASS";
        else
            report "FAIL";
        end if;
    end loop;
    
    for i in 1 to 360000 loop -- this is to make the waveform cleaner at the end for the last prediction
        clk <= '0';
        wait for 1 ns;
        clk <= '1';
        wait for 1 ns;
    end loop;
    report "PASSED: " & integer'image(pass) & " OUT OF 16";

    img := STD_LOGIC_VECTOR(to_unsigned(149, 8));
    sw7 <= img(7);
    sw6 <= img(6);
    sw5 <= img(5);
    sw4 <= img(4);
    sw3 <= img(3);
    sw2 <= img(2);
    sw1 <= img(1);
    sw0 <= img(0);

    go <= '1';
    clk <= '0';
    wait for 1 ns;
    clk <= '1';
    wait for 1 ns;
    go <= '0';

    for i in 1 to 360000 loop
        clk <= '0';
        wait for 1 ns;
        clk <= '1';
        wait for 1 ns;
    end loop;

    result := to_integer(UNSIGNED(led(3 DOWNTO 0)));
    if result = 4 then
        report "Image 149 - FAILED SUCCESSFULLY";
    else
        report "Image 149 - PASSED INCORRECTLY";
    end if;
         
    wait;
end process;

end Behavioral;
