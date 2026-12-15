# Shadow Knight — Native Godot Edition

A native Godot 4 project, separate from the browser build in the repository root.

## Run
1. Install Godot 4.3 or newer.
2. Open `godot/project.godot` in Godot.
3. Press F6/F5 to run the main scene.

## Controls
- Keyboard: A/D or arrows to move, Space/W to jump, J to attack, K/Shift to dash.
- Touch: large on-screen movement, jump, attack and dash buttons are enabled for tablets and phones.
- Double jump unlocks after four relics; dash unlocks after two.

## Tablet-oriented rendering
- 1600×900 logical landscape viewport with `canvas_items` scaling and `expand` aspect handling.
- 60 FPS cap for a stable baseline; the game scales to the device display.
- Compatibility renderer (OpenGL) is retained for broader device support. This build uses 2D effects, not hardware ray tracing.
- R: restart; after defeat, respawn at the last shrine
- Esc: pause/unpause

## Current gameplay
- Five collectible relics and ability unlock progression.
- Four patrol enemies.
- The Ashen Warden boss has 12 health, a telegraphed attack, and a faster second phase at half health.
- Reaching the eastern shrine activates a checkpoint used after defeat.
- HUD displays health, relic progress, and boss health.

## Project layout
- `scripts/player.gd`: movement, combat, health and abilities.
- `scripts/enemy.gd`: patrol enemy AI.
- `scripts/boss.gd`: boss phases, attack telegraph and health.
- `scripts/world.gd`: level geometry, encounters, checkpoint, HUD and camera.
- `scenes/main.tscn`: entry scene.

The browser build remains at the repository root. This Godot source has not yet been run or exported in the Godot editor; verify it in Godot 4.3+ before treating it as a release build.
