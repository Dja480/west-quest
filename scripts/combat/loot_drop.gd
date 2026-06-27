class_name LootDrop
extends Node2D

var value := 5
var _time_left := 15.0
var _collected := false


func _ready() -> void:
	add_to_group("loot")
	queue_redraw()


func _process(delta: float) -> void:
	_time_left -= delta
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null and not _collected and global_position.distance_to(player.global_position) < 34.0:
		_collected = true
		var stats := player.get_node_or_null("Stats") as PlayerStats
		if stats != null:
			stats.add_money(value)
		CombatText.spawn(get_parent(), global_position + Vector2(0.0, -18.0), "+$%d" % value, Color("ffd24a"))
		queue_free()
	if _time_left <= 0.0:
		queue_free()


func _draw() -> void:
	var pulse := 1.0 + sin(Time.get_ticks_msec() * 0.008) * 0.12
	draw_circle(Vector2.ZERO, 8.0 * pulse, Color("e5ab28"))
	draw_circle(Vector2(-2.0, -2.0), 3.0, Color("fff4b0"))


static func spawn(parent: Node, world_position: Vector2, amount: int) -> void:
	var drop := LootDrop.new()
	drop.global_position = world_position
	drop.value = amount
	parent.add_child(drop)
