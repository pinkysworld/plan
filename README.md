# Dispatch Planner 2026

Original 2D logistics/dispatch management sim prototype built in Godot 4.x for macOS.

## Run
1. Install **Godot 4.x**.
2. Open the project folder in the Godot editor.
3. Press **Play**.

## Configure map tiles and routing
Configuration is stored in `user://config.json` (auto-created). Example:
```json
{
  "tile_url_template": "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
  "routing_base_url": "https://router.project-osrm.org"
}
```
- `tile_url_template` supports `{z}`, `{x}`, `{y}` tokens.
- `routing_base_url` should point to an OSRM-compatible server.

If routing fails, the game falls back to straight-line distance and shows a warning banner.

## macOS export steps
1. Install the **macOS** export template in the Godot Editor.
2. Go to **Project → Export**.
3. Add a **macOS** preset and export a `.app` bundle.

## Data attribution
- Map tiles and routing are based on OpenStreetMap data. The map view overlays:
  `© OpenStreetMap contributors`.

## Project structure
- `autoload/` — global singletons (game state, time, economy, routing, etc.)
- `scenes/` — UI and gameplay scenes
- `scripts/` — typed GDScript logic for scenes
- `data/` — JSON data (economy defaults, cities, tolls, requests)

## MVP loop
- Start in the Office Building.
- Open Dispatch, accept a job, plan route, dispatch.
- Fast-forward to end of day to trigger simulation and autosave.
- Visit Home to view personal stats.
