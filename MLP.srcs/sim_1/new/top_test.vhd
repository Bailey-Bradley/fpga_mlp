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
    constant GOLDEN : predictions := (7, 2, 1, 0, 4, 1, 4, 9, 5, 9, 0, 6, 9, 0, 1, 5); -- from golden.csv
    type int_array is array (natural range <>) of integer;
    constant GOLD_HIDDEN : int_array(0 to 63) := ( -- from provided .mem files
        435, 236, 205, 233, 81, 105, 415, 144, 405, 0, 0, 64, 492, 0, 0, 21,
        0, 110, 0, 107, 221, 61, 156, 452, 121, 0, 0, 440, 0, 0, 127, 218,
        33, 27, 0, 237, 673, 480, 0, 280, 0, 119, 177, 362, 144, 249, 9, 47,
        0, 489, 0, 384, 0, 677, 270, 363, 274, 430, 365, 0, 147, 547, 221, 23);
    constant GOLD_LOGITS : int_array(0 to 9) := (-58931, -172892, -15305, -10076, -117444, -59823, -173423, 105257, -51217, -46554);
    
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
    
golden_check : process(clk) -- you need to set the file properties to vhdl 2008 for this to work, its the only way to see ram in a testbench
    alias state is << signal .top_test.top.state_reg : std_logic_vector(1 downto 0) >>;
    alias src is << signal .top_test.top.neuron_src_index : std_logic_vector(9 downto 0) >>;
    alias dst is << signal .top_test.top.neuron_dst_index : std_logic_vector(6 downto 0) >>;
    alias done is << signal .top_test.top.neuron_updater_done : std_logic >>;
    alias val is << signal .top_test.top.new_neuron_value : std_logic_vector(31 downto 0) >>;
    variable img1 : boolean := true;
    variable val_int, dst_int : integer := 0;
    variable error : integer := 0;
begin
    if rising_edge(clk) and img1 and done = '1' then
        dst_int := to_integer(unsigned(dst));
        val_int := to_integer(signed(val));

        if state = "01" and unsigned(src) = 783 then
            if val_int < 0 then
                val_int := 0;
            end if;
            if val_int /= GOLD_HIDDEN(dst_int) then
                report "hidden error " & integer'image(GOLD_HIDDEN(dst_int));
                error := error + 1;
            end if;
        elsif state = "10" and unsigned(src) = 63 then
            if val_int /= GOLD_LOGITS(dst_int) then
                report "logit error " & integer'image(GOLD_LOGITS(dst_int));
                error := error + 1;
            end if;
            if dst_int = 9 then
                img1 := false;
                report "Finished hidden layers and logit testing. Error count " & integer'image(error);
            end if;
        end if;
    end if;
end process;
    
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
