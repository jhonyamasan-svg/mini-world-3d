# Mini World 3D: Roblox version

A small 3D world to explore in Roblox. Walk around the forest and collect all 15 gems.

## Setup in Roblox Studio

1. Open Roblox Studio and create a new **Baseplate** place.
2. In the **Explorer**, find **ServerScriptService**. Right-click it, choose **Insert Object > Script**, rename it `MiniWorldServer`, and paste in the contents of `ServerScriptService/MiniWorldServer.server.lua`.
3. Find **StarterPlayer > StarterPlayerScripts**. Right-click it, choose **Insert Object > LocalScript**, rename it `MiniWorldClient`, and paste in the contents of `StarterPlayerScripts/MiniWorldClient.client.lua`.
4. Press **Play** to test. Use WASD to move, Space to jump, and walk into the glowing gems to collect them.
5. To publish, use **File > Publish to Roblox**.

## Notes

- The world (ground, trees, rocks, gems) is built by the server script when the game starts, so you only need these two scripts.
- Gem count shows top-left and on the leaderboard. A message appears when every gem is taken.
- The world layout uses a fixed random seed, so it looks the same every time.
- Trees and rocks block movement. The spawn area in the middle is kept clear.
- Not tested in Roblox Studio yet. Run it once and tell me about any errors.
