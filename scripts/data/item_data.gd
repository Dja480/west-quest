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

enum CombatClass {
	MAGE,
	MELEE_LIGHT,
	MELEE_HEAVY,
	RANGED_BOW,
	POWDERHAND,
}

enum AttackStyle {
	MAGIC_BOLT,
	LIGHT_MELEE,
	HEAVY_MELEE,
	ARROW,
	POWDER_SHOT,
}

@export var item_id: StringName
@export var display_name: String = "New Item"
@export var item_type := ItemType.GEAR
@export var gear_subtype := GearSubtype.GENERAL
@export var combat_class := CombatClass.MAGE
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
@export_range(-0.8, 2.0, 0.01) var move_speed_bonus: float = 0.0
@export var roll_speed_bonus: float = 0.0
@export_range(-1.0, 1.0, 0.01) var piercing_chance_bonus: float = 0.0
@export_range(-1.0, 1.0, 0.01) var armour_piercing_bonus: float = 0.0
@export var attack_style := AttackStyle.LIGHT_MELEE
@export_range(0.12, 1.5, 0.01) var attack_duration: float = 0.34
@export_range(0.05, 1.0, 0.01) var attack_move_multiplier: float = 0.30
@export_range(32.0, 200.0, 1.0) var attack_reach: float = 72.0
@export_range(150.0, 1200.0, 1.0) var projectile_speed: float = 600.0
@export var attack_color := Color("f4c06c")
@export var uses_infinite_ammo: bool = false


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


func get_combat_class_name() -> String:
	match combat_class:
		CombatClass.MAGE:
			return "Mage"
		CombatClass.MELEE_LIGHT:
			return "Melee - Light"
		CombatClass.MELEE_HEAVY:
			return "Melee - Heavy"
		CombatClass.RANGED_BOW:
			return "Ranged - Bow"
		_:
			return "Powderhand"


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
	if move_speed_bonus != 0.0:
		lines.append(_format_percent_bonus("Move Speed", move_speed_bonus))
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
	var prefix := "+" if value > 0 else ""
	return "%s%s %s" % [prefix, value, stat_name]


func _format_percent_bonus(stat_name: String, value: float) -> String:
	var prefix := "+" if value > 0.0 else ""
	return "%s%d%% %s" % [prefix, roundi(value * 100.0), stat_name]
