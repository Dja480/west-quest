class_name ItemData
extends Resource

enum ItemType {
	WEAPON,
	ARMOUR,
	GEAR,
}

enum GearSubtype {
	GENERAL,
	HOLSTER,
	AMMO_POUCH,
	TRINKET,
}

@export var item_id: StringName
@export var display_name: String = "New Item"
@export var item_type := ItemType.GEAR
@export var gear_subtype := GearSubtype.GENERAL
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var damage_bonus: int = 0
@export var max_health_bonus: int = 0
@export var max_armour_bonus: int = 0
@export var ammo_capacity_bonus: int = 0
@export var reload_speed_bonus: float = 0.0
@export var fire_rate_bonus: float = 0.0
@export_range(-1.0, 1.0, 0.01) var crit_chance_bonus: float = 0.0
@export var crit_damage_bonus: float = 0.0
@export var max_stamina_bonus: int = 0
@export var roll_speed_bonus: float = 0.0
@export_range(-1.0, 1.0, 0.01) var piercing_chance_bonus: float = 0.0
@export_range(-1.0, 1.0, 0.01) var armour_piercing_bonus: float = 0.0


func get_type_name() -> String:
	match item_type:
		ItemType.WEAPON:
			return "Weapon"
		ItemType.ARMOUR:
			return "Armour"
		_:
			var subtype_name := get_gear_subtype_name()
			return "Gear" if subtype_name == "General" else subtype_name


func get_gear_subtype_name() -> String:
	match gear_subtype:
		GearSubtype.HOLSTER:
			return "Holster"
		GearSubtype.AMMO_POUCH:
			return "Ammo Pouch"
		GearSubtype.TRINKET:
			return "Trinket"
		_:
			return "General"


func get_stat_lines() -> PackedStringArray:
	var lines := PackedStringArray()

	if damage_bonus != 0:
		lines.append(_format_int_bonus("Damage", damage_bonus))
	if max_health_bonus != 0:
		lines.append(_format_int_bonus("Health", max_health_bonus))
	if max_armour_bonus != 0:
		lines.append(_format_int_bonus("Armour", max_armour_bonus))
	if ammo_capacity_bonus != 0:
		lines.append(_format_int_bonus("Ammo Capacity", ammo_capacity_bonus))
	if reload_speed_bonus != 0.0:
		lines.append(_format_percent_bonus("Reload Speed", reload_speed_bonus))
	if fire_rate_bonus != 0.0:
		lines.append(_format_percent_bonus("Fire Rate", fire_rate_bonus))
	if crit_chance_bonus != 0.0:
		lines.append(_format_percent_bonus("Crit Chance", crit_chance_bonus))
	if crit_damage_bonus != 0.0:
		lines.append(_format_percent_bonus("Crit Damage", crit_damage_bonus))
	if max_stamina_bonus != 0:
		lines.append(_format_int_bonus("Stamina", max_stamina_bonus))
	if roll_speed_bonus != 0.0:
		lines.append(_format_percent_bonus("Roll Speed", roll_speed_bonus))
	if piercing_chance_bonus != 0.0:
		lines.append(_format_percent_bonus("Piercing Chance", piercing_chance_bonus))
	if armour_piercing_bonus != 0.0:
		lines.append(_format_percent_bonus("Armour Piercing", armour_piercing_bonus))

	if lines.is_empty():
		lines.append("No stat bonuses")

	return lines


func _format_int_bonus(stat_name: String, value: int) -> String:
	var sign := "+" if value > 0 else ""
	return "%s%s %s" % [sign, value, stat_name]


func _format_percent_bonus(stat_name: String, value: float) -> String:
	var sign := "+" if value > 0.0 else ""
	return "%s%d%% %s" % [sign, roundi(value * 100.0), stat_name]
