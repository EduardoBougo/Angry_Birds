class_name BlockMaterial
extends Resource

## Nome exato da animação configurada no AnimatedSprite2D (ex: "wood", "stone", "glass")
@export var material_name: StringName = &"wood"

## "Vida" total do material
@export var max_health: float = 1500.0

## Força mínima de impacto para começar a descontar vida (ignora trepidações leves)
@export var damage_threshold: float = 300.0

## Multiplicador de peso usado no cálculo proporcional ao tamanho
@export var density: float = 1.0

## Material físico (atrito e elasticidade) compartilhado por este tipo de bloco
@export var physics_material: PhysicsMaterial
