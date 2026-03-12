extends Node2D

@export var player_scene : PackedScene

func _ready():

	var spawn_points = [
		Vector2(42,300),
		Vector2(42,350),
		Vector2(42,400),
		Vector2(42,450)
	]

	for i in range(PlayerManager.joined_devices.size()):

		var device = PlayerManager.joined_devices[i]

		var player = player_scene.instantiate()
		player.device_id = device
		player.board = $board
		player.fire_manager = $FireManager
		player.fire_overlay = $Fire_Overlay
		player.smoke_overlay = $Smoke_Overlay

		player.global_position = spawn_points[i]
		
		$Players.add_child(player)
		$Players.player_list.append(player)
