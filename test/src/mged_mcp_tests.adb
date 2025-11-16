--  MGED MCP Tests Implementation

with AUnit.Assertions;
with MGED_MCP_Tool;
with MGED_Socket;
with MCP_Ada.Schema;
with Ada.Strings.Unbounded;

package body MGED_MCP_Tests is

   use AUnit.Assertions;
   use Ada.Strings.Unbounded;
   use MCP_Ada.Schema;

   --  Test converting empty parameter array
   procedure Test_Convert_Empty_Array (T : in out Test) is
      pragma Unreferenced (T);
      Empty_Params : constant Parameter_Value_Vectors.Vector :=
        Parameter_Value_Vectors.Empty_Vector;
      Result : constant MGED_Socket.String_Array :=
        MGED_MCP_Tool.Convert_Parameters_To_String_Array (Empty_Params);
   begin
      Assert (Result'Length = 0,
              "Empty parameter vector should produce empty array");
   end Test_Convert_Empty_Array;

   --  Test converting single string parameter
   procedure Test_Convert_Single_String (T : in out Test) is
      pragma Unreferenced (T);
      Params : Parameter_Value_Vectors.Vector;
   begin
      --  Create a single string parameter value using helper function
      Params.Append (new Parameter_Value'(Create_String_Value ("arg", "test_arg")));

      --  Convert to String_Array
      declare
         Result : constant MGED_Socket.String_Array :=
           MGED_MCP_Tool.Convert_Parameters_To_String_Array (Params);
      begin
         Assert (Result'Length = 1,
                 "Single parameter should produce array of length 1");
         Assert (To_String (Result (1)) = "test_arg",
                 "Parameter value should be preserved");
      end;
   end Test_Convert_Single_String;

   --  Test converting multiple string parameters
   procedure Test_Convert_Multiple_Strings (T : in out Test) is
      pragma Unreferenced (T);
      Params : Parameter_Value_Vectors.Vector;
   begin
      --  Create multiple string parameter values using helper function
      Params.Append (new Parameter_Value'(Create_String_Value ("arg1", "arg1")));
      Params.Append (new Parameter_Value'(Create_String_Value ("arg2", "arg2")));
      Params.Append (new Parameter_Value'(Create_String_Value ("arg3", "arg3")));

      --  Convert to String_Array
      declare
         Result : constant MGED_Socket.String_Array :=
           MGED_MCP_Tool.Convert_Parameters_To_String_Array (Params);
      begin
         Assert (Result'Length = 3,
                 "Three parameters should produce array of length 3");
         Assert (To_String (Result (1)) = "arg1",
                 "First parameter value should be 'arg1'");
         Assert (To_String (Result (2)) = "arg2",
                 "Second parameter value should be 'arg2'");
         Assert (To_String (Result (3)) = "arg3",
                 "Third parameter value should be 'arg3'");
      end;
   end Test_Convert_Multiple_Strings;

end MGED_MCP_Tests;
