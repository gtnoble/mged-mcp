--  Edge Detection Tool Implementation

with MCP_Ada.Schema.Builder;
with MGED_Socket.Client;
with MGED_Socket.Exceptions;
with Ada.Exceptions;
with Ada.Streams;
with Ada.Streams.Stream_IO;
with Ada.Directories;
with Ada.Characters.Latin_1;
with Ada.Strings.Fixed;
with GNAT.OS_Lib;

package body Edge_Detection_Tool is

   use Ada.Strings.Unbounded;

   --  Configuration (set from main procedure)
   Socket_Path : Unbounded_String;
   Timeout     : MGED_Socket.Timeout_MS := MGED_Socket.Default_Timeout;
   Image_Size  : Natural := 128;

   --  Protected object for generating unique temporary file names
   protected Temp_File_Counter is
      procedure Get_Next (Result : out Unbounded_String);
   private
      Counter : Natural := 0;
   end Temp_File_Counter;

   protected body Temp_File_Counter is
      procedure Get_Next (Result : out Unbounded_String) is
         PID : constant Integer :=
           GNAT.OS_Lib.Pid_To_Integer (GNAT.OS_Lib.Current_Process_Id);
         PID_Str : constant String := Ada.Strings.Fixed.Trim
           (PID'Image, Ada.Strings.Both);
         Counter_Str : constant String := Ada.Strings.Fixed.Trim
           (Counter'Image, Ada.Strings.Both);
         Filename : constant String :=
           "/tmp/mged_mcp_" & PID_Str & "_" & Counter_Str & ".pix";
      begin
         Counter := Counter + 1;
         Result := To_Unbounded_String (Filename);
      end Get_Next;
   end Temp_File_Counter;

   --  Set configuration from CLI arguments
   procedure Set_Configuration
     (Socket_Path : Unbounded_String;
      Timeout     : MGED_Socket.Timeout_MS;
      Image_Size  : Natural)
   is
   begin
      Edge_Detection_Tool.Socket_Path := Socket_Path;
      Edge_Detection_Tool.Timeout := Timeout;
      Edge_Detection_Tool.Image_Size := Image_Size;
   end Set_Configuration;

   --  Get tool schema
   function Get_Schema return MCP_Ada.Schema.Tool_Schema is
      use MCP_Ada.Schema.Builder;
      use MCP_Ada.Schema;
   begin
      return Create_Tool
        ("render_ascii_edges",
         "Render ASCII art edge detection of currently displayed objects. " &
         "Use 'draw' command to add objects to display first. " &
         "Database must be open in MGED. Black edges shown as ## " &
         "and white background as spaces.")
        .Build;
   end Get_Schema;

   --  Convert RGB values to grayscale using NTSC formula
   function RGB_To_Grayscale (R, G, B : Natural) return Natural is
   begin
      return Natural (Float (R) * 0.299 +
                     Float (G) * 0.587 +
                     Float (B) * 0.114);
   end RGB_To_Grayscale;

   --  Convert grayscale value to ASCII representation
   function Grayscale_To_ASCII (Gray : Natural) return String is
   begin
      if Gray < 128 then
         return "##";
      else
         return "  ";
      end if;
   end Grayscale_To_ASCII;

   --  Execute tool handler
   function Execute
     (Parameters : MCP_Ada.Schema.Parameter_Value_Array)
      return MCP_Ada.Types.Tool_Result
   is
      pragma Unreferenced (Parameters);
      use MCP_Ada.Schema;
      use MCP_Ada.Types;
      use Ada.Streams;
      use Ada.Streams.Stream_IO;
      use Ada.Characters.Latin_1;

      --  Create MGED connection (automatic cleanup on scope exit)
      Conn : aliased MGED_Socket.Connection;

      --  Generate unique temporary file path
      Temp_Path_UB : Unbounded_String;
      Temp_Path : String (1 .. 200);
      Temp_Path_Last : Natural;

      --  Build rtedge command arguments
      Size_Arg : constant String := "-s" & Image_Size'Image;
      Output_Arg : Unbounded_String;
      Args : MGED_Socket.String_Array (1 .. 3);

      --  File I/O
      File : File_Type;
      Buffer : Stream_Element_Array
        (1 .. Stream_Element_Offset (Image_Size * Image_Size * 3));
      Last : Stream_Element_Offset;

      --  ASCII art result
      Result : Unbounded_String;

      --  rtedge command output (for error reporting)
      Rtedge_Output : Unbounded_String := Null_Unbounded_String;

   begin
      --  Get unique temp file path
      Temp_File_Counter.Get_Next (Temp_Path_UB);
      Temp_Path_Last := Length (Temp_Path_UB);
      Temp_Path (1 .. Temp_Path_Last) := To_String (Temp_Path_UB);

      --  Build rtedge arguments (no object names - renders displayed objects)
      Output_Arg :=
        To_Unbounded_String ("-o" & Temp_Path (1 .. Temp_Path_Last));
      Args (1) := To_Unbounded_String ("-W");
      Args (2) := To_Unbounded_String (Size_Arg);
      Args (3) := Output_Arg;

      --  Connect to MGED socket
      MGED_Socket.Client.Connect (Conn, To_String (Socket_Path), Timeout);

      --  Execute rtedge command
      Rtedge_Output := To_Unbounded_String (
        MGED_Socket.Client.Execute_Command (Conn, "rtedge", Args));

      --  Wait for PIX file to be created (rtedge runs asynchronously)
      --  Poll for up to 30 seconds with 100ms intervals
      declare
         Max_Attempts : constant := 300;  -- 30 seconds / 100ms
         Attempt : Natural := 0;
      begin
         while Attempt < Max_Attempts loop
            if Ada.Directories.Exists (Temp_Path (1 .. Temp_Path_Last)) then
               exit;  -- File found
            end if;
            delay 0.1;  -- Wait 100ms
            Attempt := Attempt + 1;
         end loop;

         if not Ada.Directories.Exists (Temp_Path (1 .. Temp_Path_Last)) then
            return Create_Error_Result
              ("PIX file not created after 30 seconds. rtedge output: " &
               To_String (Rtedge_Output));
         end if;
      end;

      --  Read PIX file and convert to ASCII art
      begin
         --  Open and read the PIX file
         Open (File, In_File, Temp_Path (1 .. Temp_Path_Last));
         Read (File, Buffer, Last);
         Close (File);

         --  Convert PIX data to ASCII art
         --  PIX format: left-to-right, bottom-to-top scanlines
         --  We need to reverse row order for top-to-bottom display
         for Row in reverse 0 .. Image_Size - 1 loop
            for Col in 0 .. Image_Size - 1 loop
               --  Calculate buffer index for this pixel
               --  Each pixel is 3 bytes (RGB), stored bottom-to-top
               declare
                  Pixel_Index : constant Stream_Element_Offset :=
                    Stream_Element_Offset
                      (Row * Image_Size * 3 + Col * 3 + 1);

                  R : constant Stream_Element := Buffer (Pixel_Index);
                  G : constant Stream_Element := Buffer (Pixel_Index + 1);
                  B : constant Stream_Element := Buffer (Pixel_Index + 2);

                  --  Convert to grayscale using NTSC formula
                  Gray : constant Natural :=
                    RGB_To_Grayscale (Natural (R), Natural (G), Natural (B));
               begin
                  --  Convert grayscale to ASCII
                  Append (Result, Grayscale_To_ASCII (Gray));
               end;
            end loop;

            --  Add newline after each row
            Append (Result, LF);
         end loop;

         --  Clean up temporary file
         Ada.Directories.Delete_File (Temp_Path (1 .. Temp_Path_Last));

         return Create_Text_Result (To_String (Result));

      exception
         when E : others =>
            --  Ensure cleanup on any error
            if Ada.Directories.Exists (Temp_Path (1 .. Temp_Path_Last)) then
               Ada.Directories.Delete_File (Temp_Path (1 .. Temp_Path_Last));
            end if;

            if Is_Open (File) then
               Close (File);
            end if;

            return Create_Error_Result
              ("Error processing PIX file: " &
               Ada.Exceptions.Exception_Message (E) &
               ". rtedge output: " & To_String (Rtedge_Output));
      end;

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
         --  Final cleanup attempt for any unexpected error
         if Ada.Directories.Exists (Temp_Path (1 .. Temp_Path_Last)) then
            Ada.Directories.Delete_File (Temp_Path (1 .. Temp_Path_Last));
         end if;

         if Length (Rtedge_Output) > 0 then
            return Create_Error_Result
              ("Unexpected error: " & Ada.Exceptions.Exception_Message (E) &
               ". rtedge output: " & To_String (Rtedge_Output));
         else
            return Create_Error_Result
              ("Unexpected error: " & Ada.Exceptions.Exception_Message (E));
         end if;
   end Execute;

end Edge_Detection_Tool;
