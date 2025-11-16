--  MGED MCP Test Suite
--  Main test driver using AUnit framework

with AUnit.Run;
with AUnit.Reporter.Text;
with AUnit.Test_Suites;
with Test_Suites;

procedure MGED_MCP_Test is
   function Suite return AUnit.Test_Suites.Access_Test_Suite
      renames Test_Suites.Suite;

   procedure Run is new AUnit.Run.Test_Runner (Suite);
   Reporter : AUnit.Reporter.Text.Text_Reporter;
begin
   Run (Reporter);
end MGED_MCP_Test;
