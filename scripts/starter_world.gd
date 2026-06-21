class_name StarterWorld
extends Node2D

const WORLD_BOUNDS := Rect2(0.0, 0.0, 2400.0, 1600.0)
const INK := Color("263334")
const WATER := Color("3f91bd")
const GRASS := Color("7ba65d")
const DESERT := Color("d7a05b")
const TILE_SIZE := 32.0

const GRASS_TEXTURE := preload("res://assets/third_party/cainos_top_down_basic/Texture/TX Tileset Grass.png")
const PLANT_TEXTURE := preload("res://assets/third_party/cainos_top_down_basic/Texture/TX Plant.png")
const PROP_TEXTURE := preload("res://assets/third_party/cainos_top_down_basic/Texture/TX Props.png")
const STRUCT_TEXTURE := preload("res://assets/third_party/cainos_top_down_basic/Texture/TX Struct.png")

var _font: Font


func _ready() -> void:
	_font = ThemeDB.fallback_font
	_build_world_collision()
	queue_redraw()


func _draw() -> void:
	# Cainos' tiles are used as the visual base. Raised structures and trees make
	# the world read as Cat-Quest-style 2.5D instead of as a flat paper map.
	_draw_grass_tiles()
	_draw_grass_texture()
	_draw_desert()
	_draw_river_and_bridge()
	_draw_roads()
	_draw_forest_edge()
	_draw_desert_details()
	_draw_waycross_outpost()
	_draw_signposts()


func _draw_grass_tiles() -> void:
	for x in range(0, int(WORLD_BOUNDS.size.x), int(TILE_SIZE)):
		for y in range(0, int(WORLD_BOUNDS.size.y), int(TILE_SIZE)):
			var source := Rect2(0, 0, TILE_SIZE, TILE_SIZE)
			# Sparse variants from the supplied grass sheet keep the ground from
			# becoming a carpet of identical pixels.
			if (x * 31 + y * 17) % 29 == 0:
				source = Rect2(32, 0, TILE_SIZE, TILE_SIZE)
			draw_texture_rect_region(GRASS_TEXTURE, Rect2(x, y, TILE_SIZE, TILE_SIZE), source)


func _draw_grass_texture() -> void:
	for x in range(60, 2380, 55):
		for y in range(45, 1570, 70):
			var offset := Vector2(float((x * 17 + y * 7) % 19), float((x * 5 + y * 11) % 23))
			draw_line(Vector2(x, y) + offset, Vector2(x + 7, y - 10) + offset, Color("5d8d50"), 2.0)


func _draw_desert() -> void:
	var sand := PackedVector2Array([
		Vector2(0, 960), Vector2(190, 860), Vector2(410, 900), Vector2(600, 1080),
		Vector2(760, 1310), Vector2(920, 1600), Vector2(0, 1600),
	])
	draw_colored_polygon(sand, DESERT)
	for point in [Vector2(170, 1110), Vector2(390, 1050), Vector2(530, 1270), Vector2(250, 1420), Vector2(700, 1460)]:
		draw_circle(point, 42.0, Color("be7a42"))
		draw_circle(point + Vector2(-8, -7), 29.0, Color("d58a48"))


func _draw_river_and_bridge() -> void:
	var river := PackedVector2Array([
		Vector2(1650, 0), Vector2(1585, 190), Vector2(1655, 370), Vector2(1580, 560),
		Vector2(1640, 760), Vector2(1560, 980), Vector2(1630, 1180), Vector2(1565, 1400),
		Vector2(1600, 1600), Vector2(1850, 1600), Vector2(1840, 1400), Vector2(1900, 1180),
		Vector2(1825, 980), Vector2(1900, 760), Vector2(1835, 560), Vector2(1905, 370),
		Vector2(1830, 190), Vector2(1885, 0),
	])
	draw_colored_polygon(river, WATER.darkened(0.35))
	draw_polyline(river, WATER, 16.0, true)
	# Water highlights.
	for y in range(100, 1550, 125):
		draw_arc(Vector2(1740 + ((y * 13) % 70), y), 36, 0.3, 2.8, 12, Color("9fd1df"), 3.0)
	# Bridge is the only crossing in the prototype region.
	draw_rect(Rect2(1510, 735, 430, 94), Color("5a3828"))
	draw_rect(Rect2(1510, 747, 430, 70), Color("bd8850"))
	for x in range(1520, 1930, 30):
		draw_line(Vector2(x, 747), Vector2(x, 817), Color("7d4b31"), 3.0)
	draw_line(Vector2(1510, 735), Vector2(1940, 735), Color("e0b06a"), 6.0)
	draw_line(Vector2(1510, 829), Vector2(1940, 829), Color("e0b06a"), 6.0)


func _draw_roads() -> void:
	var main_road := PackedVector2Array([Vector2(80, 700), Vector2(520, 710), Vector2(940, 700), Vector2(1200, 755), Vector2(1740, 782), Vector2(2320, 710)])
	_draw_road(main_road, 88.0)
	_draw_road(PackedVector2Array([Vector2(925, 705), Vector2(830, 900), Vector2(710, 1120), Vector2(550, 1450)]), 70.0)
	_draw_road(PackedVector2Array([Vector2(1080, 730), Vector2(1030, 500), Vector2(900, 250)]), 64.0)


func _draw_road(points: PackedVector2Array, width: float) -> void:
	draw_polyline(points, Color("a87547"), width + 10.0, true)
	draw_polyline(points, Color("d1a467"), width, true)
	draw_polyline(points, Color("e3bf81"), width - 18.0, true)


func _draw_forest_edge() -> void:
	var trees := [
		Vector2(220, 210), Vector2(340, 300), Vector2(470, 210), Vector2(620, 300), Vector2(780, 160),
		Vector2(1020, 190), Vector2(1180, 250), Vector2(1280, 430), Vector2(220, 470), Vector2(430, 540),
		Vector2(620, 460), Vector2(810, 390), Vector2(1120, 540), Vector2(1290, 620), Vector2(340, 810),
	]
	for tree in trees:
		_draw_tree(tree)


func _draw_tree(position: Vector2) -> void:
	# Large layered canopy from the Cainos plant sheet. The trunk is the gameplay
	# anchor, while the canopy rises above it to sell height.
	draw_texture_rect_region(
		PLANT_TEXTURE,
		Rect2(position.x - 64.0, position.y - 148.0, 128.0, 160.0),
		Rect2(0, 0, 128, 160)
	)


func _draw_desert_details() -> void:
	for cactus in [Vector2(130, 1210), Vector2(330, 1180), Vector2(470, 1350), Vector2(610, 1510), Vector2(185, 1490)]:
		_draw_cactus(cactus)
	for rock in [Vector2(850, 1210), Vector2(980, 1300), Vector2(1370, 1220), Vector2(1460, 1080), Vector2(2010, 990), Vector2(2120, 1050)]:
		_draw_rock(rock)


func _draw_cactus(position: Vector2) -> void:
	draw_circle(position, 20.0, Color("254e42"))
	draw_rect(Rect2(position.x - 10, position.y - 42, 20, 65), Color("4d9870"))
	draw_circle(position + Vector2(0, -42), 10.0, Color("5ca77a"))
	draw_rect(Rect2(position.x - 27, position.y - 20, 17, 11), Color("4d9870"))
	draw_rect(Rect2(position.x + 10, position.y - 31, 17, 11), Color("4d9870"))


func _draw_rock(position: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([position + Vector2(-26, 15), position + Vector2(-15, -16), position + Vector2(18, -25), position + Vector2(34, 12), position + Vector2(16, 26)]), Color("65716c"))


func _draw_waycross_outpost() -> void:
	# First raised landmark using the original prop and structure sheets.
	# It is deliberately a compact ruin/outpost: the future town will grow around it.
	for x in range(980, 1370, 64):
		draw_texture_rect_region(STRUCT_TEXTURE, Rect2(x, 485, 64, 128), Rect2(0, 0, 64, 128))
	draw_texture_rect_region(PROP_TEXTURE, Rect2(1140, 430, 96, 96), Rect2(352, 192, 96, 96))
	draw_texture_rect_region(PROP_TEXTURE, Rect2(1015, 625, 64, 64), Rect2(96, 0, 64, 64))
	draw_texture_rect_region(PROP_TEXTURE, Rect2(1305, 620, 64, 64), Rect2(128, 0, 64, 64))


func _draw_signposts() -> void:
	_label("WAYCROSS OUTPOST", Vector2(1072, 475), Color("fff0ba"), 21)
	_label("To the Scaled Sun Frontier", Vector2(400, 980), Color("f5d7a0"), 17)
	_label("Old Imperial Road", Vector2(1860, 680), Color("eef0df"), 17)


func _label(text: String, position: Vector2, color: Color, size: int) -> void:
	draw_string(_font, position + Vector2(2, 2), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.08, 0.06, 0.05, 0.75))
	draw_string(_font, position, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _build_world_collision() -> void:
	# Invisible map edges keep the player inside the starter region.
	_add_box(Vector2(1200, -20), Vector2(2400, 40))
	_add_box(Vector2(1200, 1620), Vector2(2400, 40))
	_add_box(Vector2(-20, 800), Vector2(40, 1600))
	_add_box(Vector2(2420, 800), Vector2(40, 1600))
	# River banks, leaving the wooden bridge crossing open between y=735 and 829.
	_add_box(Vector2(1740, 365), Vector2(250, 730))
	_add_box(Vector2(1740, 1215), Vector2(250, 770))
	for tree in [Vector2(220, 210), Vector2(340, 300), Vector2(470, 210), Vector2(620, 300), Vector2(780, 160), Vector2(1020, 190), Vector2(1180, 250), Vector2(1280, 430), Vector2(220, 470), Vector2(430, 540), Vector2(620, 460), Vector2(810, 390), Vector2(1120, 540), Vector2(1290, 620), Vector2(340, 810)]:
		_add_circle(tree + Vector2(0, 20), 25.0)


func _add_box(position: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	body.position = position
	collider.shape = shape
	body.add_child(collider)
	add_child(body)


func _add_circle(position: Vector2, radius: float) -> void:
	var body := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = radius
	body.position = position
	collider.shape = shape
	body.add_child(collider)
	add_child(body)
