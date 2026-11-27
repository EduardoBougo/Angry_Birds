@tool
extends RigidBody2D

enum MaterialType { WOOD, STONE, GLASS }

# Ajuste os caminhos abaixo para onde você salvou os seus arquivos .tres
const MATERIALS: Dictionary = {
	MaterialType.WOOD: preload("res://materials/wood.tres"),
	MaterialType.STONE: preload("res://materials/stone.tres"),
	MaterialType.GLASS: preload("res://materials/glass.tres"),
}

@export var material_type: MaterialType = MaterialType.WOOD:
	set(value):
		material_type = value
		if is_node_ready():
			_update_visual()

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var material_data: BlockMaterial
var current_health: float = 1000.0

const REFERENCE_AREA: float = 1600.0
const MIN_MASS: float = 0.5
const MAX_MASS: float = 4.0

func _ready() -> void:
	_update_visual()
	
	# Impede que a lógica de jogo e física rode dentro do editor da Godot
	if Engine.is_editor_hint():
		return
	
	body_entered.connect(_on_body_entered)
	_apply_material_properties()
	sleeping = true

func _update_visual() -> void:
	material_data = MATERIALS.get(material_type)
	if not material_data or not animated_sprite or not animated_sprite.sprite_frames:
		return
	
	if animated_sprite.sprite_frames.has_animation(material_data.material_name):
		animated_sprite.animation = material_data.material_name
		animated_sprite.frame = 0
		animated_sprite.pause()

func _apply_material_properties() -> void:
	if not material_data:
		push_warning("BlockMaterial não encontrado para: " + name)
		return
	
	current_health = material_data.max_health
	
	if material_data.physics_material:
		physics_material_override = material_data.physics_material
	
	mass = _calculate_proportional_mass()

func _calculate_proportional_mass() -> float:
	var area: float = REFERENCE_AREA
	
	if collision_shape and collision_shape.shape is RectangleShape2D:
		var size: Vector2 = collision_shape.shape.size
		area = size.x * size.y
	elif collision_shape and collision_shape.shape is CircleShape2D:
		var radius: float = collision_shape.shape.radius
		area = PI * radius * radius
	
	var size_factor: float = sqrt(area / REFERENCE_AREA)
	return clamp(size_factor * material_data.density, MIN_MASS, MAX_MASS)

func _on_body_entered(body: Node) -> void:
	if not material_data:
		return
	
	var impact_force: float = 0.0
	
	if body is RigidBody2D:
		var relative_velocity: float = (body.linear_velocity - linear_velocity).length()
		impact_force = relative_velocity * body.mass
	elif body is StaticBody2D or body is TileMapLayer:
		impact_force = linear_velocity.length() * mass
	
	if impact_force > material_data.damage_threshold:
		take_damage(impact_force)

func take_damage(amount: float) -> void:
	current_health -= amount
	
	if current_health <= 0.0:
		die()
	else:
		_update_damage_sprite()

func _update_damage_sprite() -> void:
	if not animated_sprite.sprite_frames:
		return
	
	var total_frames: int = animated_sprite.sprite_frames.get_frame_count(animated_sprite.animation)
	if total_frames <= 1:
		return
	
	var health_ratio: float = clamp(current_health / material_data.max_health, 0.0, 1.0)
	var damage_ratio: float = 1.0 - health_ratio
	var frame_index: int = int(damage_ratio * total_frames)
	
	animated_sprite.frame = clamp(frame_index, 0, total_frames - 1)

func die() -> void:
	queue_free()
