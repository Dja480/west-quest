# Drag-in settlement pieces

These are reusable scenes, not pre-placed town objects. Drag any `.tscn` file
from this folder directly into `scenes/world_editor.tscn` and move it where you
want it.

- `tent_*`: market tents / small stations.
- `outpost_*`: compact buildings.
- `npc_*`: animal-folk NPCs with their feet on the scene origin.

For correct depth, place the scene under a `Node2D` with `y_sort_enabled` set
to true, alongside the player. Keep background-only things such as low grass
or floor detail on the TileMap layers.

