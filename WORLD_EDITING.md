# Painting the West Quest world

`scenes/world_editor.tscn` starts completely blank. It is instanced by `main.tscn`, so changes you save here appear when you run the game.

## Paint a first playable patch

1. In Godot's **FileSystem** dock, double-click `scenes/world_editor.tscn`.
2. In the **Scene** dock, select **Ground**. The bottom panel changes to **TileMap** and shows the available TileSet sources.
3. In that bottom panel, select a grass tile, then use the paint tool (or `D`) and drag in the 2D viewport. Paint a generous patch around the origin `(0, 0)`; the player begins at `(0, 64)`.
4. Select **Paths**, choose a dirt or stone tile, and paint a road over the grass.
5. Select **Structures** for walls, buildings, bridges, and cliffs. Tiles in this layer are collision-ready, so the player cannot walk through them.
6. Select **Props** for trees, rocks, crates, and foliage. Save the scene with `Ctrl+S`, then press `F6` to test the editor scene or `F5` to run the game.

## Essential controls

- Left-click / drag: paint the selected tile.
- Right-click / drag: erase tiles from the selected layer.
- Mouse wheel: zoom; middle-mouse drag: pan.
- Rectangle, line, bucket, and selection tools are in the TileMap panel toolbar—use them for large grass areas and straight roads.
- Only paint on the currently selected layer. If a tile seems missing, check that you are on the intended layer.

Keep ground on **Ground**, roads on **Paths**, solid buildings/cliffs on **Structures**, and decorative objects on **Props**. Trees and ordinary foliage are currently visual-only, so they cannot create surprise blocking tiles while you paint; add tree colliders later once their placements are final.
