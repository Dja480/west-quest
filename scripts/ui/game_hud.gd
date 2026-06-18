class_name GameHud
extends CanvasLayer

@export var stats_path: NodePath = ^"../Player/Stats"

var _stats: PlayerStats
var _health_bar: SlantedBar
var _armour_bar: SlantedBar
var _stamina_bar: SlantedBar
var _money_label: Label


func _ready() -> void:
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


func _refresh_stats() -> void:
	_health_bar.set_values(_stats.current_health, _stats.max_health)
	_armour_bar.set_values(_stats.current_armour, _stats.max_armour)
	_stamina_bar.set_values(_stats.current_stamina, _stats.max_stamina)


func _refresh_money(new_money: int) -> void:
	_money_label.text = "$%d" % new_money
