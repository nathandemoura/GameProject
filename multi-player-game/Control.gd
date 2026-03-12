extends Control

func _input(event):

	# keyboard join
	if event is InputEventKey:
		print("keyboard trying to join with id: " + str(event.device))
		if event.pressed and not PlayerManager.joined_devices.has(event.device):
			PlayerManager.player_joined(event.device)
			print("Keyboard joined")

	# controller join
	if event is InputEventJoypadButton:
		if event.pressed and not PlayerManager.joined_devices.has(event.device):
			PlayerManager.player_joined(event.device)
			print("Controller joined:", event.device)

	# start game if someone presses start
	if Input.is_action_just_pressed("ui_accept"):
		if PlayerManager.joined_devices.size() > 0:
			get_tree().change_scene_to_file("res://game.tscn")
