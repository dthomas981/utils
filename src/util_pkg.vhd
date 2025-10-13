
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package util_pkg is

   -- returns a std_logic_vector of specified length with all values set to '0'
   function zeros (length : natural) return std_logic_vector;

   -- returns a std_logic_vector of specified length with all values set to '1'
   function ones (length : natural) return std_logic_vector;

   -- sign extends a std_logic_vector to the specified output_size
   function sign_extend (input_vector : std_logic_vector; output_size : natural) return std_logic_vector;

   -- assumes input vector is less than 32 bits
   function sign_extend_32 (input_vector : std_logic_vector) return std_logic_vector;

   -- find the minimum bit width required to represent a number of elements
   -- example: input_natural of 4 returns 2
   -- only use this on constants.
   function min_width (input_natural : natural) return natural;

   -- shifts all bits in a std_logic_vector left by the specified amount,
   -- filling in the right-most bits with '0'
   function shift_left (input_vector : std_logic_vector; shift_amt : natural) return std_logic_vector;

   -- Logical AND of every bit in the provided logic vector
   -- Prefer unary and if using VHDL-2008
   function and_reduce (input_vector : std_logic_vector) return std_logic;

   -- Logical OR of every bit in the provided logic vector
   -- Prefer unary or if using VHDL-2008
   function or_reduce (input_vector : std_logic_vector) return std_logic;

   -- Reverse the order of bits in the vector
   function bit_reflect (input_vector : std_logic_vector) return std_logic_vector;

   -- common vector sizes as types
   type slv8 is array (7 downto 0) of std_logic;
   type slv16 is array (15 downto 0) of std_logic;
   type slv32 is array (31 downto 0) of std_logic;
   type slv64 is array (63 downto 0) of std_logic;
    
   -- common array types
   type slv8_array is array (natural range <>) of std_logic_vector(7 downto 0);
   type slv16_array is array (natural range <>) of std_logic_vector(15 downto 0);
   type slv32_array is array (natural range <>) of std_logic_vector(31 downto 0);
   type slv64_array is array (natural range <>) of std_logic_vector(63 downto 0);

   -- for swapping between endians
   function byteswap64 (input_vector : std_logic_vector) return std_logic_vector;
   function byteswap32 (input_vector : std_logic_vector) return std_logic_vector;
   function byteswap16 (input_vector : std_logic_vector) return std_logic_vector;
   function byteswap(input_vector: std_logic_vector; byte_width : natural) return std_logic_vector;

end package;

package body util_pkg is

   function zeros (length : natural) return std_logic_vector is
      variable z : std_logic_vector(length-1 downto 0);
   begin
      z := (others => '0');
      return z;
   end zeros;

   function ones (length : natural) return std_logic_vector is
      variable o : std_logic_vector(length-1 downto 0);
   begin
      o := (others => '1');
      return o;
   end ones;

   function sign_extend (input_vector : std_logic_vector; output_size : natural) return std_logic_vector is
   begin
      return std_logic_vector(resize(signed(input_vector), output_size));
   end sign_extend;

   function sign_extend_32 (input_vector : std_logic_vector) return std_logic_vector is
   begin
      return sign_extend(input_vector, 32);
   end sign_extend_32;

   function min_width (input_natural : natural) return natural is
   begin
      for i in 0 to natural'high loop
         if(2**i >= input_natural) then
            return i;
         end if;
      end loop;
   end min_width;

   function shift_left (input_vector : std_logic_vector; shift_amt : natural) return std_logic_vector is
   begin
      return std_logic_vector(shift_left(unsigned(input_vector), shift_amt));
   end shift_left;

   function and_reduce (input_vector : std_logic_vector) return std_logic is
      variable result : std_logic := '1';
   begin
      for i in input_vector'range loop
         result := result and input_vector(i);
      end loop;

      return result;
   end and_reduce;

   function or_reduce (input_vector : std_logic_vector) return std_logic is
      variable result : std_logic := '0';
   begin
      for i in input_vector'range loop
         result := result or input_vector(i);
      end loop;

      return result;
   end or_reduce;

   function bit_reflect (input_vector : std_logic_vector) return std_logic_vector is
      variable result : std_logic_vector(input_vector'range);
   begin
      for i in input_vector'range loop
         result(result'left-i) := input_vector(i);
      end loop;
      return result;
   end bit_reflect;

   -- for swapping endianness
   function byteswap64 (input_vector : std_logic_vector) return std_logic_vector is
   begin
      return (byteswap32(input_vector(31 downto 0)) & byteswap32(input_vector(63 downto 32)));
   end byteswap64;

   -- for swapping endianness
   function byteswap32 (input_vector : std_logic_vector) return std_logic_vector is
   begin
      return (byteswap16(input_vector(15 downto 0)) & byteswap16(input_vector(31 downto 16)));
   end byteswap32;

   -- for swapping endianness
   function byteswap16 (input_vector : std_logic_vector) return std_logic_vector is
   begin
      return (input_vector(7 downto 0) & input_vector(15 downto 8));
   end byteswap16;

   -- for swapping endianness
   function byteswap(input_vector: std_logic_vector; byte_width : natural) return std_logic_vector is
      variable result : std_logic_vector(input_vector'range);
   begin
      for i in 0 to byte_width-1 loop
         result(8*(i+1)-1 downto 8*i) := input_vector((byte_width-i)*8-1 downto ((byte_width-i)-1)*8);
      end loop;

      return result;
   end byteswap;

end package body;
