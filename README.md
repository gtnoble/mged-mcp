# MGED MCP Server

Model Context Protocol (MCP) server for BRL-CAD's MGED geometry editor. Enables AI assistants to interact with MGED through a standardized tool interface.

## Features

- **Single Generic Tool**: `execute_mged_command` accepts any MGED command
- **Socket-Based Communication**: Connects to MGED via Unix domain sockets
- **Automatic Validation**: Schema-based parameter validation
- **Robust Error Handling**: Clear error messages for connection and command failures
- **Configurable Timeout**: Optional timeout parameter (default 5000ms)
- **Zero Dependencies**: Only requires mcp_ada and mged_socket

## Prerequisites

- **BRL-CAD**: MGED geometry editor with socket support
- **GNAT Compiler**: Ada compiler (version 12.0+)
- **Alire**: Ada package manager
- **Platform**: Linux (Unix domain sockets required)

## Installation

### From Source

```bash
cd /path/to/mged_mcp
alr build --release
```

The executable will be created at `bin/mged_mcp`.

### Dependencies

This project depends on:
- `mcp_ada` - MCP protocol implementation (local workspace)
- `mged_socket` - MGED socket client library (local workspace)

Both dependencies are automatically detected if the workspace structure is:
```
Documents/Projects/
├── MCP/
│   ├── mged_mcp/      (this project)
│   └── mcp_ada/       (dependency)
└── mged_socket/       (dependency)
```

## Usage

### Starting MGED with Socket Support

First, start MGED with a Unix domain socket:

```bash
# Create or open a database with socket enabled
mged -s /tmp/mged.sock database.g
```

### Starting the MCP Server

```bash
# Basic usage (default 5000ms timeout)
./bin/mged_mcp /tmp/mged.sock

# Custom timeout
./bin/mged_mcp /tmp/mged.sock --timeout 10000
```

The server will:
1. Connect to the MGED socket at the specified path
2. Register the `execute_mged_command` tool
3. Start listening for MCP requests on stdio
4. Process tool calls and return results

### Tool Interface

#### execute_mged_command

Execute arbitrary MGED geometry editing commands.

**Parameters:**
- `command` (string, required): MGED command name
- `arguments` (array of strings, optional): Command arguments

**Examples:**

```json
{
  "method": "tools/call",
  "params": {
    "name": "execute_mged_command",
    "arguments": {
      "command": "ls"
    }
  }
}
```

```json
{
  "method": "tools/call",
  "params": {
    "name": "execute_mged_command",
    "arguments": {
      "command": "in",
      "arguments": ["sphere.s", "sph", "0", "0", "0", "5"]
    }
  }
}
```

```json
{
  "method": "tools/call",
  "params": {
    "name": "execute_mged_command",
    "arguments": {
      "command": "tops",
      "arguments": ["-n"]
    }
  }
}
```

### MCP Client Configuration

#### Claude Desktop

Add to `claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "mged": {
      "command": "/path/to/mged_mcp/bin/mged_mcp",
      "args": ["/tmp/mged.sock"],
      "env": {}
    }
  }
}
```

#### Custom Timeout

```json
{
  "mcpServers": {
    "mged": {
      "command": "/path/to/mged_mcp/bin/mged_mcp",
      "args": ["/tmp/mged.sock", "--timeout", "10000"],
      "env": {}
    }
  }
}
```

## Architecture

### Design Principles

1. **Minimal Abstraction**: Single generic tool, no command-specific logic
2. **Trust AI Client**: No command validation or safety checks
3. **Clear Error Reporting**: Connection errors reported to client for retry
4. **Fixed Configuration**: Socket path set at startup, not changeable
5. **Fresh Connections**: New connection created for each command

### Component Structure

```
mged_mcp/
├── src/
│   ├── mged_mcp.adb          # Main program (CLI + server lifecycle)
│   ├── mged_mcp_tool.ads     # Tool package spec
│   └── mged_mcp_tool.adb     # Tool implementation
├── bin/
│   └── mged_mcp              # Compiled executable
├── alire.toml                # Project dependencies
└── mged_mcp.gpr              # Build configuration
```

### Data Flow

```
AI Client
    ↓ JSON-RPC over stdio
MCP Server
    ↓ execute_mged_command tool
Tool Handler
    ↓ Create MGED connection
    ↓ Execute command with args
MGED Socket Server
    ↓ Execute geometry command
    ↓ Return result/error
Tool Handler
    ↓ Return Tool_Result
MCP Server
    ↓ JSON-RPC response
AI Client
```

## Error Handling

The server handles various error conditions gracefully:

### Connection Errors
```
Error: Connection failed: No such file or directory
```
Solution: Verify MGED is running with socket at specified path

### Command Errors
```
Error: MGED command error: Unknown command 'foo'
```
Solution: Check command spelling and syntax

### Timeout Errors
```
Error: Command timed out after 5000ms
```
Solution: Increase timeout with `--timeout` flag

### Invalid Input
```
Error: Invalid input: Input contains protocol delimiter at position 5
```
Solution: Avoid Unicode control characters (FS, GS, RS) in input

## Development

### Building

```bash
# Development build (with debug symbols)
alr build

# Release build (optimized)
alr build --release

# Validation build (extra checks)
alr build --validation

# Clean build artifacts
alr clean
```

### Testing

```bash
# Build test suite
cd test && alr build

# Run tests
cd test && alr run
```

### Project Structure

- **src/** - Source code
- **test/** - Test suite (separate alire.toml)
- **memory-bank/** - Project documentation
- **bin/** - Compiled executables
- **obj/** - Object files (gitignored)
- **lib/** - Compiled libraries (gitignored)

## Common MGED Commands

Useful commands to try with the MCP server:

### Database Information
- `ls` - List objects
- `tops [-n]` - List top-level objects
- `units` - Show units
- `title` - Show/set database title

### Object Creation
- `in <name> sph <x> <y> <z> <radius>` - Create sphere
- `in <name> rpp <xmin> <xmax> <ymin> <ymax> <zmin> <zmax>` - Create box
- `in <name> arb8 ...` - Create arbitrary polyhedron

### Object Manipulation
- `cp <old> <new>` - Copy object
- `mv <old> <new>` - Rename object
- `kill <name>` - Delete object
- `r <combo> u <obj1> - <obj2>` - Create combination (union/subtract)

### Queries
- `l <name>` - List object details
- `lt <name>` - List object tree
- `tree <name>` - Display tree structure
- `whatid <name>` - Show object type

## Troubleshooting

### Server won't start
- Check socket path exists and is accessible
- Verify MGED is running with socket enabled
- Try different timeout value

### Commands fail
- Verify MGED database is opened
- Check command syntax in MGED documentation
- Review error message for specific issue

### Connection errors
- Ensure MGED socket path matches server argument
- Check MGED is running and responsive
- Verify Unix domain socket permissions

## License

This project is part of the BRL-CAD ecosystem. See LICENSE file for details.

## References

- [BRL-CAD MGED Documentation](https://brlcad.org/wiki/Documentation)
- [Model Context Protocol](https://modelcontextprotocol.io/)
- [mcp_ada Library](../mcp_ada/)
- [mged_socket Library](../../mged_socket/)

## Version History

### 0.1.0-dev (Current)
- Initial implementation
- Single execute_mged_command tool
- CLI argument parsing (socket path + timeout)
- Schema-based parameter validation
- Automatic error handling and reporting
