library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity xadc_reader is
    Port (
        clk     : in  STD_LOGIC;
        v_out   : out STD_LOGIC_VECTOR(11 downto 0); 
        vp_in   : in  STD_LOGIC;
        vn_in   : in  STD_LOGIC
    );
end xadc_reader;

architecture Behavioral of xadc_reader is

    signal do_out     : STD_LOGIC_VECTOR(15 downto 0);
    signal drdy       : STD_LOGIC;
    signal daddr      : STD_LOGIC_VECTOR(6 downto 0) := "0000000"; 
    signal enable     : STD_LOGIC := '1';

    component XADC
        port (
            CONVST      : in  STD_LOGIC := '0';
            CONVSTCLK   : in  STD_LOGIC := '0';
            DADDR       : in  STD_LOGIC_VECTOR(6 downto 0);
            DCLK        : in  STD_LOGIC;
            DEN         : in  STD_LOGIC;
            DI          : in  STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
            DWE         : in  STD_LOGIC := '0';
            RESET       : in  STD_LOGIC := '0';
            VAUXN       : in  STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
            VAUXP       : in  STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
            VN          : in  STD_LOGIC;
            VP          : in  STD_LOGIC;
            BUSY        : out STD_LOGIC;
            CHANNEL     : out STD_LOGIC_VECTOR(4 downto 0);
            DO          : out STD_LOGIC_VECTOR(15 downto 0);
            DRDY        : out STD_LOGIC;
            EOC         : out STD_LOGIC;
            EOS         : out STD_LOGIC;
            ALM         : out STD_LOGIC_VECTOR(7 downto 0);
            OT          : out STD_LOGIC
        );
    end component;

begin

    xadc_inst : XADC
        port map (
            DCLK    => clk,
            DEN     => enable,
            DADDR   => daddr,
            DO      => do_out,
            DRDY    => drdy,
            VP      => vp_in,
            VN      => vn_in
        );

    
    process(clk)
    begin
        if rising_edge(clk) then
            if drdy = '1' then
                v_out <= do_out(15 downto 4);  
            end if;
        end if;
    end process;

end Behavioral;
