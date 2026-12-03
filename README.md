# Whispers of Eldoria

An original top-down cozy fantasy farming adventure made with Godot 4.4.1 and GDScript. Android landscape target; offline-first.

## Current playable foundation

- Top-down movement with keyboard and on-screen directional controls.
- Procedurally drawn pixel-inspired homestead, house, lake, trees, player and villager.
- Farming loop: till soil, plant turnip seeds, water crops, wait through in-game days, harvest.
- Inventory counts and selling harvested turnips for coins.
- First villager interaction and a simple harvest quest with a reward.
- Day, season and clock progression.
- JSON save/load, version field and automatic day-boundary saves.
- Android export preset and GitHub Actions APK artifact workflow.

Fishing, mining, crafting, animals, cooking, expanded NPC schedules, all eight world regions and the multi-chapter narrative are planned milestones, not yet implemented.

## Run in Godot

1. Install Godot 4.4.1 standard build.
2. Clone this repository.
3. Import project.godot in Godot.
4. Press F5 to run.

Desktop: WASD / arrow keys move, E interacts, keys 1–4 select farming tools. Android uses on-screen controls.

## Build Android APK with GitHub Actions

1. Open the repository Actions tab.
2. Select Android Build.
3. Choose Run workflow, or push a project change to main.
4. Wait for the workflow to finish successfully.
5. Open the run and download the Whispers-of-Eldoria-Android artifact.
6. Extract the ZIP and install the APK.

The workflow uses barichello/godot-ci:4.4.1, validates the project, runs a headless smoke test, exports a debug APK and uploads it. Android Studio is not required on your computer.

## Technical details

- Renderer: Compatibility (OpenGL ES 3).
- Logical resolution: 1280×720 with canvas-items scaling.
- Android package: com.abolfazlansari.whispersofeldoria
- Version: 0.1.0, build 1.
- Save location: user://eldoria_save.json.

This is an early playable foundation, not the complete master design scope. README and release notes will be updated as systems are implemented and verified.
