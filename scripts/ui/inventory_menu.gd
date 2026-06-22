class_name InventoryMenu
extends CanvasLayer

@export var inventory_path: NodePath = ^"../Player/Inventory"
@export var stats_path: NodePath = ^"../Player/Stats"

var _inventory: PlayerInventory
var _stats: PlayerStats
var _root: Control
var _item_grid: GridContainer
var _empty_label: Label
var _detail_icon: TextureRect
var _detail_name: Label
var _detail_type: Label
var _detail_description: Label
var _detail_stats: Label
var _current_stats: Label
var _equip_button: Button
var _filter_buttons: Dictionary = {}
var _active_filter_key := "all"
var _active_item_type_filter := -1
var _active_gear_subtype_filter := -1
var _selected_item: ItemData


func _ready() -> void:
	_inventory = get_node_or_null(inventory_path) as PlayerInventory
	_stats = get_node_or_null(stats_path) as PlayerStats
	_build_ui()

	if _inventory != null:
		_inventory.inventory_changed.connect(_rebuild_item_grid)
		_inventory.equipment_changed.connect(_refresh_detail)
	else:
		push_warning("InventoryMenu could not find PlayerInventory at %s." % inventory_path)

	if _stats != null:
		_stats.stats_changed.connect(_refresh_current_stats)
	else:
		push_warning("InventoryMenu could not find PlayerStats at %s." % stats_path)

	_rebuild_item_grid()
	_refresh_current_stats()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory_toggle"):
		_set_menu_open(not _root.visible)
		get_viewport().set_input_as_handled()
	elif _root.visible and event.is_action_pressed("ui_cancel"):
		_set_menu_open(false)
		get_viewport().set_input_as_handled()


func _build_ui() -> void:
	_root = Control.new()
	_root.name = "InventoryRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.visible = false
	add_child(_root)

	var shade := ColorRect.new()
	shade.name = "DimBackground"
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.03, 0.025, 0.02, 0.78)
	_root.add_child(shade)

	var outer_margin := MarginContainer.new()
	outer_margin.name = "OuterMargin"
	outer_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	outer_margin.add_theme_constant_override("margin_left", 54)
	outer_margin.add_theme_constant_override("margin_top", 48)
	outer_margin.add_theme_constant_override("margin_right", 54)
	outer_margin.add_theme_constant_override("margin_bottom", 48)
	_root.add_child(outer_margin)

	var panel := PanelContainer.new()
	panel.name = "InventoryPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer_margin.add_child(panel)

	var panel_margin := MarginContainer.new()
	panel_margin.add_theme_constant_override("margin_left", 18)
	panel_margin.add_theme_constant_override("margin_top", 14)
	panel_margin.add_theme_constant_override("margin_right", 18)
	panel_margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(panel_margin)

	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 12)
	panel_margin.add_child(layout)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	layout.add_child(header)

	var title := Label.new()
	title.text = "Inventory"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.33, 0.20, 0.10, 1.0))
	header.add_child(title)

	var close_button := Button.new()
	close_button.text = "Close"
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(_set_menu_open.bind(false))
	header.add_child(close_button)

	var filters := HBoxContainer.new()
	filters.name = "Filters"
	filters.add_theme_constant_override("separation", 8)
	layout.add_child(filters)

	var filter_definitions := [
		["All", "all", -1, -1],
		["Weapons", "weapons", ItemData.ItemType.WEAPON, -1],
		["Armour", "armour", ItemData.ItemType.ARMOUR, -1],
		["Gear", "gear", ItemData.ItemType.GEAR, -1],
		["Ammo Pouches", "ammo_pouches", ItemData.ItemType.GEAR, ItemData.GearSubtype.AMMO_POUCH],
		["Trinkets", "trinkets", ItemData.ItemType.GEAR, ItemData.GearSubtype.TRINKET],
	]

	for definition in filter_definitions:
		var filter_name := definition[0] as String
		var filter_key := definition[1] as String
		var item_type_filter := definition[2] as int
		var gear_subtype_filter := definition[3] as int
		var button := Button.new()
		button.text = filter_name
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_set_filter.bind(filter_key, item_type_filter, gear_subtype_filter))
		_filter_buttons[filter_key] = button
		filters.add_child(button)

	var body := HBoxContainer.new()
	body.name = "InventoryBody"
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	layout.add_child(body)

	var list_panel := PanelContainer.new()
	list_panel.custom_minimum_size = Vector2(460.0, 0.0)
	list_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(list_panel)

	var list_margin := MarginContainer.new()
	list_margin.add_theme_constant_override("margin_left", 10)
	list_margin.add_theme_constant_override("margin_top", 10)
	list_margin.add_theme_constant_override("margin_right", 10)
	list_margin.add_theme_constant_override("margin_bottom", 10)
	list_panel.add_child(list_margin)

	var scroll := ScrollContainer.new()
	scroll.name = "ItemScroll"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_margin.add_child(scroll)

	_item_grid = GridContainer.new()
	_item_grid.name = "ItemGrid"
	_item_grid.columns = 2
	_item_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_item_grid.add_theme_constant_override("h_separation", 8)
	_item_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_item_grid)

	_empty_label = Label.new()
	_empty_label.text = "No items in this filter."
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_empty_label.visible = false
	list_margin.add_child(_empty_label)

	var detail_panel := PanelContainer.new()
	detail_panel.custom_minimum_size = Vector2(310.0, 0.0)
	detail_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(detail_panel)

	var detail_margin := MarginContainer.new()
	detail_margin.add_theme_constant_override("margin_left", 16)
	detail_margin.add_theme_constant_override("margin_top", 14)
	detail_margin.add_theme_constant_override("margin_right", 16)
	detail_margin.add_theme_constant_override("margin_bottom", 14)
	detail_panel.add_child(detail_margin)

	var detail := VBoxContainer.new()
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.add_theme_constant_override("separation", 10)
	detail_margin.add_child(detail)

	_detail_icon = TextureRect.new()
	_detail_icon.custom_minimum_size = Vector2(126.0, 126.0)
	_detail_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	detail.add_child(_detail_icon)

	_equip_button = Button.new()
	_equip_button.text = "Equip"
	_equip_button.focus_mode = Control.FOCUS_NONE
	_equip_button.pressed.connect(_equip_selected_item)
	detail.add_child(_equip_button)

	_detail_name = Label.new()
	_detail_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_name.add_theme_font_size_override("font_size", 22)
	_detail_name.add_theme_color_override("font_color", Color(0.26, 0.16, 0.08, 1.0))
	detail.add_child(_detail_name)

	_detail_type = Label.new()
	_detail_type.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_type.add_theme_color_override("font_color", Color(0.46, 0.37, 0.26, 1.0))
	detail.add_child(_detail_type)

	var separator := HSeparator.new()
	detail.add_child(separator)

	_detail_description = Label.new()
	_detail_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_description.add_theme_color_override("font_color", Color(0.25, 0.20, 0.16, 1.0))
	detail.add_child(_detail_description)

	_detail_stats = Label.new()
	_detail_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_stats.add_theme_color_override("font_color", Color(0.18, 0.26, 0.18, 1.0))
	detail.add_child(_detail_stats)

	_current_stats = Label.new()
	_current_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_current_stats.add_theme_color_override("font_color", Color(0.20, 0.18, 0.25, 1.0))
	detail.add_child(_current_stats)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.add_child(spacer)

	_refresh_filter_buttons()


func _set_menu_open(is_open: bool) -> void:
	_root.visible = is_open


func _set_filter(filter_key: String, item_type_filter: int, gear_subtype_filter: int) -> void:
	_active_filter_key = filter_key
	_active_item_type_filter = item_type_filter
	_active_gear_subtype_filter = gear_subtype_filter
	_refresh_filter_buttons()
	_rebuild_item_grid()


func _refresh_filter_buttons() -> void:
	for filter_value in _filter_buttons:
		var button := _filter_buttons[filter_value] as Button
		button.button_pressed = filter_value == _active_filter_key


func _rebuild_item_grid() -> void:
	if _item_grid == null:
		return

	for child in _item_grid.get_children():
		child.queue_free()

	if _inventory == null:
		_empty_label.visible = true
		_refresh_detail()
		return

	var items := _inventory.get_items(_active_item_type_filter, _active_gear_subtype_filter)
	_empty_label.visible = items.is_empty()

	if items.is_empty():
		_selected_item = null
		_refresh_detail()
		return

	if _selected_item == null or not items.has(_selected_item):
		_selected_item = items[0]

	for item in items:
		_item_grid.add_child(_make_item_button(item))

	_refresh_detail()


func _make_item_button(item: ItemData) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(208.0, 76.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_NONE
	button.icon = item.icon
	button.text = "%s\n%s%s" % [
		item.display_name,
		_get_item_type_label(item),
		"  EQUIPPED" if _inventory.is_equipped(item) else "",
	]
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.pressed.connect(_select_item.bind(item))
	return button


func _select_item(item: ItemData) -> void:
	_selected_item = item
	_refresh_detail()


func _refresh_detail() -> void:
	if _detail_name == null:
		return

	if _selected_item == null:
		_detail_icon.texture = null
		_detail_name.text = "No Item Selected"
		_detail_type.text = ""
		_detail_description.text = ""
		_detail_stats.text = ""
		_equip_button.disabled = true
		_equip_button.text = "Equip"
		return

	_detail_icon.texture = _selected_item.icon
	_detail_name.text = _selected_item.display_name
	_detail_type.text = _get_item_type_label(_selected_item)
	_detail_description.text = _selected_item.description
	_detail_stats.text = "Stats:\n" + "\n".join(_selected_item.get_stat_lines())

	var equipped := _inventory != null and _inventory.is_equipped(_selected_item)
	_equip_button.disabled = equipped
	_equip_button.text = "Equipped" if equipped else "Equip"
	_refresh_current_stats()


func _refresh_current_stats() -> void:
	if _current_stats == null:
		return

	if _stats == null:
		_current_stats.text = ""
		return

	_current_stats.text = (
		"Current:\n"
		+ "Damage %d\n"
		+ "Health %d / %d\n"
		+ "Armour %d / %d\n"
		+ "Stamina %d / %d\n"
		+ "Ammo %d\n"
		+ "Reload Speed %s\n"
		+ "Fire Rate %s\n"
		+ "Crit Chance %s\n"
		+ "Crit Damage %s\n"
		+ "Move Speed %s\n"
		+ "Roll Speed %s\n"
		+ "Piercing %s\n"
		+ "Armour Piercing %s"
	) % [
		_stats.damage,
		_stats.current_health,
		_stats.max_health,
		_stats.current_armour,
		_stats.max_armour,
		_stats.current_stamina,
		_stats.max_stamina,
		_stats.ammo_capacity,
		_format_multiplier(_stats.reload_speed),
		_format_multiplier(_stats.fire_rate),
		_format_percent(_stats.crit_chance),
		_format_multiplier(_stats.crit_damage),
		_format_multiplier(_stats.move_speed),
		_format_multiplier(_stats.roll_speed),
		_format_percent(_stats.piercing_chance),
		_format_percent(_stats.armour_piercing),
	]


func _equip_selected_item() -> void:
	if _inventory == null or _selected_item == null:
		return

	_inventory.equip_item(_selected_item.item_id)
	_rebuild_item_grid()


func _get_item_type_label(item: ItemData) -> String:
	var category := item.get_type_name()
	if item.item_type == ItemData.ItemType.GEAR:
		category = "Gear / %s" % item.get_gear_subtype_name()

	return "%s - %s" % [category, item.get_combat_class_name()]


func _format_percent(value: float) -> String:
	return "%d%%" % roundi(value * 100.0)


func _format_multiplier(value: float) -> String:
	return "%.2fx" % value
