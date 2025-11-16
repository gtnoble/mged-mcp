--  MGED MCP Tool Handler Implementation

with MCP_Ada.Schema.Builder;
with MCP_Ada.Schema.Params;
with MGED_Socket.Client;
with MGED_Socket.Exceptions;
with Ada.Exceptions;

package body MGED_MCP_Tool is

   use Ada.Strings.Unbounded;

   --  Configuration (set from main procedure)
   Socket_Path : Unbounded_String;
   Timeout     : MGED_Socket.Timeout_MS := MGED_Socket.Default_Timeout;

   --  Set configuration from CLI arguments
   procedure Set_Configuration
     (Socket_Path : Unbounded_String;
      Timeout     : MGED_Socket.Timeout_MS)
   is
   begin
      MGED_MCP_Tool.Socket_Path := Socket_Path;
      MGED_MCP_Tool.Timeout := Timeout;
   end Set_Configuration;

   --  Get tool schema
   function Get_Schema return MCP_Ada.Schema.Tool_Schema is
      use MCP_Ada.Schema.Builder;
      use MCP_Ada.Schema;
   begin
      return Create_Tool
        ("execute_mged_command",
         "Execute arbitrary MGED geometry editing command. " &
         "Commands are passed directly to MGED without validation.")
        .Add_String_Param
          ("command",
           "MGED command name (e.g., 'ls', 'in', 'tops', 'units')",
           Required => True)
        .Add_Array_Param
          ("arguments",
           "Command arguments as array of strings. " &
           "Omit for commands with no arguments.",
           Element_Kind => String_Value,
           Required     => False)
        .Build;
   end Get_Schema;

   --  Convert MCP parameter array to MGED String_Array
   function Convert_Parameters_To_String_Array
     (Params : MCP_Ada.Schema.Parameter_Value_Vectors.Vector)
      return MGED_Socket.String_Array
   is
      use MCP_Ada.Schema;
      Result : MGED_Socket.String_Array (1 .. Natural (Params.Length));
      Index  : Positive := 1;
   begin
      for Param_Access of Params loop
         if Param_Access /= null
           and then Param_Access.Kind = String_Value
         then
            Result (Index) := Param_Access.String_Val;
            Index := Index + 1;
         end if;
      end loop;
      return Result;
   end Convert_Parameters_To_String_Array;

   --  Execute tool handler
   function Execute
     (Parameters : MCP_Ada.Schema.Parameter_Value_Array)
      return MCP_Ada.Types.Tool_Result
   is
      use MCP_Ada.Schema;
      use MCP_Ada.Schema.Params;
      use MCP_Ada.Types;

      --  Extract validated parameters
      Command : constant String :=
        Get_String_Parameter (Parameters, "command");

      --  Get optional arguments (empty vector if not provided)
      Args_Param : constant Parameter_Value_Vectors.Vector :=
        Get_Array_Parameter
          (Parameters,
           "arguments",
           Parameter_Value_Vectors.Empty_Vector);

      --  Create MGED connection (automatic cleanup on scope exit)
      Conn : aliased MGED_Socket.Connection;

   begin
      --  Connect to MGED socket
      MGED_Socket.Client.Connect (Conn, To_String (Socket_Path), Timeout);

      --  Execute command based on number of arguments
      if Natural (Args_Param.Length) = 0 then
         --  No arguments - use zero-arg overload
         declare
            Result : constant String :=
              MGED_Socket.Client.Execute_Command (Conn, Command);
         begin
            return Create_Text_Result (Result);
         end;

      else
         --  Convert parameter vector to MGED String_Array
         declare
            MGED_Args : constant MGED_Socket.String_Array :=
              Convert_Parameters_To_String_Array (Args_Param);
            Result : constant String :=
              MGED_Socket.Client.Execute_Command (Conn, Command, MGED_Args);
         begin
            return Create_Text_Result (Result);
         end;
      end if;

   exception
      when E : MGED_Socket.Exceptions.Connection_Error =>
         return Create_Error_Result
           ("Connection failed: " & Ada.Exceptions.Exception_Message (E));
      when E : MGED_Socket.Exceptions.Command_Error =>
         return Create_Error_Result
           ("MGED command error: " & Ada.Exceptions.Exception_Message (E));
      when E : MGED_Socket.Exceptions.Timeout_Error =>
         return Create_Error_Result
           ("Command timed out: " & Ada.Exceptions.Exception_Message (E));
      when E : MGED_Socket.Exceptions.Invalid_Input_Error =>
         return Create_Error_Result
           ("Invalid input: " & Ada.Exceptions.Exception_Message (E));
      when E : others =>
         return Create_Error_Result
           ("Unexpected error: " & Ada.Exceptions.Exception_Message (E));
   end Execute;

end MGED_MCP_Tool;
