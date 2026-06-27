class_name InteractionSignpost
extends Node2D

signal interacted(signpost: InteractionSignpost)

@export var sign_title := "Signpost"
@export var prompt_text := "[E] Read signpost"
@export var interaction_radius := 74.0
@export var is_active := true

var _player_in_range := false


func _ready() -> void:
	add_to_group("signposts")
	queue_redraw()


func _process(_delta: float) -> void:
	if not is_active:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	_player_in_range = player != null and global_position.distance_to(player.global_position) <= interaction_radius
	if _player_in_range and InputMap.has_action("interact") and Input.is_action_just_pressed("interact"):
		interacted.emit(self)


func _unhandled_input(event: InputEvent) -> void:
	# The project input map defines E normally. This fallback keeps signposts
	# usable during a live editor session that has not reloaded project.godot yet.
	if not is_active or not _player_in_range or InputMap.has_action("interact"):
		return
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_E or event.physical_keycode == KEY_E):
		interacted.emit(self)


func _draw() -> void:
	var glow := Color("ffd468") if _player_in_range and is_active else Color("c58a42")
	draw_circle(Vector2(0.0, -44.0), 18.0, Color(glow, 0.20))
	draw_rect(Rect2(-4.0, -10.0, 8.0, 40.0), Color("5a3823"))
	draw_rect(Rect2(-27.0, -38.0, 54.0, 27.0), Color("9a6334"))
	draw_rect(Rect2(-24.0, -35.0, 48.0, 21.0), glow)
	var font := ThemeDB.fallback_font
	var title_size := font.get_string_size(sign_title, HORIZONTAL_ALIGNMENT_CENTER, -1.0, 11)
	draw_string(font, Vector2(-title_size.x * 0.5, -20.0), sign_title, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 11, Color("2a190e"))
