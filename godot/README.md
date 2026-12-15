# Shadow Knight — Native Godot Edition

This is the native Godot 4 source project, separate from the browser-playable build in the repository root.

## Run
1. Install Godot 4.3 or newer.
2. Open the `godot/project.godot` file with Godot.
3. Press F6/F5 to run the main scene.

## Controls
- A/D or arrows: move
- Space/W: jump; unlock double jump after four relics
- J: sword attack
- K/Shift: dash after two relics
- R: restart

## Architecture
- `scripts/player.gd`: CharacterBody2D movement, combat state, health and ability unlocks.
- `scripts/enemy.gd`: enemy patrol, health and hit reaction.
- `scripts/world.gd`: procedural level collision, platforms, relic progression, HUD and camera.
- `scenes/main.tscn`: entry scene.

The browser build remains at the repository root and GitHub Pages continues to serve it. The Godot edition is the foundation for native desktop exports and later asset-rich production work.
