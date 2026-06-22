class_name PlayerStats
extends Node

signal stats_changed
signal money_changed(money: int)
signal died

@export var base_max_health: int = 100
@export var base_max_armour: int = 35
@export var base_damage: int = 5
@export var base_ammo_capacity: int = 6
@export var base_reload_speed: float = 1.0
@export var base_fire_rate: float = 1.0
@export_range(0.0, 1.0, 0.01) var base_crit_chance: float = 0.05
@export var base_crit_damage: float = 1.5
@export var base_max_stamina: int = 100
@export var base_move_speed: float = 1.0
@export var base_roll_speed: float = 1.0
@export_range(0.0, 1.0, 0.01) var base_piercing_chance: float = 0.0
@export_range(0.0, 1.0, 0.01) var base_armour_piercing: float = 0.0
@export var starting_money: int = 25

var max_health: int = 0
var current_health: int = 0
var max_armour: int = 0
var current_armour: int = 0
var damage: int = 0
var ammo_capacity: int = 0
var reload_speed: float = 0.0
var fire_rate: float = 0.0
var crit_chance: float = 0.0
var crit_damage: float = 0.0
var max_stamina: int = 0
var current_stamina: int = 0
var move_speed: float = 1.0
var roll_speed: float = 0.0
var piercing_chance: float = 0.0
var armour_piercing: float = 0.0
var money: int = 0


func _ready() -> void:
	reset_to_base()


func reset_to_base() -> void:
	max_health = base_max_health
	max_armour = base_max_armour
	damage = base_damage
	ammo_capacity = base_ammo_capacity
	reload_speed = base_reload_speed
	fire_rate = base_fire_rate
	crit_chance = base_crit_chance
	crit_damage = base_crit_damage
	max_stamina = base_max_stamina
	move_speed = base_move_speed
	roll_speed = base_roll_speed
	piercing_chance = base_piercing_chance
	armour_piercing = base_armour_piercing
	current_health = max_health
	current_armour = max_armour
	current_stamina = max_stamina
	money = starting_money
	stats_changed.emit()
	money_changed.emit(money)


func apply_equipment(equipped_items: Array[ItemData]) -> void:
	var was_health_full := current_health >= max_health
	var was_armour_full := current_armour >= max_armour
	var was_stamina_full := current_stamina >= max_stamina
	var health_ratio := _value_ratio(current_health, max_health)
	var armour_ratio := _value_ratio(current_armour, max_armour)
	var stamina_ratio := _value_ratio(current_stamina, max_stamina)

	max_health = base_max_health
	max_armour = base_max_armour
	damage = base_damage
	ammo_capacity = base_ammo_capacity
	reload_speed = base_reload_speed
	fire_rate = base_fire_rate
	crit_chance = base_crit_chance
	crit_damage = base_crit_damage
	max_stamina = base_max_stamina
	move_speed = base_move_speed
	roll_speed = base_roll_speed
	piercing_chance = base_piercing_chance
	armour_piercing = base_armour_piercing

	for item in equipped_items:
		if item == null:
			continue

		damage += item.damage_bonus
		max_health += item.max_health_bonus
		max_armour += item.max_armour_bonus
		ammo_capacity += item.ammo_capacity_bonus
		reload_speed += item.reload_speed_bonus
		fire_rate += item.fire_rate_bonus
		crit_chance += item.crit_chance_bonus
		crit_damage += item.crit_damage_bonus
		max_stamina += item.max_stamina_bonus
		move_speed += item.move_speed_bonus
		roll_speed += item.roll_speed_bonus
		piercing_chance += item.piercing_chance_bonus
		armour_piercing += item.armour_piercing_bonus

	max_health = maxi(max_health, 1)
	max_armour = maxi(max_armour, 0)
	damage = maxi(damage, 0)
	ammo_capacity = maxi(ammo_capacity, 1)
	reload_speed = maxf(reload_speed, 0.1)
	fire_rate = maxf(fire_rate, 0.1)
	crit_chance = clampf(crit_chance, 0.0, 1.0)
	crit_damage = maxf(crit_damage, 1.0)
	max_stamina = maxi(max_stamina, 1)
	move_speed = maxf(move_speed, 0.15)
	roll_speed = maxf(roll_speed, 0.1)
	piercing_chance = clampf(piercing_chance, 0.0, 1.0)
	armour_piercing = clampf(armour_piercing, 0.0, 1.0)

	current_health = max_health if was_health_full else clampi(roundi(max_health * health_ratio), 1, max_health)
	current_armour = max_armour if was_armour_full else clampi(roundi(max_armour * armour_ratio), 0, max_armour)
	current_stamina = max_stamina if was_stamina_full else clampi(roundi(max_stamina * stamina_ratio), 0, max_stamina)
	stats_changed.emit()


func take_damage(amount: int) -> void:
	if amount <= 0 or current_health <= 0:
		return

	var remaining_damage := amount

	if current_armour > 0:
		var armour_damage := mini(current_armour, remaining_damage)
		current_armour -= armour_damage
		remaining_damage -= armour_damage

	if remaining_damage > 0:
		current_health = maxi(current_health - remaining_damage, 0)

	stats_changed.emit()

	if current_health == 0:
		died.emit()


func heal(amount: int) -> void:
	if amount <= 0:
		return

	current_health = mini(current_health + amount, max_health)
	stats_changed.emit()


func restore_armour(amount: int) -> void:
	if amount <= 0:
		return

	current_armour = mini(current_armour + amount, max_armour)
	stats_changed.emit()


func spend_stamina(amount: int) -> bool:
	if amount <= 0:
		return true
	if current_stamina < amount:
		return false

	current_stamina -= amount
	stats_changed.emit()
	return true


func restore_stamina(amount: int) -> void:
	if amount <= 0:
		return

	current_stamina = mini(current_stamina + amount, max_stamina)
	stats_changed.emit()


func get_piercing_chance_for_chain_hit(chain_index: int) -> float:
	return piercing_chance * pow(0.5, maxi(chain_index, 0))


func add_money(amount: int) -> void:
	if amount <= 0:
		return

	money += amount
	money_changed.emit(money)


func spend_money(amount: int) -> bool:
	if amount <= 0:
		return true
	if money < amount:
		return false

	money -= amount
	money_changed.emit(money)
	return true


func _value_ratio(current_value: int, max_value: int) -> float:
	if max_value <= 0:
		return 1.0

	return clampf(float(current_value) / float(max_value), 0.0, 1.0)
