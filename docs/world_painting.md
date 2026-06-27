# Painting the Fivefold Crossroads

`scenes/world_editor.tscn` is intentionally empty. It has no authored town,
stairs, filler props, or NPC placement. The named layers are there so you can
paint the place yourself without fighting depth order later.

## TileMap layers

| Layer | Use it for |
| --- | --- |
| `Ground_Grass` | Grass and other base ground tiles. |
| `Ground_Detail` | Flowers, stones, grass tufts, shallow visual detail. |
| `Paths_Auto` | Terrain-painted cobblestone or dirt paths. |
| `Water_Auto` | Terrain-painted water. |
| `Buildings` | Manually placed wall/roof pieces, if you want tile-built structures. |
| `Props_Back` | Trees, tall bushes, fences, and objects the player can walk behind. |
| `Props_Front` | Foreground clutter that should always draw in front. |

## Auto-tiling

1. Open `scenes/world_editor.tscn`, select `Paths_Auto`, and open the
   **TileMap** panel at the bottom of Godot.
2. Switch from **Tiles** to **Terrains**.
3. Choose **Cobblestone Path** to paint connected paths. Godot selects the
   centre, edge, and corner tile based on neighbours, which is the workflow in
   the video you sent.
4. **Dirt Path** and **Water** are seamless paint terrains. They can be
   painted with the same Terrain tools now; add dedicated shoreline/border art
   later if you want them to have sculpted edges too.

The terrain brush has a size field in the TileMap panel. Increase it when
blocking in large areas, then reduce it for the edges.

## Palette sources

The TileSet uses the existing Cainos top-down artwork plus a few matching
original support assets:

- Grass, path transitions, and ground variation.
- Stone, walls, building pieces, plants, trees, signs, barrels, crates,
  baskets, fences, shadows, and other props.
- Original dirt and water paint tiles.

Use the **Tiles** tab to select a source texture, then use the atlas grid to
paint trees, baskets, signs, props, and building parts. Place tall trees and
large structures in `Props_Back`; use `Props_Front` only when you deliberately
want them to cover the character.

## Tents, buildings, and NPCs

Drag ready-made scenes from `scenes/placeables/` into the world rather than
painting them into a TileMap. They are reusable and can be moved, duplicated,
or deleted without touching your terrain. The README in that folder identifies
each scene.
