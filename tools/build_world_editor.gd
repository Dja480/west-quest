extends SceneTree

# One-time builder for the editor-native world-painting setup.
# Run with: godot --headless --path . --script res://tools/build_world_editor.gd

const TILE_SIZE := Vector2i(32, 32)
const TILESET_PATH := "res://tilesets/west_quest_world.tres"
const SCENE_PATH := "res://scenes/world_editor.tscn"


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tilesets"))
	_build_tileset()
	_build_scene()
	quit()


func _build_tileset() -> void:
	var tileset := TileSet.new()
	tileset.tile_size = TILE_SIZE
	tileset.add_physics_layer()

	_add_atlas(tileset, 0, "res://assets/third_party/cainos_top_down_basic/Texture/TX Tileset Grass.png", Vector2i(8, 8))
	_add_atlas(tileset, 1, "res://assets/third_party/cainos_top_down_basic/Texture/TX Tileset Stone Ground.png", Vector2i(8, 8))
	_add_atlas(tileset, 2, "res://assets/third_party/cainos_top_down_basic/Texture/TX Struct.png", Vector2i(16, 16), true)
	_add_atlas(tileset, 3, "res://assets/third_party/cainos_top_down_basic/Texture/TX Plant.png", Vector2i(16, 16), false, Rect2i(Vector2i.ZERO, Vector2i(4, 5)))
	_add_atlas(tileset, 4, "res://assets/third_party/cainos_top_down_basic/Texture/TX Props.png", Vector2i(16, 16))

	# A full tree occupies four atlas cells across and five tall. Keep it visual-only
	# while painting; add deliberate collision later once the map layout is stable.
	var plants := tileset.get_source(3) as TileSetAtlasSource
	plants.create_tile(Vector2i(0, 0), Vector2i(4, 5))

	var save_error := ResourceSaver.save(tileset, TILESET_PATH)
	if save_error != OK:
		push_error("Could not save TileSet: %s" % save_error)


func _add_atlas(tileset: TileSet, source_id: int, texture_path: String, grid_size: Vector2i, solid: bool = false, reserved: Rect2i = Rect2i()) -> void:
	var atlas := TileSetAtlasSource.new()
	atlas.texture = load(texture_path)
	atlas.texture_region_size = TILE_SIZE
	for y in range(grid_size.y):
		for x in range(grid_size.x):
			var coords := Vector2i(x, y)
			if reserved.has_point(coords):
				continue
			atlas.create_tile(coords)
	tileset.add_source(atlas, source_id)
	if solid:
		# TileData learns the TileSet's physics-layer count only after its atlas
		# source has been attached to the TileSet.
		for y in range(grid_size.y):
			for x in range(grid_size.x):
				var coords := Vector2i(x, y)
				if reserved.has_point(coords):
					continue
				var tile_data := atlas.get_tile_data(coords, 0)
				tile_data.set_collision_polygons_count(0, 1)
				tile_data.set_collision_polygon_points(
					0, 0,
					PackedVector2Array([Vector2.ZERO, Vector2(TILE_SIZE.x, 0), Vector2(TILE_SIZE), Vector2(0, TILE_SIZE.y)])
				)


func _build_scene() -> void:
	var tileset := load(TILESET_PATH) as TileSet
	var root := Node2D.new()
	root.name = "WorldEditor"

	var ground := _make_layer("Ground", tileset, 0)
	var paths := _make_layer("Paths", tileset, 1)
	var structures := _make_layer("Structures", tileset, 2)
	var props := _make_layer("Props", tileset, 3)
	root.add_child(ground)
	root.add_child(paths)
	root.add_child(structures)
	root.add_child(props)
	ground.owner = root
	paths.owner = root
	structures.owner = root
	props.owner = root

	# Intentionally empty: paint the world by hand in Godot's 2D editor.

	var packed := PackedScene.new()
	var pack_error := packed.pack(root)
	if pack_error == OK:
		var save_error := ResourceSaver.save(packed, SCENE_PATH)
		if save_error != OK:
			push_error("Could not save editor world scene: %s" % save_error)
	else:
		push_error("Could not pack editor world scene: %s" % pack_error)
	root.queue_free()


func _make_layer(layer_name: String, tileset: TileSet, z_index: int) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = tileset
	layer.z_index = z_index
	return layer
