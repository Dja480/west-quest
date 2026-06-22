class_name PlayerInventory
extends Node

signal inventory_changed
signal equipment_changed

@export var starter_items: Array[ItemData] = []
@export var starter_item_paths: PackedStringArray = []
@export var gear_slot_count: int = 2
@export var trinket_slot_count: int = 1

var _items_by_id: Dictionary = {}
var _equipped_weapon: ItemData
var _equipped_armour: ItemData
var _equipped_gear: Array[ItemData] = []
var _equipped_trinkets: Array[ItemData] = []

@onready var _stats := get_parent().get_node_or_null("Stats") as PlayerStats


func _ready() -> void:
	for item_path in starter_item_paths:
		var loaded_item := load(item_path) as ItemData
		if loaded_item != null:
			collect_item(loaded_item)
	for item in starter_items:
		collect_item(item)

	_apply_equipment_stats()


func collect_item(item: ItemData) -> bool:
	if item == null or String(item.item_id).is_empty():
		return false

	var id := String(item.item_id)
	if _items_by_id.has(id):
		return false

	_items_by_id[id] = item

	_auto_equip_if_slot_is_empty(item)

	_apply_equipment_stats()
	inventory_changed.emit()
	equipment_changed.emit()
	return true


func equip_item(item_id: StringName) -> bool:
	var id := String(item_id)
	if not _items_by_id.has(id):
		return false

	var item := _items_by_id[id] as ItemData
	_equip_item_in_slot(item)
	_apply_equipment_stats()
	inventory_changed.emit()
	equipment_changed.emit()
	return true


func get_items(item_type_filter: int = -1, gear_subtype_filter: int = -1) -> Array[ItemData]:
	var items: Array[ItemData] = []

	for item in _items_by_id.values():
		var item_data := item as ItemData
		if item_data == null:
			continue
		if item_type_filter != -1 and item_data.item_type != item_type_filter:
			continue
		if gear_subtype_filter != -1 and item_data.gear_subtype != gear_subtype_filter:
			continue

		items.append(item_data)

	items.sort_custom(func(a: ItemData, b: ItemData) -> bool: return a.display_name < b.display_name)
	return items


func get_equipped_items() -> Array[ItemData]:
	var equipped_items: Array[ItemData] = []

	if _equipped_weapon != null:
		equipped_items.append(_equipped_weapon)
	if _equipped_armour != null:
		equipped_items.append(_equipped_armour)

	for item in _equipped_gear:
		equipped_items.append(item)
	for item in _equipped_trinkets:
		equipped_items.append(item)

	return equipped_items


func get_equipped_item(item_type: int) -> ItemData:
	match item_type:
		ItemData.ItemType.WEAPON:
			return _equipped_weapon
		ItemData.ItemType.ARMOUR:
			return _equipped_armour
		ItemData.ItemType.GEAR:
			if not _equipped_gear.is_empty():
				return _equipped_gear[0]

	return null


func get_equipped_weapon() -> ItemData:
	return _equipped_weapon


func get_active_combat_class() -> int:
	return _equipped_weapon.combat_class if _equipped_weapon != null else ItemData.CombatClass.MELEE_LIGHT


func get_equipped_gear_items() -> Array[ItemData]:
	return _equipped_gear.duplicate()


func get_equipped_trinkets() -> Array[ItemData]:
	return _equipped_trinkets.duplicate()


func is_equipped(item: ItemData) -> bool:
	if item == null:
		return false

	match item.item_type:
		ItemData.ItemType.WEAPON:
			return _equipped_weapon == item
		ItemData.ItemType.ARMOUR:
			return _equipped_armour == item
		ItemData.ItemType.GEAR:
			if item.gear_subtype == ItemData.GearSubtype.TRINKET:
				return _equipped_trinkets.has(item)

			return _equipped_gear.has(item)

	return false


func _auto_equip_if_slot_is_empty(item: ItemData) -> void:
	match item.item_type:
		ItemData.ItemType.WEAPON:
			if _equipped_weapon == null:
				_equipped_weapon = item
		ItemData.ItemType.ARMOUR:
			if _equipped_armour == null:
				_equipped_armour = item
		ItemData.ItemType.GEAR:
			if item.gear_subtype == ItemData.GearSubtype.TRINKET:
				if _equipped_trinkets.size() < trinket_slot_count:
					_equipped_trinkets.append(item)
			elif _equipped_gear.size() < gear_slot_count:
				_equipped_gear.append(item)


func _equip_item_in_slot(item: ItemData) -> void:
	match item.item_type:
		ItemData.ItemType.WEAPON:
			_equipped_weapon = item
		ItemData.ItemType.ARMOUR:
			_equipped_armour = item
		ItemData.ItemType.GEAR:
			if item.gear_subtype == ItemData.GearSubtype.TRINKET:
				_equip_in_limited_list(_equipped_trinkets, item, trinket_slot_count)
			else:
				_equip_in_limited_list(_equipped_gear, item, gear_slot_count)


func _equip_in_limited_list(equipped_items: Array[ItemData], item: ItemData, slot_count: int) -> void:
	if equipped_items.has(item):
		return

	if equipped_items.size() < slot_count:
		equipped_items.append(item)
		return

	if slot_count > 0:
		equipped_items[0] = item


func _apply_equipment_stats() -> void:
	if _stats == null:
		return

	_stats.apply_equipment(get_equipped_items())
