# Unity connection workspace

This folder is a separate Unity 6 workspace. The existing Godot game remains in `../godot` and is not modified by this setup.

## AI bridge

The Unity Package Manager dependency for **MCP for Unity** is already listed in `Packages/manifest.json`:

`https://github.com/CoplayDev/unity-mcp.git?path=/MCPForUnity#v10.3.0`

When this folder is opened in Unity Editor 2021.3 LTS or newer (including Unity 6), Unity Package Manager can resolve the package. In the Editor, use **Window → MCP for Unity** to configure an MCP client.

## Important limitation

This prepares the Unity project and declares the bridge package; it does not create a live Unity Editor session or connect ChatGPT to one. A running Unity Editor on a computer or hosted desktop is still required. This setup does not convert or copy the Godot game into Unity.
