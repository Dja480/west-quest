extends SceneTree

const RIG_SCENE := preload("res://scenes/player_cutout_rig.tscn")
const OUT_PATH := "res://_codex_video_frames/rig_roll_preview.png"


func _init() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(720, 540)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	var background := ColorRect.new()
	background.color = Color(0.88, 0.88, 0.88)
	background.size = Vector2(720, 540)
	viewport.add_child(background)

	var directions := [
		KingdomPlayerController.SpriteDirection.TOP_LEFT,
		KingdomPlayerController.SpriteDirection.TOP_RIGHT,
		KingdomPlayerController.SpriteDirection.BOTTOM_LEFT,
		KingdomPlayerController.SpriteDirection.BOTTOM_RIGHT,
	]
	var labels := ["top-left", "top-right", "bottom-left", "bottom-right"]
	var samples := [0.0, 0.25, 0.5, 0.75, 1.0]

	for row in directions.size():
		for column in samples.size():
			var rig := RIG_SCENE.instantiate()
			rig.position = Vector2(80.0 + column * 135.0, 95.0 + row * 115.0)
			rig.scale = Vector2(0.72, 0.72)
			viewport.add_child(rig)
			await process_frame
			rig.play_roll(directions[row], samples[column])

			var label := Label.new()
			label.text = labels[row] if column == 0 else str(samples[column])
			label.position = rig.position + Vector2(-42.0, 38.0)
			label.add_theme_color_override("font_color", Color.BLACK)
			viewport.add_child(label)

	await process_frame
	await process_frame
	if DisplayServer.get_name() == "headless":
		print("Rig preview rendering skipped: headless dummy renderer cannot capture viewport images.")
		quit()
		return
	var viewport_texture := viewport.get_texture()
	if viewport_texture == null:
		print("Rig preview rendering skipped: no viewport texture is available in this renderer.")
		quit()
		return
	var image := viewport_texture.get_image()
	if image == null:
		print("Rig preview rendering skipped: no viewport image is available in this renderer.")
		quit()
		return
	var error := image.save_png(OUT_PATH)
	if error != OK:
		push_error("Could not write rig roll preview: %s" % error)
	else:
		print(ProjectSettings.globalize_path(OUT_PATH))
	quit()
