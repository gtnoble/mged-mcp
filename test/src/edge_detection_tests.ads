--  Edge Detection Tool Tests
--  Unit tests for Edge Detection Tool

with AUnit;
with AUnit.Test_Fixtures;

package Edge_Detection_Tests is

   pragma Elaborate_Body;

   type Test is new AUnit.Test_Fixtures.Test_Fixture with null record;

   --  Test RGB to grayscale conversion
   procedure Test_RGB_To_Grayscale_Black (T : in out Test);
   procedure Test_RGB_To_Grayscale_White (T : in out Test);
   procedure Test_RGB_To_Grayscale_Gray (T : in out Test);
   procedure Test_RGB_To_Grayscale_NTSC (T : in out Test);

   --  Test grayscale to ASCII conversion
   procedure Test_Grayscale_To_ASCII_Black (T : in out Test);
   procedure Test_Grayscale_To_ASCII_White (T : in out Test);
   procedure Test_Grayscale_To_ASCII_Threshold (T : in out Test);

end Edge_Detection_Tests;
