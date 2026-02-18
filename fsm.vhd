library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity fsm is
    Port ( rst : in STD_LOGIC;
           clk : in STD_LOGIC;
           btnL : in STD_LOGIC;
           btnR : in STD_LOGIC;
           btnU : in STD_LOGIC;
           sw : in STD_LOGIC_VECTOR (15 downto 0);
           motor : out STD_LOGIC_VECTOR (3 downto 0)
           );
end fsm;

architecture Behavioral of fsm is

type states is (rotateManual, sunrise, track, go_back, sleep);

signal current_state, next_state : states;

signal steps_to_sunrise, total_steps, steps_to_sunset, period : integer := 0;
signal sunrise_counter : integer := 0;
signal track_counter : integer := 0;
signal track_steps : integer := 0;
signal wait_time : integer := 0;
signal wait_counter : integer := 0;
signal done1, done2, done3, done4 : std_logic;

type step_array is array (0 to 3) of STD_LOGIC_VECTOR(3 downto 0);
constant sequence_right : step_array := (
        "0011", "0110", "1100", "1001"
    );
    
constant sequence_left : step_array := (
        "0011", "1001", "1100", "0110"
    );

signal step_index : integer range 0 to 3 := 0;
signal step_counter : integer := 0;
constant step_delay : integer := 1_000_000; --10 ms delay
constant track_delay: integer := 100_000; --1ms delay

signal motor_out : STD_LOGIC_VECTOR(3 downto 0) := "0000";

begin

 motor <= motor_out;

process(sw)
begin

    if sw(0) = '1' then
        steps_to_sunrise <= 689;
        total_steps <= 672;
        wait_time <= 54120000;
        period <= 48036;
    
    elsif sw(1) = '1' then
        steps_to_sunrise <= 621;
        total_steps <= 814;
        wait_time <= 49500000;
        period <= 45332;
    
    elsif sw(2) = '1' then
        steps_to_sunrise <= 524;
        total_steps <= 1002;
        wait_time <= 43560000;
        period <= 42754;
    
    elsif sw(3) = '1' then
        steps_to_sunrise <= 427;
        total_steps <= 1201;
        wait_time <= 37380000;
        period <= 40816;
    
    elsif sw(4) = '1' then
        steps_to_sunrise <= 348;
        total_steps <= 1360;
        wait_time <= 32160000;
        period <= 39882;
    
    elsif sw(5) = '1' then
        steps_to_sunrise <= 308;
        total_steps <= 1434;
        wait_time <= 29400000;
        period <= 39749;
    
    elsif sw(6) = '1' then
        steps_to_sunrise <= 325;
        total_steps <= 1400;
        wait_time <= 30720000;
        period <= 39771;
    
    elsif sw(7) = '1' then
        steps_to_sunrise <= 393;
        total_steps <= 1263;
        wait_time <= 35280000;
        period <= 40475;
    
    elsif sw(8) = '1' then
        steps_to_sunrise <= 484;
        total_steps <= 1081;
        wait_time <= 41220000;
        period <= 41795;
    
    elsif sw(9) = '1' then
        steps_to_sunrise <= 581;
        total_steps <= 888;
        wait_time <= 47100000;
        period <= 44257;
    
    elsif sw(10) = '1' then
        steps_to_sunrise <= 666;
        total_steps <= 717;
        wait_time <= 52620000;
        period <= 47113;
    
    elsif sw(11) = '1' then
        steps_to_sunrise <= 706;
        total_steps <= 638;
        wait_time <= 55560000;
        period <= 48339;
    else 
       steps_to_sunrise <= 689;
       total_steps <= 672;
       wait_time <= 54120000;
       period <= 48036;
    
    end if;
end process;


-- State transition
process(current_state, btnU, done1, done2, done3, done4)
begin
    case current_state is
        when rotateManual =>
            if btnU = '1' then
                next_state <= sunrise;
            else
                next_state <= rotateManual;
            end if;
        when sunrise =>
            if done1 = '1' then
                next_state <= track;
            else
                next_state <= sunrise;
            end if;
            
        when track =>
            if done2 = '1' then
                next_state <= go_back;
            else
                next_state <= track;
            end if;
        when go_back =>
            if done3 = '1' then
                next_state <= sleep;
            else
                next_state <= go_back;
            end if;
        when sleep =>
            if done4 = '1' then
                next_state <= track;
            else
                next_state <= sleep;
            end if;
   
        when others =>
            next_state <= rotateManual;
    end case;
end process;


process (clk, rst)
begin

    if rst = '1' then
        current_state <= rotateManual;
    elsif rising_edge(clk) then
            current_state <= next_state;
    end if;
end process;



-- BIIIG PROCESS
process(clk, rst)
    
begin
    if rst = '1' then
        step_index <= 0;
        step_counter <= 0;
        motor_out <= "0000";
        sunrise_counter <= 0;
        track_counter <= 0;
        steps_to_sunset <= total_steps;
        track_steps <= total_steps;
        wait_counter <= wait_time;
        
        done1 <= '0';
        done2 <= '0';
        done3 <= '0';
        done4 <= '0'; 
        
    elsif rising_edge(clk) then
        
        case current_state is

            when rotateManual =>
                if (btnL = '1' or btnR = '1') then
                    if step_counter = 0 then
                        if btnR = '1' then
                            motor_out <= sequence_right(step_index);
                            step_index <= (step_index + 1) mod 4;
                        elsif btnL = '1' then
                            motor_out <= sequence_left(step_index);
                            step_index <= (step_index + 1) mod 4;
                        end if;
                        step_counter <= step_delay;
                    else
                        step_counter <= step_counter - 1;
                    end if;
                else
                    step_counter <= 0;
                    step_index <= 0;
                    motor_out <= "0000";
                end if;

            when sunrise =>
                if sunrise_counter < steps_to_sunrise then
                    if step_counter = 0 then
                        motor_out <= sequence_right(step_index);
                        step_index <= (step_index + 1) mod 4;
                        step_counter <= step_delay;
                        sunrise_counter <= sunrise_counter + 1;
                    else
                        step_counter <= step_counter - 1;
                    end if;
                else
                    done1 <= '1';
                end if;
                       
            when track =>
            done3 <= '0'; --ne pregatim pt urmatorul state  
            
               if steps_to_sunset <= 0 then
                     steps_to_sunset <= total_steps;                           
                     done2 <= '1';               
              end if;
               
               if step_counter = track_delay then  -- track delayul este divizorul de 1ms
                   track_counter <= track_counter + 1; --track counterul se incrementeaza in fiecare 1ms
                   step_counter <= 0;
               end if;
                    
               if track_counter = period then
                   track_counter <= 0;
                   motor_out <= sequence_right(step_index);
                   step_index <= (step_index + 1) mod 4;
                   steps_to_sunset <= steps_to_sunset - 1;
                else
                   step_counter <= step_counter + 1; --step counterul se incrementeaza cu frecventa clockului
                end if;     


            when go_back =>
                done4 <= '0';  -- ne pregatim pt urmatorul state
                
                if track_steps > 0 then
                    if step_counter = 0 then
                        motor_out <= sequence_left(step_index);
                        step_index <= (step_index + 1) mod 4;
                        step_counter <= step_delay;
                        track_steps <= track_steps - 1;
                    else
                        step_counter <= step_counter - 1;
                    end if;
                else
                    track_steps <= total_steps; --update pentru urmatorul ciclu
                    done3 <= '1';
                    
                end if;
            
            
            when sleep =>
            done2 <= '0'; --ne pregatim pt urmatorul state
                    if wait_counter = 0 then
                        wait_counter <= wait_time; --pentru urmatorul ciclu
                        step_counter <= 0;
                        done4 <= '1';                                    
                    else
                        step_counter <= step_counter + 1; --1se incrementeaza cu frecventa clockului
                            if step_counter = track_delay then
                                wait_counter <= wait_counter - 1;
                            end if;
                    end if;
            end case;
    end if;
end process;
end Behavioral;
