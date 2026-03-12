extends RigidBody2D

class_name Victim

var victim_id = 0
var held = false
var saved = false
var destroyed = false

func _process(delta: float) -> void:
	linear_velocity = Vector2.ZERO
	angular_velocity = 0
	gravity_scale = 0
	linear_damp = 10
	angular_damp = 10
