# LLM Usage Guide: CAD Modeling with mged_mcp

## Overview

This guide explains how Large Language Models (LLMs) should use the `mged_mcp` MCP server to perform Computer-Aided Design (CAD) modeling with BRL-CAD's MGED geometry editor. The `mged_mcp` server provides AI assistants with direct access to MGED's powerful solid modeling capabilities through the Model Context Protocol.

## What is MGED?

MGED (Multiple-device Geometry Editor) is BRL-CAD's interactive solid modeling system that uses **Constructive Solid Geometry (CSG)**. In CSG modeling:

- **Solids** are primitive 3D shapes (spheres, cylinders, boxes, etc.)
- **Regions** are combinations of solids using boolean operations (union, subtraction, intersection)
- **Objects** are built hierarchically by combining primitives into complex shapes

This approach allows you to create sophisticated 3D models by combining simple geometric primitives.

## Prerequisites

Before using `mged_mcp`, ensure:

1. **MGED is running** with socket server enabled:
   ```bash
   mged -s /tmp/mged.sock database.g
   ```

2. **The mged_mcp server is running** and connected to the MGED socket:
   ```bash
   mged_mcp /tmp/mged.sock
   ```

3. **Your MCP client** is configured to communicate with `mged_mcp`

## Available Tools

`mged_mcp` exposes two powerful tools for CAD modeling:

1. **execute_mged_command** - Execute any MGED command
2. **render_ascii_edges** - Render ASCII art edge detection of objects

## The execute_mged_command Tool

Execute arbitrary MGED geometry editing commands.

### Tool Schema

```json
{
  "name": "execute_mged_command",
  "description": "Execute arbitrary MGED geometry editing command",
  "inputSchema": {
    "type": "object",
    "properties": {
      "command": {
        "type": "string",
        "description": "MGED command name (e.g., 'ls', 'in', 'tops')",
        "required": true
      },
      "arguments": {
        "type": "array",
        "items": { "type": "string" },
        "description": "Command arguments as array of strings. Omit for commands with no arguments.",
        "required": false
      }
    }
  }
}
```

### Key Characteristics

- **No validation**: Commands pass directly to MGED without checking
- **Fresh connections**: Each command execution creates a new connection
- **Error reporting**: Connection or command errors return as tool errors
- **Flexible**: Supports all MGED commands without restrictions

## Basic CAD Workflow

### 1. Database Information

Start by understanding what's in the database:

```json
// List all objects in the database
{
  "command": "ls"
}

// List top-level objects only
{
  "command": "tops",
  "arguments": ["-n"]
}

// Get detailed info about an object
{
  "command": "l",
  "arguments": ["sphere.s"]
}
```

### 2. Creating Primitive Solids

Use the `in` (insert) command to create primitives:

**Sphere:**
```json
{
  "command": "in",
  "arguments": ["sphere.s", "sph", "0", "0", "0", "5"]
}
// Creates sphere at origin with radius 5
```

**Right Circular Cylinder:**
```json
{
  "command": "in",
  "arguments": ["cylinder.s", "rcc", "0", "0", "0", "0", "0", "10", "2"]
}
// Creates cylinder: vertex at origin, height 10 along Z, radius 2
```

**Box (ARB8):**
```json
{
  "command": "in",
  "arguments": ["box.s", "arb8", "0", "0", "0", "10", "0", "0", "0", "10", "0", "0", "0", "10", "10", "10", "0", "10", "0", "10", "10", "10", "10", "0", "0", "10", "10"]
}
// Creates 10x10x10 box at origin
```

**Ellipsoid:**
```json
{
  "command": "in",
  "arguments": ["ellipsoid.s", "ell", "0", "0", "0", "5", "0", "0", "0", "3", "0", "0", "0", "2"]
}
// Creates ellipsoid with semi-axes 5, 3, 2 along X, Y, Z
```

**Torus:**
```json
{
  "command": "in",
  "arguments": ["torus.s", "tor", "0", "0", "0", "0", "0", "1", "8", "2"]
}
// Creates torus: center at origin, normal along Z, radius1=8, radius2=2
```

### 3. Creating Combinations

Combine solids using boolean operations:

**Union (u):**
```json
{
  "command": "comb",
  "arguments": ["cup.c", "u", "outside.s", "u", "rim.s"]
}
// Combines outside and rim with union
```

**Subtraction (-):**
```json
{
  "command": "comb",
  "arguments": ["hollow.c", "u", "outer.s", "-", "inner.s"]
}
// Subtracts inner from outer
```

**Intersection (+):**
```json
{
  "command": "comb",
  "arguments": ["common.c", "+", "solid1.s", "+", "solid2.s"]
}
// Creates intersection of two solids
```

### 4. Creating Regions

Regions represent physical components:

```json
{
  "command": "r",
  "arguments": ["handle.r", "u", "handle_01.s", "-", "handle_02.s", "u", "handle_03.s"]
}
// Creates region from multiple solids with operations
```

Set material properties:

```json
{
  "command": "mater",
  "arguments": ["handle.r", "plastic", "32", "128", "32"]
}
// Sets plastic shader with green color (R=32, G=128, B=32)
```

### 5. Transforming Objects

**Translation:**
```json
{
  "command": "translate",
  "arguments": ["object.s", "10", "5", "0"]
}
// Moves object by (10, 5, 0)
```

**Rotation:**
```json
{
  "command": "rot",
  "arguments": ["object.s", "0", "45", "0"]
}
// Rotates 45° about Y-axis
```

**Scaling:**
```json
{
  "command": "scale",
  "arguments": ["object.s", "2"]
}
// Scales object by factor of 2
```

### 6. Database Management

**Copy solids:**
```json
{
  "command": "cp",
  "arguments": ["original.s", "copy.s"]
}
```

**Delete objects:**
```json
{
  "command": "kill",
  "arguments": ["unwanted.s"]
}
```

**Rename objects:**
```json
{
  "command": "mv",
  "arguments": ["old_name.s", "new_name.s"]
}
```

## Common Primitive Types

| Type | Name | Key Parameters |
|------|------|----------------|
| Sphere | `sph` | center (x,y,z), radius |
| Ellipsoid | `ell` | center, 3 semi-axes vectors |
| Right Circular Cylinder | `rcc` | vertex, height vector, radius |
| Truncated General Cone | `tgc` | vertex, height, base radii, top radii |
| Torus | `tor` | vertex, normal, radius1, radius2 |
| Box (ARB8) | `arb8` | 8 vertex coordinates |
| Elliptical Torus | `eto` | vertex, normal, radius, semi-axes |

## Practical Examples

### Example 1: Simple Mug

```json
// 1. Create outer cylinder
{
  "command": "in",
  "arguments": ["outside.s", "rcc", "0", "0", "0", "0", "0", "3.5", "1.75"]
}

// 2. Create inner cylinder (slightly smaller)
{
  "command": "in",
  "arguments": ["inside.s", "rcc", "0", "0", "0.25", "0", "0", "3.5", "1.5"]
}

// 3. Create cup by subtracting inner from outer
{
  "command": "comb",
  "arguments": ["cup.c", "u", "outside.s", "-", "inside.s"]
}

// 4. Create handle (elliptical torus)
{
  "command": "in",
  "arguments": ["ring.s", "eto", "0", "2.5", "1.75", "1", "0", "0", "0.6", "0", "0", "1.45", "0.2"]
}

// 5. Combine handle, subtracting cup to make it attach
{
  "command": "comb",
  "arguments": ["handle.c", "u", "ring.s", "-", "outside.s"]
}

// 6. Create final mug region
{
  "command": "r",
  "arguments": ["mug.r", "u", "cup.c", "u", "handle.c"]
}

// 7. Set green plastic material
{
  "command": "mater",
  "arguments": ["mug.r", "plastic", "32", "128", "32"]
}
```

### Example 2: Simple Table

```json
// 1. Create tabletop (box)
{
  "command": "in",
  "arguments": ["tabletop.s", "arb8", 
    "-30", "-20", "15",  "30", "-20", "15",
    "30", "20", "15",    "-30", "20", "15",
    "-30", "-20", "17",  "30", "-20", "17",
    "30", "20", "17",    "-30", "20", "17"]
}

// 2. Create leg 1
{
  "command": "in",
  "arguments": ["leg1.s", "rcc", "-25", "-15", "0", "0", "0", "15", "1"]
}

// 3. Copy to create other legs
{
  "command": "cp",
  "arguments": ["leg1.s", "leg2.s"]
}
{
  "command": "translate",
  "arguments": ["leg2.s", "50", "0", "0"]
}

// ... create and position leg3 and leg4 similarly ...

// 4. Combine into table
{
  "command": "r",
  "arguments": ["table.r", "u", "tabletop.s", "u", "leg1.s", "u", "leg2.s", "u", "leg3.s", "u", "leg4.s"]
}
```

## Best Practices for LLMs

### 1. **Start with Exploration**

Always begin by understanding what exists:
- Use `ls` to see all objects
- Use `tops` to see top-level objects
- Use `l objectname` to inspect specific objects

### 2. **Build Hierarchically**

Follow proper CSG workflow:
1. Create primitive solids (`.s` suffix)
2. Combine solids into combinations (`.c` suffix)
3. Define regions for physical components (`.r` suffix)
4. Set material properties on regions

### 3. **Use Descriptive Names**

Good naming conventions:
- Solids: `wheel.s`, `hull_left.s`, `turret_top.s`
- Combinations: `wheel_assembly.c`, `hull.c`
- Regions: `wheel.r`, `hull.r`, `turret.r`

### 4. **Test Incrementally**

After each step:
- List the created object: `{"command": "l", "arguments": ["object.s"]}`
- Check if it appears in listings
- Verify parameters are correct

### 5. **Handle Errors Gracefully**

When commands fail:
- Read error messages carefully - they indicate what went wrong
- Common issues:
  - Object already exists (use different name or `kill` first)
  - Invalid parameters (check parameter count and types)
  - Socket connection errors (ensure MGED is running)

### 6. **Use Appropriate Units**

Be consistent with units:
```json
{
  "command": "units",
  "arguments": ["mm"]  // or "in", "cm", "m"
}
```

### 7. **Provide Context to Users**

When creating models for users:
- Explain what each command does
- Show the hierarchical structure
- Indicate units and coordinate system
- Describe boolean operations used

## Command Reference

### Database Queries
- `ls` - List all objects
- `tops [-n]` - List top-level objects
- `l <name>` - List object details
- `tree <name>` - Show object tree structure
- `summary` - Database summary

### Creating Objects
- `in <name> <type> <params>...` - Create primitive solid
- `comb <name> <op> <obj1> <op> <obj2>...` - Create combination
- `r <name> <op> <obj1> <op> <obj2>...` - Create region
- `c <oldname> <newname>` - Copy solid

### Modifying Objects
- `translate <name> <dx> <dy> <dz>` - Translate object
- `rot <name> <rx> <ry> <rz>` - Rotate object
- `scale <name> <factor>` - Scale object
- `mv <old> <new>` - Rename object
- `kill <name>` - Delete object

### Material Properties
- `mater <region> <shader> <r> <g> <b>` - Set material/color
- `shader <region> <shader_name> <params>...` - Set shader

### View/Display
- `draw <name>` - Display object
- `erase <name>` - Remove from display
- `Z` - Clear display
- `B <name>` - Blast (clear and redraw)
- `autoview` - Fit view to displayed objects
- `plot [-t] [-float] <file>` - Create plot file (use `-t` for ASCII text wireframe)

### Database Management
- `title <text>` - Set database title
- `units <unit>` - Set working units
- `dbconcat <file>` - Import another database
- `g2asc <db> <ascii>` - Export to ASCII

## Common Patterns

### Pattern 1: Creating Symmetric Objects

Use copy and transform:
```json
// Create one part
{"command": "in", "arguments": ["part.s", "rcc", "0", "0", "0", "0", "0", "10", "2"]}

// Mirror for symmetry
{"command": "mirror", "arguments": ["-x", "part.s", "part_mirror.s"]}
```

### Pattern 2: Instancing Repeated Components

Use instances for objects that appear multiple times:
```json
// Create prototype wheel
{"command": "in", "arguments": ["wheel_proto.s", "..."]}

// Create instances
{"command": "instance", "arguments": ["wheels", "wheel_proto.s", "wheel1"]}
{"command": "instance", "arguments": ["wheels", "wheel_proto.s", "wheel2"]}
// ... modify positions of wheel1, wheel2 ...
```

### Pattern 3: Assembly Building

Build from bottom up:
```json
// 1. Create all primitive solids
// 2. Group related solids into subassemblies (combinations)
// 3. Combine subassemblies into final assembly (region)
// 4. Set material properties on regions
```

## The render_ascii_edges Tool

Render ASCII art edge detection visualization of currently displayed objects using MGED's current view parameters. This tool uses BRL-CAD's `rtedge` raytracer to generate a wireframe edge representation and converts it to ASCII art for text-based visualization.

**Important**: The tool renders whatever objects are currently in MGED's display list. Use `draw` or `B` commands to add objects to the display before rendering. The rendering uses MGED's current viewing parameters (azimuth, elevation, viewsize). Use view manipulation commands like `ae`, `autoview`, and `size` to configure the "camera" orientation and zoom.

### Tool Schema

```json
{
  "name": "render_ascii_edges",
  "description": "Render ASCII art edge detection of currently displayed objects. Use 'draw' command to add objects to display first. Database must be open in MGED.",
  "inputSchema": {
    "type": "object",
    "properties": {}
  }
}
```

### Prerequisites

- **Database must be open**: MGED must have a `.g` database file already opened
- **Objects must be drawn**: Use `draw` or `B` commands to add objects to the display list
- **View configuration** (optional): Use `ae`, `autoview`, `size` commands to set desired viewing angle and zoom

### Basic Usage

```json
// 1. Draw objects to display
{
  "command": "draw",
  "arguments": ["sphere.s"]
}

// 2. Render what's displayed (no parameters)
{}

// For multiple objects, draw them all first
{
  "command": "draw",
  "arguments": ["cup.c"]
}
{
  "command": "draw",
  "arguments": ["handle.c"]
}

// Then render
{}

// Or use B to clear display and show only specific objects
{
  "command": "B",
  "arguments": ["mug.r"]
}

// Then render
{}
```

### Output Format

The tool returns ASCII art where:
- `##` represents black edges (detected geometry edges)
- `  ` (two spaces) represents white background

### Configuration

The ASCII rendering uses a configurable image size (default 128x128 pixels) that can be set when starting the `mged_mcp` server:

```bash
mged_mcp /tmp/mged.sock --image-size 256
```

Higher image sizes provide more detail but produce larger ASCII output.

### Use Cases

1. **Quick visualization**: Get a text-based view of geometry without graphics
2. **Verification**: Confirm objects were created correctly from different angles
3. **Documentation**: Include geometry visualizations in text documents
4. **Debugging**: Check edge detection and geometry structure from multiple viewpoints
5. **LLM feedback**: Allow AI to "see" the results of modeling operations
6. **Multi-angle inspection**: Render same objects from different views to verify boolean operations

### Example Workflow

```json
// 1. Create a sphere
{
  "command": "in",
  "arguments": ["test.s", "sph", "0", "0", "0", "100"]
}

// 2. Draw the sphere to the display
{
  "command": "draw",
  "arguments": ["test.s"]
}

// 3. Configure the view (optional but recommended)
{
  "command": "ae",
  "arguments": ["35", "25"]  // Set azimuth=35°, elevation=25° (isometric-like view)
}

{
  "command": "autoview"  // Auto-fit view to show the object
}

// 4. Visualize it (no parameters - renders displayed objects)
{}

// Result: ASCII art showing the sphere's edges from the configured viewing angle
```

### Configuring the View for Rendering

The `render_ascii_edges` tool uses MGED's current view parameters when rendering. Configure the view before rendering to control the camera angle and zoom:

**Set viewing angle (azimuth and elevation):**
```json
{
  "command": "ae",
  "arguments": ["35", "25"]  // Isometric-like view
}

{
  "command": "ae",
  "arguments": ["0", "0"]  // Front view
}

{
  "command": "ae",
  "arguments": ["0", "90"]  // Top view
}
```

**Auto-fit view to objects:**
```json
{
  "command": "autoview"  // Automatically zoom to fit displayed objects
}
```

**Manual zoom control:**
```json
{
  "command": "size",
  "arguments": ["500"]  // Set view size to 500 units
}

{
  "command": "zoom",
  "arguments": ["2.0"]  // Zoom in by factor of 2
}
```

**Typical workflow for rendering:**
1. Use `draw` or `B` to add objects to the display list
2. Set desired viewing angle with `ae`
3. Use `autoview` to fit objects in view
4. Call `render_ascii_edges` (no parameters)
5. Optionally change view angle and render again for different perspective

### Error Handling

The tool will return errors for:
- **rtedge failures**: Rendering failures (no objects displayed, database errors, etc.)
- **File I/O errors**: Problems reading/writing temporary files
- **Empty display**: If no objects are drawn, rtedge may produce an empty/white image

### Technical Details

Internally, the tool:
1. Connects to MGED via socket
2. Executes `rtedge -W -s<size> -o<tempfile>` (no object arguments - renders display list)
3. Reads the resulting PIX file (BRL-CAD's raw RGB format)
4. Converts RGB pixels to grayscale using NTSC formula
5. Maps grayscale values to ASCII (< 128 = `##`, >= 128 = `  `)
6. Returns the ASCII art as text
7. Cleans up temporary files

## Visualizing Geometry with ASCII Plot

### Understanding the plot Command

The `plot` command generates a wireframe representation of displayed geometry. With the `-t` (text) flag, it outputs an ASCII text format that's perfect for LLMs to understand the geometric structure without requiring visual rendering. You must use the `B` or `draw` commands before using `plot` otherwise there will be nothing on the display to view.

### Basic Usage

```json
// First, draw the objects you want to visualize
{"command": "draw", "arguments": ["sphere.s"]}

// Generate ASCII plot output
{"command": "plot", "arguments": ["-t"]}
```

The output is returned as the command result and contains plot commands representing the wireframe edges of the geometry.

### Example Output

For a simple sphere, the output might look like:
```
C 255 255 255
M 100 0 0
N 95 30 0
N 80 58 0
N 58 80 0
...
```

Each line is a plot command:
- `C 255 255 255` - Set color to white (RGB)
- `M 100 0 0` - Move to point (100, 0, 0) without drawing
- `N 95 30 0` - Draw line from current point to (95, 30, 0)

### Plot Command Options

```json
// ASCII text output (default integer coordinates)
{"command": "plot", "arguments": ["-t"]}

// ASCII with floating-point coordinates for higher precision (preferred)
{"command": "plot", "arguments": ["-t", "-float"]}

// 2D plot (projects to 2D)
{"command": "plot", "arguments": ["-t", "-2d"]}

// With Z-clipping
{"command": "plot", "arguments": ["-t", "-zclip"]}
```

### ASCII Plot Command Reference

When you use `plot -t`, the output contains these commands:

#### 3D Integer Commands (default)
| Command | Description | Arguments | Example |
|---------|-------------|-----------|----------|
| `M x y z` | Move to 3D point (no drawing) | x, y, z coordinates | `M 100 50 25` |
| `N x y z` | Draw line from current point to x,y,z | x, y, z coordinates | `N 150 75 30` |
| `L x1 y1 z1 x2 y2 z2` | Draw line from first point to second | 2 points (6 coords) | `L 0 0 0 100 100 100` |
| `P x y z` | Draw point at x,y,z | x, y, z coordinates | `P 50 50 50` |
| `S x1 y1 z1 x2 y2 z2` | Define 3D space bounds | min and max points | `S -100 -100 -100 100 100 100` |

#### 2D Integer Commands
| Command | Description | Arguments | Example |
|---------|-------------|-----------|----------|
| `m x y` | Move to 2D point | x, y coordinates | `m 100 50` |
| `n x y` | Draw line from current point to x,y | x, y coordinates | `n 150 75` |
| `l x1 y1 x2 y2` | Draw line between two points | 2 points (4 coords) | `l 0 0 100 100` |
| `p x y` | Draw point at x,y | x, y coordinates | `p 50 50` |
| `s x1 y1 x2 y2` | Define 2D space bounds | min and max points | `s -100 -100 100 100` |
| `c x y r` | Draw circle | center + radius | `c 0 0 50` |
| `a xc yc x1 y1 x2 y2` | Draw arc | center + 2 points | `a 0 0 50 0 0 50` |

#### 3D Double-Precision Commands (with -float flag)
| Command | Description | Arguments | Example |
|---------|-------------|-----------|----------|
| `O x y z` | Double-precision 3D move | x, y, z (doubles) | `O 1.5 2.7 3.9` |
| `Q x y z` | Double-precision 3D continue | x, y, z (doubles) | `Q 4.2 5.8 6.1` |
| `V x1 y1 z1 x2 y2 z2` | Double-precision 3D line | 2 points (doubles) | `V 0.0 0.0 0.0 1.5 2.5 3.5` |
| `X x y z` | Double-precision 3D point | x, y, z (doubles) | `X 1.234 5.678 9.012` |
| `W x1 y1 z1 x2 y2 z2` | Double-precision 3D space | min and max (doubles) | `W -10.5 -10.5 -10.5 10.5 10.5 10.5` |

#### 2D Double-Precision Commands (with -float flag)
| Command | Description | Arguments | Example |
|---------|-------------|-----------|----------|
| `o x y` | Double-precision 2D move | x, y (doubles) | `o 1.5 2.7` |
| `q x y` | Double-precision 2D continue | x, y (doubles) | `q 4.2 5.8` |
| `v x1 y1 x2 y2` | Double-precision 2D line | 2 points (doubles) | `v 0.0 0.0 1.5 2.5` |
| `x x y` | Double-precision 2D point | x, y (doubles) | `x 1.234 5.678` |
| `w x1 y1 x2 y2` | Double-precision 2D space | min and max (doubles) | `w -10.5 -10.5 10.5 10.5` |
| `i x y r` | Double-precision circle | center + radius | `i 0.0 0.0 5.5` |
| `r xc yc x1 y1 x2 y2` | Double-precision arc | center + 2 points | `r 0.0 0.0 5.0 0.0 0.0 5.0` |

#### Control Commands
| Command | Description | Arguments | Example |
|---------|-------------|-----------|----------|
| `C r g b` | Set drawing color | RGB values (0-255) | `C 255 0 0` (red) |
| `F` | Flush output | none | `F` |
| `e` | Erase display | none | `e` |
| `f style` | Set line style | style string | `f dotted` |
| `t text` | Draw text label | text string | `t Label` |

### Interpreting Plot Output

The plot output describes the wireframe edges of the geometry:

1. **Color commands** (`C`) set the drawing color for subsequent lines
2. **Move commands** (`M`, `O`, `m`, `o`) position the "pen" without drawing
3. **Continue commands** (`N`, `Q`, `n`, `q`) draw lines from the current position
4. **Line commands** (`L`, `V`, `l`, `v`) draw complete line segments
5. **Space commands** (`S`, `W`, `s`, `w`) define the coordinate system bounds

### Practical Use Cases for LLMs

**1. Verify Geometry Creation**
```json
// After creating a sphere
{"command": "in", "arguments": ["test.s", "sph", "0", "0", "0", "10"]}
{"command": "draw", "arguments": ["test.s"]}
{"command": "plot", "arguments": ["-t"]}
```
Review the plot output to confirm the sphere was created at the correct location and size.

**2. Analyze Model Structure**
```json
// Draw complex assembly
{"command": "draw", "arguments": ["vehicle.r"]}
{"command": "plot", "arguments": ["-t", "-float"]}
```
Examine the wireframe to understand the spatial relationships between components.

**3. Debug Boolean Operations**
```json
// Draw result of boolean combination
{"command": "B", "arguments": ["result.c"]}
{"command": "plot", "arguments": ["-t"]}
```
Check if the boolean operations produced the expected geometry.

**4. Extract Coordinate Information**
Parse the plot output to extract vertex coordinates for analysis or export to other formats.

### Tips for Using Plot Output

- **Use `-float` for precision**: When exact coordinates matter, use the `-float` flag to get double-precision output
- **Parse systematically**: Process plot commands sequentially to build up the wireframe representation
- **Track current position**: Move and continue commands modify the current drawing position
- **Respect color changes**: Color commands affect all subsequent drawing until the next color command
- **Note the space**: The space command tells you the bounding box of the geometry

### Example: Analyzing a Simple Cube

```json
{"command": "in", "arguments": ["cube.s", "arb8", "0", "0", "0", "10", "0", "0", "10", "10", "0", "0", "10", "0", "0", "0", "10", "10", "0", "10", "10", "10", "10", "0", "10", "10"]}
{"command": "draw", "arguments": ["cube.s"]}
{"command": "plot", "arguments": ["-t"]}
```

The output will show the 12 edges of the cube as a series of line drawing commands, allowing you to verify the cube's dimensions and position.

## Troubleshooting

### Connection Errors
**Problem**: "Connection failed: ..."
**Solution**: Verify MGED is running with socket enabled and path is correct

### Command Errors
**Problem**: "MGED command error: ..."
**Solution**: Check command syntax and parameter count/types

### Object Already Exists
**Problem**: Cannot create object with existing name
**Solution**: Use `kill` to remove old object or choose different name

### Invalid Parameters
**Problem**: Command fails with parameter error
**Solution**: Verify parameter count and types match solid requirements

## Advanced Techniques

### Parametric Modeling

Create objects with variable dimensions:
```json
// Store dimensions as variables in your code
const height = 10;
const radius = 2;

{"command": "in", "arguments": ["cylinder.s", "rcc", "0", "0", "0", "0", "0", height.toString(), radius.toString()]}
```

### Complex Boolean Combinations

Build sophisticated shapes:
```json
{
  "command": "r",
  "arguments": [
    "complex.r",
    "u", "outer_shell.s",
    "-", "cavity1.s",
    "-", "cavity2.s",
    "+", "reinforcement.s",
    "u", "attachment.c"
  ]
}
// (outer - cavity1 - cavity2) ∩ reinforcement ∪ attachment
```

### Assembly Hierarchies

Organize complex models:
```
vehicle.r
├── chassis.c
│   ├── frame.s
│   └── panels.c
├── suspension.c
│   ├── spring_fl.s
│   ├── spring_fr.s
│   └── ...
└── wheels.c
    ├── wheel_fl.c
    ├── wheel_fr.c
    └── ...
```

## Complete MGED Command Reference

This section provides a comprehensive listing of all MGED commands organized by functional category. Commands are extracted from the official BRL-CAD documentation and grouped to aid discovery and usage.

### Viewing & Display

Commands for controlling what is shown in the MGED display window:

| Command | Description |
|---------|-------------|
| `B` | Clears display and shows only the specified objects |
| `Z` | Clears the display completely |
| `draw` (alias `e`) | Adds objects to the display list |
| `erase` (alias `d`) | Removes objects from the display |
| `who` | Lists top-level objects currently displayed |
| `autoview` | Resets view to show all displayed objects |
| `refresh` | Updates the display |
| `bigE` | Displays objects in evaluated (tessellated) form |
| `ev` | Evaluates and displays objects with boolean operations applied |
| `overlay` | Plots a UNIX plot file in the display |
| `labelvert` | Labels vertices with coordinate values |

### View Manipulation

Commands for changing viewpoint, orientation, and scale:

| Command | Description |
|---------|-------------|
| `ae` | Sets azimuth and elevation view angles |
| `ae2dir` | Converts azimuth/elevation to direction vector |
| `dir2ae` | Converts direction vector to azimuth/elevation |
| `center` | Positions view center at specified coordinates |
| `size` (alias `viewsize`) | Sets the view cube size |
| `zoom` | Changes view size (zoom in/out) |
| `eye_pt` | Positions the eye point |
| `lookat` | Looks toward specified coordinates |
| `orientation` | Sets view from quaternion |
| `setview` | Sets view from rotation angles |
| `viewdir` | Returns current view direction |
| `arot` | Rotates view about an axis |
| `vrot` | Rotates the view |
| `rot` | Rotates view or object by xyz degrees |
| `mrot` | Rotates view using model coordinates |
| `qvrot` | Adjusts view direction from direction vector |
| `sca` | Applies a scaling factor |
| `tra` | Translates the view or object |
| `sv` | Moves view center to coordinates |
| `view` | Gets/sets view parameters |

### Display Manager

Commands for managing display windows and devices:

| Command | Description |
|---------|-------------|
| `attach` | Opens a display window |
| `release` | Closes a display manager |
| `dm` | Interacts with display manager |
| `adc` | Controls the angle/distance cursor |
| `regdebug` | Toggles display manager debug flag |
| `shaded_mode` | Changes default draw behavior to shaded |

### Database Queries

Commands for inspecting database contents:

| Command | Description |
|---------|-------------|
| `ls` | Lists objects in database |
| `tops` | Lists top-level objects |
| `l` | Verbose description of objects |
| `lt` | Lists child objects of a combination |
| `cat` | Brief description of objects |
| `tree` | Shows hierarchical structure as tree |
| `pathlist` | Lists all paths from combination to primitives |
| `paths` | Lists paths from start to primitives |
| `t` | Lists objects alphabetically |
| `dbfind` | Finds combinations containing specified objects |
| `dbfindtree` | Shows full paths of combinations |
| `expand` | Pattern matching against database objects |
| `exists` | Tests if objects exist (returns 1 or 0) |
| `search` | Find and list objects matching criteria |
| `stat` | Reports information about objects |
| `summary` | Lists counts of primitives, regions, combinations |
| `solid_report` | Lists primitive shapes currently drawn |
| `whatid` | Lists ident number of region |
| `whichid` | Reports usage of region_id property |
| `whichair` | Reports usage of air codes |
| `which_shader` | Lists regions using specified shaders |

### Object Creation

Commands for creating new geometric objects:

| Command | Description |
|---------|-------------|
| `in` | Creates primitive shape (interactive) |
| `make` | Creates shape of specified type |
| `put` | Creates object with supplied attributes (non-interactive) |
| `c` (alias `comb`) | Creates a combination |
| `r` | Creates a region |
| `g` | Creates a group (union of objects) |
| `put_comb` | Inserts combinations/regions with boolean expressions |
| `arb` | Creates ARB shape with rotation angles |
| `3ptarb` | Builds ARB8 by extruding quadrilateral |
| `rfarb` | Creates ARB8 from rotation/fallback angles |
| `inside` | Creates shape inside existing shape |
| `clone` | Deep copy of object with optional geometric pattern |
| `bo` | Creates/retrieves binary opaque objects |
| `make_pnts` | Creates point cloud primitive from file |
| `pnts` | Creates/manipulates point cloud primitive |
| `build_region` | Builds region from formatted solid names |
| `color` | Creates color lookup table entry |

### Object Modification

Commands for editing and transforming objects:

| Command | Description |
|---------|-------------|
| `sed` | Enters primitive edit mode |
| `oed` | Enters matrix edit mode |
| `ted` | Text-based primitive editor |
| `red` | Text-based combination editor |
| `edit` | Edits objects using subcommands |
| `edit_translate` | Translates object positions |
| `p` | Precise primitive editing control |
| `translate` | Precise translation control |
| `rotobj` | Rotates currently edited object |
| `orot` | Rotates object in matrix edit |
| `oscale` | Uniform scaling in matrix edit |
| `qorot` | Rotates object through angle |
| `arced` | Edits transformation matrices of tree leaves |
| `edcomb` | Modifies combination attributes |
| `edgedir` | Sets edge direction |
| `permute` | Permutes ARB vertex labels |
| `mirface` | Mirrors ARB face along axis |
| `mirror` | Mirrors shape/combination across axis |
| `extrude` | Extrudes ARB face through distance |
| `facedef` | Redefines ARB8 face |
| `eqn` | Rotates ARB face via plane equation |
| `matpick` | Selects matrix in path for editing |

### Object Management

Commands for copying, moving, and deleting objects:

| Command | Description |
|---------|-------------|
| `cp` | Copies object |
| `mv` | Renames object |
| `mvall` | Renames object everywhere in database |
| `kill` | Deletes objects from database |
| `killall` | Deletes objects and removes all references |
| `killtree` | Deletes objects and referenced children recursively |
| `killrefs` | Removes references from all combinations |
| `rm` | Removes members from combination |
| `i` | Adds object to end of combination |
| `prefix` | Adds prefix to object names |
| `keep` | Copies objects to file |
| `copyeval` | Creates primitive by applying matrices |
| `copymat` | Copies transformation matrix |

### Boolean Operations & Combinations

Commands for CSG operations:

| Command | Description |
|---------|-------------|
| `comb` | Creates/manipulates combinations |
| `comb_color` | Changes combination color |
| `bev` | Performs boolean operations and stores result |
| `gr` (alias `dg`) | Add/remove primitives from group via GUI |

### Material & Attributes

Commands for material properties and attributes:

| Command | Description |
|---------|-------------|
| `mater` | Assigns shader, color, inheritance |
| `material` | Creates/manages materials and properties |
| `shader` | Assigns shader parameters |
| `edmater` | Edits shader arguments via text editor |
| `wmater` | Writes material info to file |
| `rmater` | Reads material info from file |
| `attr` | Creates/modifies object attributes |
| `get` | Retrieves parameter values |
| `item` | Sets region ident, aircode, material, LOS |
| `regdef` | Sets default region attributes |

### Region Properties

Commands specific to regions:

| Command | Description |
|---------|-------------|
| `edcodes` | Edits region codes via text editor |
| `rcodes` | Reads region attributes from file |
| `wcodes` | Writes region attributes to file |
| `lc` | Lists region codes within group |
| `idents` | Summarizes regions to file |
| `regions` | Creates summary of regions to file |
| `solids` | Lists primitives used in regions |
| `reair` | Sets aircode for all regions in group |
| `reid` | Renumbers region_id sequentially |
| `relos` | Sets LOS percentage for regions in group |
| `remat` | Sets material for regions in group |

### Display Colors

Commands for color management:

| Command | Description |
|---------|-------------|
| `edcolor` | Edits ident-based color table |
| `prcolor` | Lists ident-based color table entries |

### Analysis & Validation

Commands for analyzing geometry:

| Command | Description |
|---------|-------------|
| `analyze` | Reports analytical information about objects |
| `check` | Geometry analysis tool for overlaps/gaps |
| `gqa` | Quantitative geometry analysis |
| `gdiff` | Differential geometry comparator |
| `lint` | Detects and reports database problems |
| `bb` | Reports bounding box dimensions |
| `area` | Calculates presented area of region |

### Raytrace Integration

Commands for raytracing:

| Command | Description |
|---------|-------------|
| `rt` | Executes rt raytracer |
| `art` | Executes art raytracer |
| `rtedge` | Executes rtedge for edge rendering |
| `rtcheck` | Executes rtcheck for overlap detection |
| `rtarea` | Calculates surface areas via raytracing |
| `rtweight` | Calculates mass, centroid, volume |
| `rrt` | Executes custom raytracer |
| `nirt` | Intersects single ray with objects |
| `query_ray` | Runs NIRT on displayed objects |
| `vnirt` | Converts view coords to model for NIRT |
| `vquery_ray` | View coordinate version of query_ray |
| `qray` | Gets/sets query ray characteristics |

### Plot & Export

Commands for exporting geometry:

| Command | Description |
|---------|-------------|
| `plot` | Creates UNIX plot of display |
| `postscript` | Outputs display in PostScript format |
| `screengrab` | Saves display to image file |
| `saveview` | Saves view parameters as rt script |
| `prj_add` | Appends information to shader file |

### Database Management

Commands for database operations:

| Command | Description |
|---------|-------------|
| `opendb` | Opens database file |
| `title` | Gets/sets database title |
| `units` | Gets/sets database units |
| `dbconcat` | Concatenates another database |
| `dump` | Copies entire database to file |
| `dup` | Checks for duplicate names |
| `dbupgrade` | Upgrades database format |
| `db` | Interface to database manipulation routines |
| `db_glob` | Globs string against database |
| `garbage_collect` | Eliminates unused database space |
| `sync` | Writes memory contents to disk |

### Matrix Operations

Commands for transformation matrices:

| Command | Description |
|---------|-------------|
| `push` | Pushes matrices down to primitives |
| `pull` | Pulls matrices up to specified objects |
| `xpush` | Pushes matrices and replaces with identity |
| `npush` | Push matrices down hierarchy |
| `putmat` | Replaces transformation matrix |
| `showmats` | Lists matrices along path |

### NMG (N-Manifold Geometry) Operations

Commands for NMG solids:

| Command | Description |
|---------|-------------|
| `facetize` | Creates NMG/BoT approximation |
| `nmg_collapse` | Simplifies NMG via edge decimation |
| `nmg_simplify` | Converts NMG to simpler primitive |
| `decompose` | Separates NMG into constituent shells |
| `shells` | Separates NMG into shells |
| `fracture` | Creates new NMG for each face |

### BoT (Bag of Triangles) Operations

Commands for BoT mesh operations:

| Command | Description |
|---------|-------------|
| `bot` | Performs BoT operations |
| `bot_check` | Tests BoT validity |
| `bot_condense` | Eliminates unused vertices |
| `bot_decimate` | Reduces triangle count |
| `bot_extrude` | Generates volumetric BoT from plate mode |
| `bot_face_fuse` | Eliminates duplicate faces |
| `bot_face_sort` | Optimizes triangle ordering for raytracing |
| `bot_flip` | Reverses all facet normals |
| `bot_repair` | Generates manifold solid mesh |
| `bot_split` | Splits disjoint facet groups |
| `bot_sync` | Synchronizes facet normals |
| `bot_vertex_fuse` | Eliminates duplicate vertices |

### BREP (Boundary Representation) Operations

Commands for NURBS BREP objects:

| Command | Description |
|---------|-------------|
| `brep` | Primary interface for BREP objects |
| `brep_info` | Reports BREP component information |
| `brep_intersect` | Intersects BREP components |
| `brep_plot` | Plots BREP components |
| `brep_selection` | Operates on BREP components |

### Primitive-Specific Operations

Commands for specific primitive types:

| Command | Description |
|---------|-------------|
| `cpi` | Copies and positions TGC |
| `rcc-blend` | Generates blend at RCC end |
| `rcc-cap` | Rounds cylinder end with ellipsoid |
| `rcc-tgc` | Creates TGC at RCC end |
| `rcc-tor` | Rounds RCC edges with torus |
| `rpp-arch` | Rounds RPP face with RCC |
| `rpp-cap` | Creates ARB6 cap on RPP face |
| `sph-part` | Creates PART encompassing two spheres |
| `tor-rcc` | Creates RCC filling torus hole |
| `track` | Builds vehicle track representation |

### Voxelization

Commands for voxel operations:

| Command | Description |
|---------|-------------|
| `voxelize` | Creates voxel approximation of objects |

### Simulation

Commands for physics simulation:

| Command | Description |
|---------|-------------|
| `simulate` | Bullet-based physics simulator |

### Display Drawing

Commands for custom display graphics:

| Command | Description |
|---------|-------------|
| `vdraw` | Draws lines and polygons in display |

### Graph Operations

Commands for database graph operations:

| Command | Description |
|---------|-------------|
| `graph` | Queries/manipulates database graph |
| `igraph` | Interactive graph-based visualization |

### Animation

Commands for animation:

| Command | Description |
|---------|-------------|
| `animmate` | Starts animation tool |
| `preview` | Previews animation scripts |

### Input Simulation

Commands for simulating user input:

| Command | Description |
|---------|-------------|
| `press` | Simulates button press |
| `knob` | Simulates knob input |
| `M` | Sends mouse event |
| `ill` | Selects object in illuminate mode |
| `keypoint` | Gets/sets keypoint |

### Display Selection

Commands for selecting displayed objects:

| Command | Description |
|---------|-------------|
| `e_id` | Draws objects by region ID range |
| `eac` | Draws regions by aircode |

### File System

Commands for file system operations:

| Command | Description |
|---------|-------------|
| `cd` | Changes current directory |
| `pwd` | Prints current directory |

### Help & Documentation

Commands for getting help:

| Command | Description |
|---------|-------------|
| `help` | Lists available commands with usage |
| `helpdevel` | Lists developer commands |
| `helplib` | Lists library commands |
| `apropos` | Searches command usage messages |
| `aproposdevel` | Searches developer command messages |
| `aproposlib` | Searches library command messages |
| `man` | Opens graphical man page viewer |

### Debugging

Commands for debugging:

| Command | Description |
|---------|-------------|
| `debug` | Sets/checks BRL-CAD library debug flags |
| `debugbu` | Sets/checks libbu debug flags |
| `debuglib` | Sets/checks librt debug flags |
| `debugnmg` | Lists NMG processing debug flags |
| `debugdir` | Dumps in-memory directory |

### System & Environment

Commands for system interaction:

| Command | Description |
|---------|-------------|
| `env` | Prints environmental variables |
| `vars` | Lists MGED variables and values |
| `tol` | Lists/sets tolerance settings |
| `status` | Returns state, view, units, matrices |
| `delay` | Delays before next command |
| `process` (alias `ps`) | Lists/manages subprocesses |

### Session Management

Commands for session control:

| Command | Description |
|---------|-------------|
| `exit` (aliases `q`, `quit`) | Ends MGED session |
| `source` | Executes external script file |
| `echo` | Echoes text (for scripts) |
| `journal` | Starts/stops command journaling |
| `history` | Displays command history |

### GUI Integration

Commands for GUI interaction:

| Command | Description |
|---------|-------------|
| `gui` | Creates default Tcl/Tk GUI |
| `loadtk` | Loads Tk window library |
| `overlaps_tool` | GUI for visualizing overlaps |
| `hide` | Sets hidden flag for objects |
| `unhide` | Removes hidden flag |
| `listeval` | Displays parameters after path transformations |

## Integration Tips

### Working with User Requirements

When users request CAD models:

1. **Clarify specifications**: Ask about dimensions, units, material
2. **Break down complexity**: Divide into primitive shapes
3. **Show your work**: Explain each step
4. **Visualize results**: Describe what the model looks like
5. **Provide alternatives**: Suggest variations or improvements

### Iterative Refinement

Build models progressively:
1. Create basic shape
2. Show to user (describe it)
3. Refine based on feedback
4. Add details incrementally
5. Finalize with materials and properties

## Conclusion

The `mged_mcp` tool provides powerful CAD modeling capabilities through MGED's CSG system. By understanding primitive shapes, boolean operations, and hierarchical assembly, you can create sophisticated 3D models entirely through command execution. Remember to:

- Explore before creating
- Build hierarchically
- Use descriptive naming
- Test incrementally
- Handle errors gracefully
- Provide clear explanations to users

With these guidelines, you can effectively assist users in creating professional CAD models using BRL-CAD's proven solid modeling technology.
