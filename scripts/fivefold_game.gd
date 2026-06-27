class_name FivefoldGame
extends Node2D

enum QuestState { UNSTARTED, OFFERED, ACTIVE, COMPLETE }

const SKINK_ATLAS := preload("res://assets/generated/desert_skink_raider_walk_fallback.png")
const BOAR_ATLAS := preload("res://assets/generated/armoured_boar_guard_walk_fallback.png")
const TORTOISE_ATLAS := preload("res://assets/generated/corrupted_stone_tortoise_walk_fallback.png")
const HIT_EFFECT_SCRIPT := preload("res://scripts/combat/fivefold_hit_effect.gd")

@onready var _main := get_parent() as Node2D
@onready var _player := _main.get_node_or_null("Player") as KingdomPlayerController
@onready var _hud := _main.get_node_or_null("GameHud") as GameHud

var _quest_state := QuestState.UNSTARTED
var _quest_sign: InteractionSignpost
var _boss_sign: InteractionSignpost
var _quest_arrow: QuestArrow
var _ruin_target: Node2D
var _quest_enemy_count := 0
var _boss_spawned := false
var _light_combo_step := 0
var _light_combo_time := 0.0


func _ready() -> void:
	if _player == null or _hud == null:
		push_error("FivefoldGame needs Player and GameHud under Main.")
		return
	# Keep interactions and enemy targeting independent of an editor's stale
	# script cache; the live player is always the one gameplay should target.
	_player.global_position = Vector2(1024, 768)
	_player.add_to_group("player")
	_player.z_index = 2
	_create_quest_markers()
	_spawn_training_dummy()
	_player.attack_started.connect(_on_player_attack_started)
	_hud.quest_offer_accepted.connect(_accept_opening_quest)
	_hud.quest_offer_declined.connect(_decline_opening_quest)
	_hud.set_objective("Find the Crossroads Dispatch signpost.")


func _process(_delta: float) -> void:
	_light_combo_time = maxf(_light_combo_time - _delta, 0.0)
	_update_interaction_prompt()


func _on_player_attack_started(weapon: ItemData, direction: Vector2) -> void:
	var effect := HIT_EFFECT_SCRIPT.new()
	var stats := _player.get_node_or_null("Stats") as PlayerStats
	var style := weapon.attack_style if weapon != null else ItemData.AttackStyle.LIGHT_MELEE
	effect.attack_style = style
	effect.effect_kind = HIT_EFFECT_SCRIPT.EffectKind.PROJECTILE if style in [ItemData.AttackStyle.MAGIC_BOLT, ItemData.AttackStyle.ARROW, ItemData.AttackStyle.POWDER_SHOT] else HIT_EFFECT_SCRIPT.EffectKind.MELEE
	effect.direction = direction.normalized()
	effect.tint = weapon.attack_color if weapon != null else Color("f4c06c")
	effect.damage = stats.damage if stats != null else 5
	effect.reach = weapon.attack_reach if weapon != null else 72.0
	effect.projectile_speed = weapon.projectile_speed if weapon != null else 600.0
	effect.knockback_strength = 165.0
	match style:
		ItemData.AttackStyle.MAGIC_BOLT:
			effect.remaining_hits = 3
		ItemData.AttackStyle.LIGHT_MELEE:
			_light_combo_step = (_light_combo_step + 1) % 3 if _light_combo_time > 0.0 else 0
			_light_combo_time = 0.62
			effect.damage = roundi(effect.damage * [1.0, 1.16, 1.34][_light_combo_step])
			effect.knockback_strength = 145.0 + _light_combo_step * 28.0
		ItemData.AttackStyle.HEAVY_MELEE:
			effect.reach += 12.0
			effect.armour_break = 10
			effect.knockback_strength = 325.0
		ItemData.AttackStyle.POWDER_SHOT:
			effect.splash_radius = 52.0
			effect.knockback_strength = 360.0
	effect.global_position = _player.global_position + effect.direction * 38.0
	add_child(effect)


func _create_quest_markers() -> void:
	_quest_sign = _make_signpost(
		Vector2(1056, 800),
		"Dispatch",
		"[E] Read Dispatch",
	)
	_quest_sign.interacted.connect(_on_quest_sign_interacted)

	_boss_sign = _make_signpost(
		Vector2(2400, 864),
		"Ruin Seal",
		"[E] Break Ruin Seal (debug boss)",
	)
	_boss_sign.interacted.connect(_on_boss_sign_interacted)

	_ruin_target = Node2D.new()
	_ruin_target.name = "WhisperingRuinTarget"
	_ruin_target.position = Vector2(2480, 800)
	add_child(_ruin_target)

	_quest_arrow = QuestArrow.new()
	_quest_arrow.target = _quest_sign
	_quest_arrow.z_index = 6
	add_child(_quest_arrow)


func _make_signpost(world_position: Vector2, title: String, prompt: String) -> InteractionSignpost:
	var signpost := InteractionSignpost.new()
	signpost.position = world_position
	signpost.sign_title = title
	signpost.prompt_text = prompt
	signpost.z_index = 1
	add_child(signpost)
	return signpost


func _spawn_training_dummy() -> void:
	var dummy := CrossroadsEnemy.new()
	dummy.enemy_id = "training_dummy"
	dummy.display_name = "Training Dummy"
	dummy.max_health = 9999
	dummy.armour = 0
	dummy.loot_value = 0
	dummy.is_training_dummy = true
	dummy.position = Vector2(1184, 720)
	add_child(dummy)


func _on_quest_sign_interacted(_signpost: InteractionSignpost) -> void:
	if _quest_state == QuestState.UNSTARTED:
		_quest_state = QuestState.OFFERED
		_hud.show_quest_offer(
			"The Broken Seal",
			"Shellbound Courier, your sealed message was meant for Fivefold Crossroads. Raiders struck the caravan and fled east toward the Whispering Ruin. Clear the way, recover the caravan supplies, and learn who wants the kingdoms at war.",
		)
	elif _quest_state == QuestState.COMPLETE:
		_hud.set_objective("The Crossroads is safe for now. Spend your coin and experiment with class gear in Inventory.")


func _accept_opening_quest() -> void:
	if _quest_state != QuestState.OFFERED:
		return
	_quest_state = QuestState.ACTIVE
	_quest_sign.is_active = false
	_quest_arrow.target = _ruin_target
	_hud.set_objective("Clear raiders at Whispering Ruin.")
	_quest_enemy_count = 3
	_spawn_enemy("skink_raider_a", Vector2(2190, 730), SKINK_ATLAS, Vector2i(128, 128), 28, 1, 108.0, 7, 6)
	_spawn_enemy("skink_raider_b", Vector2(2270, 870), SKINK_ATLAS, Vector2i(128, 128), 28, 1, 108.0, 7, 6)
	_spawn_enemy("boar_guard", Vector2(2390, 800), BOAR_ATLAS, Vector2i(128, 128), 70, 6, 58.0, 12, 13)


func _decline_opening_quest() -> void:
	if _quest_state == QuestState.OFFERED:
		_quest_state = QuestState.UNSTARTED
		_hud.set_objective("Read the Crossroads Dispatch when you are ready.")


func _on_boss_sign_interacted(_signpost: InteractionSignpost) -> void:
	if _boss_spawned:
		_hud.set_objective("The corrupted stone tortoise is already awake in the ruin.")
		return
	_boss_spawned = true
	_boss_sign.is_active = false
	var boss := _spawn_enemy("corrupted_stone_tortoise", Vector2(2544, 960), TORTOISE_ATLAS, Vector2i(160, 160), 260, 12, 40.0, 19, 45, true)
	_quest_arrow.target = boss
	_hud.set_objective("Debug boss spawned: defeat the Corrupted Stone Tortoise.")


func _spawn_enemy(
	id: String,
	world_position: Vector2,
	atlas: Texture2D,
	cell_size: Vector2i,
	health: int,
	armour: int,
	speed: float,
	damage: int,
	loot: int,
	is_boss: bool = false,
) -> CrossroadsEnemy:
	var enemy := CrossroadsEnemy.new()
	enemy.enemy_id = id
	enemy.display_name = id.replace("_", " ").capitalize()
	enemy.position = world_position
	enemy.sprite_sheet = atlas
	enemy.frame_size = cell_size
	enemy.max_health = health
	enemy.armour = armour
	enemy.move_speed = speed
	enemy.contact_damage = damage
	enemy.loot_value = loot
	enemy.is_debug_boss = is_boss
	match id:
		"boar_guard":
			enemy.body_radius = 36.0
			enemy.hit_radius = 54.0
			enemy.hit_target_offset = Vector2(0.0, -32.0)
		"corrupted_stone_tortoise":
			enemy.body_radius = 48.0
			enemy.hit_radius = 74.0
			enemy.hit_target_offset = Vector2(0.0, -42.0)
		_:
			enemy.body_radius = 30.0
			enemy.hit_radius = 44.0
			enemy.hit_target_offset = Vector2(0.0, -28.0)
	if is_boss:
		enemy.sprite_scale = Vector2(0.82, 0.82)
	add_child(enemy)
	enemy.defeated.connect(_on_enemy_defeated)
	return enemy


func _on_enemy_defeated(enemy: CrossroadsEnemy) -> void:
	if _quest_state == QuestState.ACTIVE and enemy.enemy_id in ["skink_raider_a", "skink_raider_b", "boar_guard"]:
		_quest_enemy_count -= 1
		if _quest_enemy_count <= 0:
			_complete_opening_quest()
	elif enemy.enemy_id == "corrupted_stone_tortoise":
		var stats := _player.get_node_or_null("Stats") as PlayerStats
		if stats != null:
			stats.add_money(75)
		_hud.set_objective("Debug boss defeated. The eastern route is open.")


func _complete_opening_quest() -> void:
	_quest_state = QuestState.COMPLETE
	_quest_arrow.target = _quest_sign
	_quest_sign.is_active = true
	_quest_sign.prompt_text = "[E] Report to Dispatch"
	var stats := _player.get_node_or_null("Stats") as PlayerStats
	if stats != null:
		stats.add_money(35)
	CombatText.spawn(self, _player.global_position + Vector2(0.0, -62.0), "Quest Complete! +$35", Color("ffe18b"))
	_hud.set_objective("Return to the Dispatch signpost for your next assignment.")


func _update_interaction_prompt() -> void:
	if _hud == null or _player == null:
		return
	var closest: InteractionSignpost
	var closest_distance := INF
	for signpost in [_quest_sign, _boss_sign]:
		if signpost == null or not signpost.is_active:
			continue
		var distance := _player.global_position.distance_to(signpost.global_position)
		if distance <= signpost.interaction_radius and distance < closest_distance:
			closest = signpost
			closest_distance = distance
	_hud.set_interaction_prompt(closest.prompt_text if closest != null else "")
