extends CanvasLayer
@onready var grid: GridContainer = $MarginContainer/GridContainer
func _ready():
	Global.inventory_updated.connect(refresh_ui)
	Global.selection_updated.connect(update_selection_visual)
	refresh_ui()
func refresh_ui():
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	for i in range(Global.max_inventory_size):
		var slot := Button.new()
		slot.custom_minimum_size = Vector2(23,19)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.focus_mode = Control.FOCUS_NONE
		if i < Global.inventory.size():
			var item = Global.inventory[i]
			slot.icon = item.icon
			slot.add_theme_constant_override("icon_max_width", 10)
			slot.add_theme_font_size_override("font_size", 7)
			slot.add_theme_constant_override("outline_size", 0)
			slot.text = str(item.amount)
		grid.add_child(slot)
	update_selection_visual()
func update_selection_visual():
	for i in range(grid.get_child_count()):
		var style := StyleBoxFlat.new()
		style.bg_color = Color("263c39")
		style.border_color = Color("f6d66b") if i == Global.active_slot_index and i < Global.inventory.size() else Color("59746a")
		style.set_border_width_all(1)
		style.set_corner_radius_all(2)
		grid.get_child(i).add_theme_stylebox_override("normal", style)
