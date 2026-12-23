class_name Projectile
extends Node2D
## Cyan/green horn bolt fired by Mack.

const OFFSCREEN_MARGIN: float = 24.0

@export var speed: float = 420.0
@export var spark_scene: PackedScene

@onready var _hitbox: Hitbox = $Hitbox


func _ready() -> void:
	_hitbox.landed.connect(_on_landed)


func _physics_process(delta: float) -> void:
	position.x += speed * delta
	if get_global_transform_with_canvas().origin.x > get_viewport_rect().size.x + OFFSCREEN_MARGIN:
		queue_free()


func _on_landed() -> void:
	var spark: Node2D = spark_scene.instantiate() as Node2D
	spark.position = position
	get_parent().add_child.call_deferred(spark)
	queue_free()
