extends CharacterBody2D
@export var speed: float = 40.0
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
var is_sitting := false
var equipped_tool: ItemData
var facing := Vector2.RIGHT
var hidden_tool := false
@onready var hand: Sprite2D = $Hand
func _ready() -> void:
 name = "Player"
 $NameLabel.text = Global.name_user
 var texture: Texture2D = load("res://assets/player.png")
 var frames := SpriteFrames.new()
 frames.remove_animation("default")
 for state in ["idle", "walk", "sit"]:
  frames.add_animation(state)
  frames.set_animation_speed(state, 5.0 if state == "walk" else 2.0)
  frames.set_animation_loop(state, true)
 var count := {"idle": 2, "walk": 4, "sit": 2}
 for state in count.keys():
  for i in range(count[state]):
   var tex := AtlasTexture.new()
   tex.atlas = texture
   tex.region = Rect2((i if state != "sit" else i) * 16, (16 if state == "sit" else 0), 16, 16)
   frames.add_frame(state, tex)
 anim.sprite_frames = frames
 anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 anim.play("idle")
 Global.inventory_updated.connect(update_hand_visual)
 Global.selection_updated.connect(update_hand_visual)
 if not Global.started_inventory:
  Global.started_inventory = true
  Global.add_item(preload("res://resources/axe.tres"))
 update_hand_visual()
func _unhandled_input(event: InputEvent) -> void:
 if event.is_action_pressed("next_item"): change_selection(1)
 if event.is_action_pressed("prev_item"): change_selection(-1)
 if event.is_action_pressed("use_tool"):
  hidden_tool = not hidden_tool
  update_hand_visual()
 if event.is_action_pressed("drop_item"): drop_item()
 if event.is_action_pressed("interact"):
  is_sitting = not is_sitting
  anim.play("sit" if is_sitting else "idle")
func _physics_process(_delta: float) -> void:
 if is_sitting:
  velocity = Vector2.ZERO
  move_and_slide()
  return
 var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
 velocity = direction.normalized() * speed
 if direction != Vector2.ZERO:
  facing = direction.normalized()
  hand.position = facing * 9
 if direction.x > 0: anim.flip_h = true
 elif direction.x < 0: anim.flip_h = false
 if direction != Vector2.ZERO:
  if anim.animation != "walk": anim.play("walk")
 else:
  if anim.animation != "idle": anim.play("idle")
 move_and_slide()

func change_selection(direction: int):
 if Global.inventory.is_empty(): return
 Global.active_slot_index = posmod(Global.active_slot_index + direction, Global.inventory.size())
 hidden_tool = false
 Global.selection_updated.emit()
func update_hand_visual():
 hand.texture = null
 equipped_tool = null
 if Global.inventory.is_empty() or hidden_tool: return
 var item = Global.inventory[Global.active_slot_index]
 hand.texture = item.icon
 if item.is_tool: equipped_tool = item
func drop_item():
 var item = Global.take_item()
 if item == null: return
 var node = preload("res://scenes/item.tscn").instantiate()
 node.item_resources = item
 node.position = position + facing * 22
 get_tree().current_scene.add_child(node)
