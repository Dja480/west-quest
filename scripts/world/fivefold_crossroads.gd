class_name FivefoldCrossroads
extends Node2D


func _ready() -> void:
	# The town itself is painted and saved in the TileMap layers. This script only
	# mounts gameplay markers; it never generates terrain, buildings, or props.
	call_deferred("_mount_gameplay_controller")


func _mount_gameplay_controller() -> void:
	# The world scene is the stable composition point. Mount gameplay here so a
	# stale editor copy of Main cannot silently drop quests or combat encounters.
	var main := get_parent()
	if main == null or main.get_node_or_null("FivefoldGame") != null:
		return
	var controller := FivefoldGame.new()
	controller.name = "FivefoldGame"
	main.add_child(controller)
