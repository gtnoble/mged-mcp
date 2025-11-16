--  MGED MCP Test Suite Aggregation
--  Collects all test cases into a single suite

with AUnit.Test_Suites;

package Test_Suites is

   function Suite return AUnit.Test_Suites.Access_Test_Suite;

end Test_Suites;
