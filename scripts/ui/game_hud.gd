class_name GameHud
extends CanvasLayer

signal quest_offer_accepted
signal quest_offer_declined

@export var stats_path: NodePath = ^"../Player/Stats"

var _stats: PlayerStats
var _health_bar: SlantedBar
var _armour_bar: SlantedBar
var _stamina_bar: SlantedBar
var _money_label: Label
var _interaction_label: Label
var _objective_label: Label
var _quest_panel: PanelContainer
var _quest_title: Label
var _quest_description: Label
var _quest_accept_button: Button


func _ready() -> void:
	add_to_group("hud")
	_stats = get_node_or_null(stats_path) as PlayerStats
	_build_ui()

	if _stats == null:
		push_warning("GameHud could not find PlayerStats at %s." % stats_path)
		return

	_stats.stats_changed.connect(_refresh_stats)
	_stats.money_changed.connect(_refresh_money)
	_refresh_stats()
	_refresh_money(_stats.money)


func _build_ui() -> void:
	var root := Control.new()
	root.name = "HudRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var bars := Control.new()
	bars.name = "TopLeftBars"
	bars.position = Vector2(24.0, 22.0)
	bars.size = Vector2(300.0, 76.0)
	root.add_child(bars)

	_armour_bar = SlantedBar.new()
	_armour_bar.name = "ArmourBar"
	_armour_bar.position = Vector2(0.0, 0.0)
	_armour_bar.size = Vector2(280.0, 9.0)
	_armour_bar.edge_slant_width = 0.0
	_armour_bar.fill_color = Color(0.73, 0.78, 0.86, 1.0)
	_armour_bar.background_color = Color(0.08, 0.09, 0.11, 0.88)
	_armour_bar.border_color = Color(0.02, 0.02, 0.025, 1.0)
	bars.add_child(_armour_bar)

	_health_bar = SlantedBar.new()
	_health_bar.name = "HealthBar"
	_health_bar.position = Vector2(0.0, 10.0)
	_health_bar.size = Vector2(280.0, 34.0)
	_health_bar.edge_slant_width = 36.0
	_health_bar.fill_color = Color(0.94, 0.15, 0.13, 1.0)
	_health_bar.background_color = Color(0.16, 0.04, 0.035, 0.90)
	_health_bar.border_color = Color(0.07, 0.025, 0.02, 1.0)
	bars.add_child(_health_bar)

	_stamina_bar = SlantedBar.new()
	_stamina_bar.name = "StaminaBar"
	_stamina_bar.position = Vector2(0.0, 48.0)
	_stamina_bar.size = Vector2(280.0, 14.0)
	_stamina_bar.edge_slant_width = 0.0
	_stamina_bar.fill_color = Color(0.14, 0.43, 0.95, 1.0)
	_stamina_bar.background_color = Color(0.035, 0.08, 0.16, 0.90)
	_stamina_bar.border_color = Color(0.015, 0.03, 0.08, 1.0)
	bars.add_child(_stamina_bar)

	_money_label = Label.new()
	_money_label.name = "MoneyLabel"
	_money_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_money_label.offset_left = -240.0
	_money_label.offset_top = 18.0
	_money_label.offset_right = -24.0
	_money_label.offset_bottom = 58.0
	_money_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_money_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_money_label.add_theme_color_override("font_color", Color(1.0, 0.77, 0.18, 1.0))
	_money_label.add_theme_color_override("font_shadow_color", Color(0.14, 0.08, 0.0, 0.85))
	_money_label.add_theme_constant_override("shadow_offset_x", 2)
	_money_label.add_theme_constant_override("shadow_offset_y", 2)
	_money_label.add_theme_font_size_override("font_size", 28)
	root.add_child(_money_label)

	_objective_label = Label.new()
	_objective_label.name = "ObjectiveLabel"
	_objective_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_objective_label.offset_left = 330.0
	_objective_label.offset_top = 18.0
	_objective_label.offset_right = -330.0
	_objective_label.offset_bottom = 60.0
	_objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objective_label.add_theme_font_size_override("font_size", 18)
	_objective_label.add_theme_color_override("font_color", Color("fff1b6"))
	_objective_label.add_theme_color_override("font_shadow_color", Color(0.08, 0.06, 0.03, 0.95))
	_objective_label.add_theme_constant_override("shadow_offset_x", 2)
	_objective_label.add_theme_constant_override("shadow_offset_y", 2)
	_objective_label.text = "Objective: Find the Crossroads Dispatch signpost."
	root.add_child(_objective_label)

	_interaction_label = Label.new()
	_interaction_label.name = "InteractionPrompt"
	_interaction_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_interaction_label.offset_left = -210.0
	_interaction_label.offset_top = -112.0
	_interaction_label.offset_right = 210.0
	_interaction_label.offset_bottom = -70.0
	_interaction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interaction_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_interaction_label.add_theme_font_size_override("font_size", 20)
	_interaction_label.add_theme_color_override("font_color", Color("fff4cb"))
	_interaction_label.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.03, 0.96))
	_interaction_label.add_theme_constant_override("outline_size", 6)
	_interaction_label.visible = false
	root.add_child(_interaction_label)

	_quest_panel = PanelContainer.new()
	_quest_panel.name = "QuestOfferPanel"
	_quest_panel.set_anchors_preset(Control.PRESET_CENTER)
	_quest_panel.offset_left = -245.0
	_quest_panel.offset_top = -145.0
	_quest_panel.offset_right = 245.0
	_quest_panel.offset_bottom = 145.0
	_quest_panel.visible = false
	root.add_child(_quest_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 20)
	_quest_panel.add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	margin.add_child(layout)
	_quest_title = Label.new()
	_quest_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quest_title.add_theme_font_size_override("font_size", 26)
	_quest_title.add_theme_color_override("font_color", Color("e9bd57"))
	layout.add_child(_quest_title)
	_quest_description = Label.new()
	_quest_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_description.custom_minimum_size = Vector2(420.0, 110.0)
	_quest_description.add_theme_font_size_override("font_size", 17)
	layout.add_child(_quest_description)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 14)
	layout.add_child(buttons)
	_quest_accept_button = Button.new()
	_quest_accept_button.name = "AcceptQuest"
	_quest_accept_button.text = "Accept Quest [E]"
	_quest_accept_button.pressed.connect(_accept_quest_offer)
	buttons.add_child(_quest_accept_button)
	var decline_button := Button.new()
	decline_button.name = "DeclineQuest"
	decline_button.text = "Not Yet"
	decline_button.pressed.connect(_decline_quest_offer)
	buttons.add_child(decline_button)


func _refresh_stats() -> void:
	_health_bar.set_values(_stats.current_health, _stats.max_health)
	_armour_bar.set_values(_stats.current_armour, _stats.max_armour)
	_stamina_bar.set_values(_stats.current_stamina, _stats.max_stamina)


func _refresh_money(new_money: int) -> void:
	_money_label.text = "$%d" % new_money


func _input(event: InputEvent) -> void:
	if not _quest_panel.visible:
		return
	var accepts_with_key := false
	if event is InputEventKey:
		var key_event := event as InputEventKey
		accepts_with_key = key_event.pressed and not key_event.echo and (key_event.keycode == KEY_E or key_event.physical_keycode == KEY_E)
	if (InputMap.has_action("interact") and event.is_action_pressed("interact")) or (not InputMap.has_action("interact") and accepts_with_key):
		_accept_quest_offer()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		_decline_quest_offer()
		get_viewport().set_input_as_handled()


func set_interaction_prompt(prompt_text: String) -> void:
	if _interaction_label == null:
		return
	_interaction_label.text = prompt_text
	_interaction_label.visible = not prompt_text.is_empty() and not _quest_panel.visible


func set_objective(objective_text: String) -> void:
	if _objective_label != null:
		_objective_label.text = "Objective: " + objective_text


func show_quest_offer(title: String, description: String) -> void:
	_quest_title.text = title
	_quest_description.text = description
	_quest_panel.visible = true
	set_interaction_prompt("")


func _accept_quest_offer() -> void:
	if not _quest_panel.visible:
		return
	_quest_panel.visible = false
	quest_offer_accepted.emit()


func _decline_quest_offer() -> void:
	if not _quest_panel.visible:
		return
	_quest_panel.visible = false
	quest_offer_declined.emit()
