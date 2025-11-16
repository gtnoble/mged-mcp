--  Edge Detection Tool for MGED MCP
--  Renders ASCII art edge detection of currently drawn objects

with MCP_Ada.Schema;
with MCP_Ada.Types;
with MGED_Socket;
with Ada.Strings.Unbounded;

package Edge_Detection_Tool is

   --  Set configuration from CLI arguments
   procedure Set_Configuration
     (Socket_Path : Ada.Strings.Unbounded.Unbounded_String;
      Timeout     : MGED_Socket.Timeout_MS;
      Image_Size  : Natural);

   --  Get tool schema
   function Get_Schema return MCP_Ada.Schema.Tool_Schema;

   --  Execute tool handler
   function Execute
     (Parameters : MCP_Ada.Schema.Parameter_Value_Array)
      return MCP_Ada.Types.Tool_Result;

   --  Convert RGB values to grayscale using NTSC formula
   --  (Exported for testing)
   function RGB_To_Grayscale (R, G, B : Natural) return Natural;

   --  Convert grayscale value to ASCII representation
   --  (Exported for testing)
   function Grayscale_To_ASCII (Gray : Natural) return String;

end Edge_Detection_Tool;
