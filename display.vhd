library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity display_rotator is
    port(
        clk  : in  std_logic;
        pc   : in  std_logic_vector(15 downto 0);
        ram0 : in  std_logic_vector(15 downto 0);
        ram1 : in  std_logic_vector(15 downto 0);
        ram2 : in  std_logic_vector(15 downto 0);
        seg  : out std_logic_vector(6 downto 0);  -- a-g segments
        an   : out std_logic_vector(3 downto 0)   -- 4-digit enable
    );
end display_rotator;

architecture Behavioral of display_rotator is

    signal digit_index   : integer range 0 to 3 := 0;
    signal refresh_cnt   : integer := 0;
    constant REFRESH_MAX : integer := 50000; -- adjust for 1kHz multiplex
    
    signal current_value : std_logic_vector(15 downto 0) := (others => '0');
    signal nibble        : std_logic_vector(3 downto 0);

begin

    -- Refresh counter and digit selection
    process(clk)
    begin
        if rising_edge(clk) then
            if refresh_cnt = REFRESH_MAX then
                refresh_cnt <= 0;
                if digit_index = 3 then
                    digit_index <= 0;
                else
                    digit_index <= digit_index + 1;
                end if;
            else
                refresh_cnt <= refresh_cnt + 1;
            end if;
        end if;
    end process;

    -- Rotate displayed value every 4 digits
    process(clk)
        variable rotate_index : integer range 0 to 3 := 0;
    begin
        if rising_edge(clk) then
            -- select which value to display
            case rotate_index is
                when 0 => current_value <= pc;  -- full PC if desired
                when 1 => current_value <= (others => '0'); current_value(3 downto 0) <= ram0(3 downto 0);
                when 2 => current_value <= (others => '0'); current_value(3 downto 0) <= ram1(3 downto 0);
                when 3 => current_value <= (others => '0'); current_value(3 downto 0) <= ram2(3 downto 0);
                when others => current_value <= pc;
            end case;

            -- Rotate every REFRESH_MAX cycles (~1ms)
            if refresh_cnt = REFRESH_MAX then
                if rotate_index = 3 then
                    rotate_index := 0;
                else
                    rotate_index := rotate_index + 1;
                end if;
            end if;
        end if;
    end process;

    -- Select 4-bit nibble for current digit (always the LSB of current_value)
    nibble <= current_value(3 downto 0);

    -- 7-segment decoder (common cathode)
    process(nibble)
    begin
        case nibble is
            when "0000" => seg <= "0000001"; -- 0
            when "0001" => seg <= "1001111"; -- 1
            when "0010" => seg <= "0010010"; -- 2
            when "0011" => seg <= "0000110"; -- 3
            when "0100" => seg <= "1001100"; -- 4
            when "0101" => seg <= "0100100"; -- 5
            when "0110" => seg <= "0100000"; -- 6
            when "0111" => seg <= "0001111"; -- 7
            when "1000" => seg <= "0000000"; -- 8
            when "1001" => seg <= "0000100"; -- 9
            when "1010" => seg <= "0001000"; -- A
            when "1011" => seg <= "1100000"; -- b
            when "1100" => seg <= "0110001"; -- C
            when "1101" => seg <= "1000010"; -- d
            when "1110" => seg <= "0110000"; -- E
            when "1111" => seg <= "0111000"; -- F
            when others => seg <= "1111111";
        end case;
    end process;

    -- 4-digit anode control (common cathode)
    process(digit_index)
    begin
        case digit_index is
            when 0 => an <= "1110";
            when 1 => an <= "1101";
            when 2 => an <= "1011";
            when 3 => an <= "0111";
            when others => an <= "1111";
        end case;
    end process;

end Behavioral;

