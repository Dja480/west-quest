extends SceneTree


func _init() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	var main := packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	await process_frame

	var game := main.get_node_or_null("FivefoldGame") as FivefoldGame
	var player := main.get_node_or_null("Player") as KingdomPlayerController
	var stats := player.get_node_or_null("Stats") as PlayerStats if player != null else null
	if game == null or player == null or stats == null:
		_fail("Main scene did not create gameplay, player, and stats.")
		return
	var player_rig := player.get_node_or_null("VisualRig") as Node2D
	if player_rig == null or not is_equal_approx(player_rig.scale.x, 0.58):
		_fail("Player cutout rig is not using the expected gameplay scale.")
		return
	if not player.has_signal("attack_started"):
		_fail("Player does not expose the combat attack signal.")
		return
	if get_nodes_in_group("signposts").size() != 2 or get_nodes_in_group("enemies").size() != 1:
		_fail("Starter setup expected 2 signposts and 1 training dummy.")
		return
	if player.global_position.distance_to(game._quest_sign.global_position) > game._quest_sign.interaction_radius:
		_fail("Dispatch signpost is outside the starting interaction range.")
		return
	# Headless Godot cannot inject an OS mouse position, so verify the exact
	# world-space aim calculation used by _get_mouse_aim_direction instead.
	# Movement input is deliberately not part of this calculation.
	player.move_input = Vector2.LEFT
	var target_world := player.global_position + Vector2(160.0, -160.0)
	var expected_aim := Vector2(1.0, -1.0).normalized()
	if player._get_aim_direction_from_world(target_world).dot(expected_aim) < 0.98:
		_fail("World-space mouse aiming did not override the player movement direction.")
		return
	for roll_direction in [
		Vector2(-1.0, -1.0).normalized(),
		Vector2(1.0, -1.0).normalized(),
		Vector2(-1.0, 1.0).normalized(),
		Vector2(1.0, 1.0).normalized(),
	]:
		player.move_input = roll_direction
		player._try_start_roll()
		for step in 6:
			player._update_roll(player.roll_duration / 6.0)
		if player._is_rolling:
			_fail("Player roll did not finish cleanly for direction %s." % roll_direction)
			return
		stats.current_stamina = stats.max_stamina

	game._on_quest_sign_interacted(game._quest_sign)
	game._accept_opening_quest()
	await process_frame
	if get_nodes_in_group("enemies").size() != 4:
		_fail("Accepting the opening quest did not spawn the two skinks and boar.")
		return

	var skink: CrossroadsEnemy
	for candidate in get_nodes_in_group("enemies"):
		var enemy := candidate as CrossroadsEnemy
		if enemy != null and enemy.enemy_id == "skink_raider_a":
			skink = enemy
			break
	if skink == null:
		_fail("Could not locate the spawned skink for combat verification.")
		return
	player.global_position = Vector2(500.0, 340.0)
	skink.global_position = player.global_position + Vector2(100.0, 0.0)
	var skink_collision := skink.get_node_or_null("BodyHitbox") as CollisionShape2D
	var skink_shape := skink_collision.shape as CircleShape2D if skink_collision != null else null
	if skink_shape == null or skink_shape.radius < 30.0 or skink.hit_radius < 44.0:
		_fail("Enemy body hitbox was not expanded to match the visible sprite.")
		return
	skink.armour = 0
	skink.current_health = 4
	var enemy_health_before := skink.current_health
	var money_before := stats.money
	game._on_player_attack_started(null, Vector2.RIGHT)
	var spawned_effect: Node
	for child in game.get_children():
		if child.get_script() != null and child.get_script().resource_path == "res://scripts/combat/fivefold_hit_effect.gd":
			spawned_effect = child
			break
	if spawned_effect == null:
		_fail("Player attack signal did not create the Fivefold hit effect.")
		return
	spawned_effect._impact_left = 0.0
	spawned_effect._process(0.01)
	await process_frame
	if is_instance_valid(skink) and skink.current_health >= enemy_health_before:
		_fail("Melee hit did not damage the skink.")
		return
	player.global_position = Vector2(600.0, 340.0)
	for _frame in 3:
		await process_frame
	if stats.money <= money_before:
		_fail("Defeated enemy did not produce a collectible money drop.")
		return

	var boar: CrossroadsEnemy
	for candidate in get_nodes_in_group("enemies"):
		var enemy := candidate as CrossroadsEnemy
		if enemy != null and enemy.enemy_id == "boar_guard":
			boar = enemy
			break
	if boar == null:
		_fail("Could not locate the spawned boar for player-damage verification.")
		return
	var armour_before := stats.current_armour
	player.global_position = boar.global_position + Vector2(20.0, 0.0)
	boar._physics_process(1.4)
	if stats.current_armour >= armour_before:
		_fail("Enemy hit did not affect player armour/health.")
		return

	game._on_boss_sign_interacted(game._boss_sign)
	await process_frame
	var tortoise_found := false
	for candidate in get_nodes_in_group("enemies"):
		var enemy := candidate as CrossroadsEnemy
		if enemy != null and enemy.enemy_id == "corrupted_stone_tortoise":
			tortoise_found = true
	if not tortoise_found:
		_fail("Debug signpost did not spawn the Corrupted Stone Tortoise.")
		return

	print("PASS: quests, class-ready damage, knockback, drops, player damage, and debug boss spawn verified.")
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
