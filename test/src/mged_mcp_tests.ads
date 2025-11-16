--  MGED MCP Tests
--  Unit tests for MGED MCP Server
--
--  Tests are added here as testable functions naturally emerge
--  during development. Currently, the implementation uses inline
--  logic, so no tests are needed yet.
--
--  Potential future tests:
--  - CLI argument parsing (if extracted to separate function)
--  - Parameter array to String_Array conversion (if extracted)
--  - Error message formatting (if extracted)

with AUnit;
with AUnit.Test_Fixtures;

package MGED_MCP_Tests is

   pragma Elaborate_Body;

   type Test is new AUnit.Test_Fixtures.Test_Fixture with null record;

   --  Test parameter conversion
   procedure Test_Convert_Empty_Array (T : in out Test);
   procedure Test_Convert_Single_String (T : in out Test);
   procedure Test_Convert_Multiple_Strings (T : in out Test);

end MGED_MCP_Tests;
