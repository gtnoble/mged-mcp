--  MGED MCP Tool Handler
--  Provides the execute_mged_command tool schema and handler

with MCP_Ada.Schema;
with MCP_Ada.Types;
with MGED_Socket;
with Ada.Strings.Unbounded;

package MGED_MCP_Tool is

   --  Set configuration from CLI arguments
   procedure Set_Configuration
     (Socket_Path : Ada.Strings.Unbounded.Unbounded_String;
      Timeout     : MGED_Socket.Timeout_MS);

   --  Get tool schema
   function Get_Schema return MCP_Ada.Schema.Tool_Schema;

   --  Convert MCP parameter array to MGED String_Array
   --  (Exported for testing)
   function Convert_Parameters_To_String_Array
     (Params : MCP_Ada.Schema.Parameter_Value_Vectors.Vector)
      return MGED_Socket.String_Array;

   --  Execute tool handler
   function Execute
     (Parameters : MCP_Ada.Schema.Parameter_Value_Array)
      return MCP_Ada.Types.Tool_Result;

end MGED_MCP_Tool;
