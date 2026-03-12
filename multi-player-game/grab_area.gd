extends Area2D

var nearby_object


func _on_body_entered(body: Node2D) -> void:
	if body is RigidBody2D:
		print("found victim")
		nearby_object = body


func _on_body_exited(body: Node2D) -> void:
	if body == nearby_object:
		nearby_object = null # Replace with function body.
