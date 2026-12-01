extends Node2D
@export var item_resources: ItemData
@export var is_tree: bool = false
var collected := false
func _ready():
	$Sprite2D.texture = preload("res://assets/tree.png") if is_tree else item_resources.icon
	$Sprite2D.scale = Vector2(1.5,1.5) if is_tree else Vector2.ONE
	$Area2D.body_entered.connect(_on_area_2d_body_entered)
func _on_area_2d_body_entered(body: Node2D):
	if collected or body.name != "Player": return
	if is_tree and (body.equipped_tool == null or body.equipped_tool.name != "axe"): return
	if Global.add_item(item_resources):
		collected = true
		queue_free()

func _physics_process(_delta):
	if is_tree and not collected:
		for body in $Area2D.get_overlapping_bodies():
		 _on_area_2d_body_entered(body)
