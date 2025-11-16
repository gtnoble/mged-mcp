--  MGED MCP Test Suite Aggregation Implementation

with AUnit.Test_Suites;
with AUnit.Test_Caller;
with MGED_MCP_Tests;
with Edge_Detection_Tests;

package body Test_Suites is

   Result : aliased AUnit.Test_Suites.Test_Suite;

   package MGED_MCP_Caller is new AUnit.Test_Caller
     (MGED_MCP_Tests.Test);

   package Edge_Detection_Caller is new AUnit.Test_Caller
     (Edge_Detection_Tests.Test);

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
   begin
      --  Register MGED MCP parameter conversion tests
      Result.Add_Test (MGED_MCP_Caller.Create
         ("Test Convert Empty Array",
          MGED_MCP_Tests.Test_Convert_Empty_Array'Access));

      Result.Add_Test (MGED_MCP_Caller.Create
         ("Test Convert Single String",
          MGED_MCP_Tests.Test_Convert_Single_String'Access));

      Result.Add_Test (MGED_MCP_Caller.Create
         ("Test Convert Multiple Strings",
          MGED_MCP_Tests.Test_Convert_Multiple_Strings'Access));

      --  Register Edge Detection RGB to grayscale tests
      Result.Add_Test (Edge_Detection_Caller.Create
         ("Test RGB To Grayscale Black",
          Edge_Detection_Tests.Test_RGB_To_Grayscale_Black'Access));

      Result.Add_Test (Edge_Detection_Caller.Create
         ("Test RGB To Grayscale White",
          Edge_Detection_Tests.Test_RGB_To_Grayscale_White'Access));

      Result.Add_Test (Edge_Detection_Caller.Create
         ("Test RGB To Grayscale Gray",
          Edge_Detection_Tests.Test_RGB_To_Grayscale_Gray'Access));

      Result.Add_Test (Edge_Detection_Caller.Create
         ("Test RGB To Grayscale NTSC",
          Edge_Detection_Tests.Test_RGB_To_Grayscale_NTSC'Access));

      --  Register Edge Detection grayscale to ASCII tests
      Result.Add_Test (Edge_Detection_Caller.Create
         ("Test Grayscale To ASCII Black",
          Edge_Detection_Tests.Test_Grayscale_To_ASCII_Black'Access));

      Result.Add_Test (Edge_Detection_Caller.Create
         ("Test Grayscale To ASCII White",
          Edge_Detection_Tests.Test_Grayscale_To_ASCII_White'Access));

      Result.Add_Test (Edge_Detection_Caller.Create
         ("Test Grayscale To ASCII Threshold",
          Edge_Detection_Tests.Test_Grayscale_To_ASCII_Threshold'Access));

      return Result'Access;
   end Suite;

end Test_Suites;