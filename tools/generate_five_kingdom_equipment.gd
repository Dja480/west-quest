extends SceneTree

# The starter loadout is intentionally data-driven. Add a new item here, run this
# script once, and it becomes a normal editable .tres resource in the project.
const ITEM_SCRIPT = preload("res://scripts/data/item_data.gd")
const ICONS := {
	"weapon": "res://assets/icons/items/rusty_revolver.svg",
	"armour": "res://assets/icons/items/leather_duster.svg",
	"holster": "res://assets/icons/items/quickdraw_holster.svg",
	"pouch": "res://assets/icons/items/canvas_ammo_pouch.svg",
	"trinket": "res://assets/icons/items/lucky_spur.svg",
}

const ITEMS := [
	# Astral Reach — Mage
	{"id":"astral_focus_staff", "name":"Astral Focus Staff", "type":0, "class":0, "icon":"weapon", "description":"Mage weapon — fires a focused astral bolt.", "damage":3, "stamina":12, "style":0, "duration":0.42, "slow":0.32, "reach":72.0, "projectile":650.0, "colour":"b486ff", "infinite":true},
	{"id":"astral_research_robes", "name":"Astral Research Robes", "type":1, "class":0, "icon":"armour", "description":"Mage armour woven with quiet starlight.", "health":10, "armour":4, "stamina":15, "move":0.05},
	{"id":"focus_harness", "name":"Focus Harness", "type":2, "subtype":1, "class":0, "icon":"holster", "description":"Gear — keeps spell focuses ready.", "stamina":8, "fire":0.08},
	{"id":"rune_satchel", "name":"Rune Satchel", "type":2, "subtype":2, "class":0, "icon":"pouch", "description":"Gear — a pouch of inexhaustible runes.", "ammo":12, "reload":0.10},
	{"id":"comet_locket", "name":"Comet Locket", "type":2, "subtype":3, "class":0, "icon":"trinket", "description":"Trinket — turns a little fear into focus.", "crit":0.06, "crit_damage":0.20},

	# Free Marches — nimble melee
	{"id":"free_marches_sabre", "name":"Free Marches Sabre", "type":0, "class":1, "icon":"weapon", "description":"Light melee weapon — a quick fencing sabre.", "damage":4, "crit":0.08, "style":1, "duration":0.29, "slow":0.48, "reach":70.0, "colour":"f7d98b"},
	{"id":"traveller_leathers", "name":"Traveller Leathers", "type":1, "class":1, "icon":"armour", "description":"Light armour made for crossing wild borders.", "health":6, "armour":6, "move":0.10, "roll":0.12},
	{"id":"blade_baldric", "name":"Blade Baldric", "type":2, "subtype":1, "class":1, "icon":"holster", "description":"Gear — makes a drawn blade feel weightless.", "fire":0.12, "move":0.04},
	{"id":"trail_pack", "name":"Trail Pack", "type":2, "subtype":2, "class":1, "icon":"pouch", "description":"Gear — provisions for long marches.", "health":8, "stamina":8},
	{"id":"lucky_spur_charm", "name":"Lucky Spur Charm", "type":2, "subtype":3, "class":1, "icon":"trinket", "description":"Trinket — a fortunate step at the right moment.", "crit":0.07, "roll":0.10},

	# Iron Fortress — heavy knight
	{"id":"fortress_breaker", "name":"Fortress Breaker", "type":0, "class":2, "icon":"weapon", "description":"Heavy melee weapon — slow, decisive, and brutal.", "damage":9, "armour":3, "move":-0.12, "style":2, "duration":0.54, "slow":0.18, "reach":98.0, "colour":"d8d9df"},
	{"id":"fortress_plate", "name":"Fortress Plate", "type":1, "class":2, "icon":"armour", "description":"Heavy knight armour from the mountain fortresses.", "health":30, "armour":26, "move":-0.22, "roll":-0.12},
	{"id":"imperial_weapon_belt", "name":"Imperial Weapon Belt", "type":2, "subtype":1, "class":2, "icon":"holster", "description":"Gear — distributes the weight of heavy steel.", "armour":5, "stamina":8},
	{"id":"siege_kit", "name":"Siege Kit", "type":2, "subtype":2, "class":2, "icon":"pouch", "description":"Gear — tools and supplies for a long hold.", "health":15, "armour":5, "piercing":0.05},
	{"id":"iron_oath_seal", "name":"Iron Oath Seal", "type":2, "subtype":3, "class":2, "icon":"trinket", "description":"Trinket — the promise to stand fast.", "armour":6, "stamina":12},

	# Verdant Crown — bow ranger
	{"id":"verdant_ashbow", "name":"Verdant Ashbow", "type":0, "class":3, "icon":"weapon", "description":"Bow ranger weapon — arrows are infinite while equipped.", "damage":4, "crit":0.05, "style":3, "duration":0.37, "slow":0.42, "reach":72.0, "projectile":780.0, "colour":"aee26a", "infinite":true},
	{"id":"verdant_scout_cloak", "name":"Verdant Scout Cloak", "type":1, "class":3, "icon":"armour", "description":"Ranger armour that makes the wearer harder to follow.", "health":5, "armour":3, "move":0.16, "roll":0.22},
	{"id":"quiver_harness", "name":"Quiver Harness", "type":2, "subtype":1, "class":3, "icon":"holster", "description":"Gear — keeps a fast draw clear and balanced.", "fire":0.12, "move":0.06},
	{"id":"feather_quiver", "name":"Feather Quiver", "type":2, "subtype":2, "class":3, "icon":"pouch", "description":"Gear — light arrows with no shortage.", "ammo":20, "reload":0.18, "roll":0.08},
	{"id":"riverstone_token", "name":"Riverstone Token", "type":2, "subtype":3, "class":3, "icon":"trinket", "description":"Trinket — a current that keeps you moving.", "move":0.07, "crit":0.05},

	# Scaled Sun — powderhand
	{"id":"sunflare_hand_cannon", "name":"Sunflare Hand Cannon", "type":0, "class":4, "icon":"weapon", "description":"Powderhand weapon — fires an unlimited sun-hot shot.", "damage":7, "piercing":0.12, "armour_piercing":0.14, "style":4, "duration":0.47, "slow":0.26, "reach":72.0, "projectile":680.0, "colour":"ffb14d", "infinite":true},
	{"id":"scaled_sun_duster", "name":"Scaled Sun Duster", "type":1, "class":4, "icon":"armour", "description":"Powderhand armour from the bright desert kingdoms.", "health":12, "armour":8, "move":0.03, "fire":0.05},
	{"id":"powder_belt", "name":"Powder Belt", "type":2, "subtype":1, "class":4, "icon":"holster", "description":"Gear — keeps the next shot close at hand.", "reload":0.20, "fire":0.10},
	{"id":"saltpeter_satchel", "name":"Saltpeter Satchel", "type":2, "subtype":2, "class":4, "icon":"pouch", "description":"Gear — enough powder for an endless trail.", "ammo":18, "piercing":0.08},
	{"id":"thunderprint_shard", "name":"Thunderprint Shard", "type":2, "subtype":3, "class":4, "icon":"trinket", "description":"Trinket — leaves a crack of thunder in each shot.", "crit":0.05, "crit_damage":0.25},
]


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://resources/items"))
	for definition in ITEMS:
		var item = ITEM_SCRIPT.new() as ItemData
		item.item_id = StringName(definition["id"])
		item.display_name = definition["name"]
		item.item_type = definition["type"]
		item.gear_subtype = definition.get("subtype", ItemData.GearSubtype.GENERAL)
		item.combat_class = definition["class"]
		item.description = definition["description"]
		item.icon = load(ICONS[definition["icon"]]) as Texture2D
		item.damage_bonus = definition.get("damage", 0)
		item.max_health_bonus = definition.get("health", 0)
		item.max_armour_bonus = definition.get("armour", 0)
		item.ammo_capacity_bonus = definition.get("ammo", 0)
		item.reload_speed_bonus = definition.get("reload", 0.0)
		item.fire_rate_bonus = definition.get("fire", 0.0)
		item.crit_chance_bonus = definition.get("crit", 0.0)
		item.crit_damage_bonus = definition.get("crit_damage", 0.0)
		item.max_stamina_bonus = definition.get("stamina", 0)
		item.move_speed_bonus = definition.get("move", 0.0)
		item.roll_speed_bonus = definition.get("roll", 0.0)
		item.piercing_chance_bonus = definition.get("piercing", 0.0)
		item.armour_piercing_bonus = definition.get("armour_piercing", 0.0)
		item.attack_style = definition.get("style", ItemData.AttackStyle.LIGHT_MELEE)
		item.attack_duration = definition.get("duration", 0.34)
		item.attack_move_multiplier = definition.get("slow", 0.30)
		item.attack_reach = definition.get("reach", 72.0)
		item.projectile_speed = definition.get("projectile", 600.0)
		item.attack_color = Color(definition.get("colour", "f4c06c"))
		item.uses_infinite_ammo = definition.get("infinite", false)
		var path := "res://resources/items/%s.tres" % item.item_id
		var save_error := ResourceSaver.save(item, path)
		if save_error != OK:
			push_error("Could not save %s (error %s)." % [path, save_error])
	quit()
