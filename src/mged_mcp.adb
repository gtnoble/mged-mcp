--  MGED MCP Server
--  MCP server for BRL-CAD MGED geometry editing via socket interface
--
--  Usage: mged_mcp <socket_path> [--timeout <ms>]
--  Example: mged_mcp /tmp/mged.sock --timeout 10000

with MCP_Ada.Server;
with MGED_Socket;
with MGED_MCP_Tool;
with Edge_Detection_Tool;
with Ada.Command_Line;
with Ada.Text_IO;
with Ada.Strings.Unbounded;

procedure Mged_Mcp is

   use Ada.Strings.Unbounded;
   use Ada.Text_IO;
   use Ada.Command_Line;

   --  Configuration (set from CLI arguments)
   Socket_Path : Unbounded_String;
   Timeout     : MGED_Socket.Timeout_MS := MGED_Socket.Default_Timeout;
   Image_Size  : Natural := 128;

   --  Server instance
   Server : MCP_Ada.Server.MCP_Server;
   Config : MCP_Ada.Server.Server_Config;

begin
   --  Parse CLI arguments
   if Argument_Count < 1 then
      Put_Line
        (Standard_Error,
         "Usage: mged_mcp <socket_path> [--timeout <ms>] " &
         "[--image-size <n>]");
      Put_Line (Standard_Error, "");
      Put_Line
        (Standard_Error,
         "Arguments:");
      Put_Line
        (Standard_Error,
         "  socket_path       Path to MGED Unix domain socket (required)");
      Put_Line
        (Standard_Error,
         "  --timeout <ms>    Timeout in milliseconds (default: 5000)");
      Put_Line
        (Standard_Error,
         "  --image-size <n>  Image size for ASCII edge rendering " &
         "(default: 128)");
      Put_Line (Standard_Error, "");
      Put_Line
        (Standard_Error,
         "Example: mged_mcp /tmp/mged.sock --timeout 10000 " &
         "--image-size 256");
      Set_Exit_Status (Failure);
      return;
   end if;

   --  Get socket path (required first argument)
   Socket_Path := To_Unbounded_String (Argument (1));

   --  Parse optional flags
   for I in 2 .. Argument_Count loop
      if Argument (I) = "--timeout" then
         if I < Argument_Count then
            begin
               Timeout := MGED_Socket.Timeout_MS'Value (Argument (I + 1));
            exception
               when Constraint_Error =>
                  Put_Line
                    (Standard_Error,
                     "Error: Invalid timeout value '" &
                     Argument (I + 1) & "'");
                  Set_Exit_Status (Failure);
                  return;
            end;
         else
            Put_Line
              (Standard_Error,
               "Error: --timeout flag requires a value");
            Set_Exit_Status (Failure);
            return;
         end if;
      elsif Argument (I) = "--image-size" then
         if I < Argument_Count then
            begin
               Image_Size := Natural'Value (Argument (I + 1));
            exception
               when Constraint_Error =>
                  Put_Line
                    (Standard_Error,
                     "Error: Invalid image size value '" &
                     Argument (I + 1) & "'");
                  Set_Exit_Status (Failure);
                  return;
            end;
         else
            Put_Line
              (Standard_Error,
               "Error: --image-size flag requires a value");
            Set_Exit_Status (Failure);
            return;
         end if;
      end if;
   end loop;

   --  Configure tool handlers with settings
   MGED_MCP_Tool.Set_Configuration (Socket_Path, Timeout);
   Edge_Detection_Tool.Set_Configuration (Socket_Path, Timeout, Image_Size);

   --  Log startup to stderr
   Put_Line (Standard_Error, "Starting MGED MCP Server");
   Put_Line
     (Standard_Error,
      "Socket path: " & To_String (Socket_Path));
   Put_Line
     (Standard_Error,
      "Timeout: " & Timeout'Image & " ms");
   Put_Line
     (Standard_Error,
      "Image size: " & Image_Size'Image);
   Put_Line (Standard_Error, "");

   --  Create server configuration
   Config :=
     MCP_Ada.Server.Create_Server_Config
       (Name    => "MGED Command Server",
        Version => "0.1.0-dev",
        Title   => "BRL-CAD MGED Geometry Editor Interface");

   --  Create and configure server
   MCP_Ada.Server.Create_Server (Server, Config);

   --  Register the execute_mged_command tool
   Server.Register_Tool
     (MGED_MCP_Tool.Get_Schema,
      MGED_MCP_Tool.Execute'Access);

   Put_Line
     (Standard_Error,
      "Registered tool: execute_mged_command");

   --  Register the render_ascii_edges tool
   Server.Register_Tool
     (Edge_Detection_Tool.Get_Schema,
      Edge_Detection_Tool.Execute'Access);

   Put_Line
     (Standard_Error,
      "Registered tool: render_ascii_edges");
   Put_Line (Standard_Error, "");

   --  Start server on stdio transport
   Put_Line (Standard_Error, "Starting server on stdio...");
   Server.Start ("stdio");

   if Server.Is_Running then
      Put_Line (Standard_Error, "Server started successfully!");
      Put_Line
        (Standard_Error,
         "Ready to handle MCP client requests");
      Put_Line (Standard_Error, "");
   end if;

   --  Process incoming requests until server is stopped
   Server.Process_Requests;

   Put_Line (Standard_Error, "Server stopped");

exception
   when others =>
      Put_Line
        (Standard_Error,
         "Error occurred during server operation");
      if Server.Is_Running then
         Server.Stop;
      end if;
      raise;
end Mged_Mcp;
