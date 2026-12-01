extends Node
signal inventory_updated
signal selection_updated
var inventory: Array[ItemData] = []
var active_slot_index: int = 0
@export var max_inventory_size: int = 10
func add_item(item: ItemData) -> bool:
	if item == null: return false
	for slot in inventory:
		if slot.name == item.name:
			slot.amount += item.amount
			inventory_updated.emit()
			return true
	if inventory.size() >= max_inventory_size: return false
	inventory.append(item.duplicate() as ItemData)
	inventory_updated.emit()
	return true
func take_item() -> ItemData:
	if inventory.is_empty(): return null
	var slot = inventory[active_slot_index]
	var result = slot.duplicate() as ItemData
	result.amount = 1
	slot.amount -= 1
	if slot.amount == 0: inventory.remove_at(active_slot_index)
	active_slot_index = clampi(active_slot_index, 0, maxi(0, inventory.size()-1))
	inventory_updated.emit()
	return result

signal item_collected(item_name: String)
var name_user: String = ""
var hp: int = 10
var hov: int = 6
var bag: int = 0
var wg: int = 0
var mushrooms: int = 0
func set_info(_hp, _hov, _bag, _wg, _name) -> void:
	hp = int(_hp)
	hov = int(_hov)
	bag = int(_bag)
	wg = int(_wg)
	name_user = str(_name)
func collect_mushroom() -> void:
	mushrooms += 1
	item_collected.emit("mushrooms")

var started_inventory := false
func reset_inventory():
	inventory.clear()
	active_slot_index = 0
	started_inventory = false
	inventory_updated.emit()

func _ready():
	for action in {"ui_left": KEY_A, "ui_right": KEY_D, "ui_up": KEY_W, "ui_down": KEY_S}:
		var keys = {"ui_left": KEY_A, "ui_right": KEY_D, "ui_up": KEY_W, "ui_down": KEY_S}
		var ev := InputEventKey.new()
		ev.physical_keycode = keys[action]
		InputMap.action_add_event(action, ev)
