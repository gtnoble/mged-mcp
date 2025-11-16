--  Edge Detection Tool Tests Implementation

with AUnit.Assertions;
with Edge_Detection_Tool;

package body Edge_Detection_Tests is

   use AUnit.Assertions;

   --  Test RGB to grayscale conversion for pure black
   procedure Test_RGB_To_Grayscale_Black (T : in out Test) is
      pragma Unreferenced (T);
      Result : constant Natural :=
        Edge_Detection_Tool.RGB_To_Grayscale (0, 0, 0);
   begin
      Assert (Result = 0,
              "Black (0,0,0) should produce grayscale value 0");
   end Test_RGB_To_Grayscale_Black;

   --  Test RGB to grayscale conversion for pure white
   procedure Test_RGB_To_Grayscale_White (T : in out Test) is
      pragma Unreferenced (T);
      Result : constant Natural :=
        Edge_Detection_Tool.RGB_To_Grayscale (255, 255, 255);
   begin
      Assert (Result = 255,
              "White (255,255,255) should produce grayscale value 255");
   end Test_RGB_To_Grayscale_White;

   --  Test RGB to grayscale conversion for medium gray
   procedure Test_RGB_To_Grayscale_Gray (T : in out Test) is
      pragma Unreferenced (T);
      Result : constant Natural :=
        Edge_Detection_Tool.RGB_To_Grayscale (128, 128, 128);
   begin
      Assert (Result = 128,
              "Gray (128,128,128) should produce grayscale value 128");
   end Test_RGB_To_Grayscale_Gray;

   --  Test NTSC formula correctness
   procedure Test_RGB_To_Grayscale_NTSC (T : in out Test) is
      pragma Unreferenced (T);
      --  Pure red: should be 0.299 * 255 = 76.245 -> 76
      Result_Red : constant Natural :=
        Edge_Detection_Tool.RGB_To_Grayscale (255, 0, 0);
      --  Pure green: should be 0.587 * 255 = 149.685 -> 149
      Result_Green : constant Natural :=
        Edge_Detection_Tool.RGB_To_Grayscale (0, 255, 0);
      --  Pure blue: should be 0.114 * 255 = 29.07 -> 29
      Result_Blue : constant Natural :=
        Edge_Detection_Tool.RGB_To_Grayscale (0, 0, 255);
   begin
      Assert (Result_Red in 76 .. 77,
              "Red (255,0,0) should produce ~76 based on NTSC formula");
      Assert (Result_Green in 149 .. 150,
              "Green (0,255,0) should produce ~149 based on NTSC formula");
      Assert (Result_Blue in 29 .. 30,
              "Blue (0,0,255) should produce ~29 based on NTSC formula");
   end Test_RGB_To_Grayscale_NTSC;

   --  Test grayscale to ASCII conversion for black
   procedure Test_Grayscale_To_ASCII_Black (T : in out Test) is
      pragma Unreferenced (T);
      Result : constant String := Edge_Detection_Tool.Grayscale_To_ASCII (0);
   begin
      Assert (Result = "##",
              "Grayscale 0 should produce '##'");
   end Test_Grayscale_To_ASCII_Black;

   --  Test grayscale to ASCII conversion for white
   procedure Test_Grayscale_To_ASCII_White (T : in out Test) is
      pragma Unreferenced (T);
      Result : constant String := Edge_Detection_Tool.Grayscale_To_ASCII (255);
   begin
      Assert (Result = "  ",
              "Grayscale 255 should produce '  '");
   end Test_Grayscale_To_ASCII_White;

   --  Test threshold at 128
   procedure Test_Grayscale_To_ASCII_Threshold (T : in out Test) is
      pragma Unreferenced (T);
      Result_127 : constant String :=
        Edge_Detection_Tool.Grayscale_To_ASCII (127);
      Result_128 : constant String :=
        Edge_Detection_Tool.Grayscale_To_ASCII (128);
   begin
      Assert (Result_127 = "##",
              "Grayscale 127 should produce '##' (below threshold)");
      Assert (Result_128 = "  ",
              "Grayscale 128 should produce '  ' (at threshold)");
   end Test_Grayscale_To_ASCII_Threshold;

end Edge_Detection_Tests;
