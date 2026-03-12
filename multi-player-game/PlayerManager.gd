extends Node

var joined_devices := []

func player_joined(device_id):
	if not joined_devices.has(device_id):
		joined_devices.append(device_id)

func reset():
	joined_devices.clear()
