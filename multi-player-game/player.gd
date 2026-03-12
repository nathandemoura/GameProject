extends CharacterBody2D

var speed
var ray
var line
var curr_fire_coords = [-1,-1]
var curr_fire_soak_time = 0
var fire_overlay
var smoke_overlay
var fire_manager
var board
var player_name
var holding_victim
var shooting_water
var aim = Vector2(0,0)
var grab_joint
var grab_area
var device_id = 0
var input_state = {
	"ui_left": false,
	"ui_right": false,
	"ui_up": false,
	"ui_down": false,
	"shoot_water": false,
}

func _ready():
	speed = 200
	ray = $RayCast2D
	line = $Line2D
	line.width = 15
	line.default_color = Color(0,0.5,1)
	grab_joint = $grab_joint
	grab_area = $grab_area
	curr_fire_soak_time = 0 
	holding_victim = false
	player_name = "player1"
	line.visible = true
	

func _process(delta):
	
	#these inputs likely need to be moved into input monitoring functions
	
	var grid_coords = pos_to_grid(global_position.x,global_position.y)
	if grid_coords:
		if fire_manager.POI_grid[grid_coords.x][grid_coords.y] == 1:
			fire_manager.reveal_POI(grid_coords.x,grid_coords.y)
	
	#replace with tree exting at some point

	
func pos_to_grid(x,y):
	var my_fire_tile = Vector2i(floor(x/96)-1, floor(y/96)-1)
	if my_fire_tile.x < fire_manager.GRID_WIDTH and my_fire_tile.x >= 0 and my_fire_tile.y < fire_manager.GRID_HEIGHT and my_fire_tile.y >=0:
		return my_fire_tile
	else:
		return null
		
func take_stairs(x,y):
	#AI wrote this shitty code

	# Lower staircase rectangle
	var stair_first_x = board.stair_first_floor_coords[0]
	var stair_first_y = board.stair_first_floor_coords[1]
	var stair_first_w = board.stair_first_floor_width_height[0]
	var stair_first_h = board.stair_first_floor_width_height[1]

	# Upper staircase rectangle
	var stair_second_x = board.stair_second_floor_coords[0]
	var stair_second_y = board.stair_second_floor_coords[1]
	var stair_second_w = board.stair_second_floor_width_height[0]
	var stair_second_h = board.stair_second_floor_width_height[1]

	#should make this a 2dArea
	# Check if player is on the lower staircase
	var holding_victim_before
	if x >= stair_first_x and x <= stair_first_x + stair_first_w \
	and y >= stair_first_y and y <= stair_first_y + stair_first_h:
		var victim = get_node($grab_joint.node_b)
		if holding_victim:
			holding_victim_before = true
			pick_up_put_down()
			await get_tree().physics_frame
		var new_pos = Vector2i(global_position.x - (stair_first_x-stair_second_x),global_position.y - (stair_first_y-stair_second_y))
		global_position = new_pos
		if holding_victim_before:
			victim.global_position = new_pos
			pick_up_put_down()
			await get_tree().physics_frame
			pick_up_put_down()
			await get_tree().physics_frame
			pick_up_put_down()

	# Check if player is on the upper staircase
	elif x >= stair_second_x and x <= stair_second_x + stair_second_w \
	and y >= stair_second_y and y <= stair_second_y + stair_second_h:
		var victim = get_node($grab_joint.node_b)
		if holding_victim:
			holding_victim_before = true
			pick_up_put_down()
			await get_tree().physics_frame
		var new_pos = Vector2i(global_position.x + (stair_first_x-stair_second_x),global_position.y + (stair_first_y-stair_second_y))
		global_position = new_pos
		if holding_victim_before:
			victim.global_position = new_pos
			pick_up_put_down()
			await get_tree().physics_frame
			pick_up_put_down()
			await get_tree().physics_frame
			pick_up_put_down()

func pick_up_put_down():
	if holding_victim == true:
		holding_victim = false
		get_node(grab_joint.node_b).held = false
		grab_joint.node_b = NodePath("")
	else:
		if grab_area.nearby_object is Victim and not grab_area.nearby_object.held:
			print("picking up victim")
			holding_victim = true
			grab_area.nearby_object.held = true
			grab_joint.node_b = grab_area.nearby_object.get_path()
	
func shoot_water(delta):
	#var relative_mouse_pos = get_global_mouse_position() - global_position
	#var dir = (relative_mouse_pos).normalized()
	var dir = aim.normalized()
	
	ray.target_position = dir * 96
	var hit_point = dir*96
	if ray.is_colliding():
		var collision_point_global = ray.get_collision_point()
		hit_point = collision_point_global - global_position
		if ray.get_collider() == fire_overlay or ray.get_collider() == smoke_overlay:
			var fire_coords = pos_to_grid(collision_point_global.x,collision_point_global.y)
			if curr_fire_coords[0] == fire_coords[0] and curr_fire_coords[1] == fire_coords[1]:
				curr_fire_soak_time += delta
				if curr_fire_soak_time > 1:
					print("fire should be removed at: " + str([fire_coords[0],fire_coords[1]]))
					fire_manager.remove_fire(fire_coords[0],fire_coords[1])
					curr_fire_soak_time = 0
			else:
				curr_fire_coords = fire_coords
				fire_manager.soaking[device_id] = fire_coords
				curr_fire_soak_time = delta
	line.points = [Vector2.ZERO,hit_point]
	
func _input(event):
	if event.device != device_id:
		return  # ignore other devices
	if event is InputEventJoypadMotion:
		if event.axis == JOY_AXIS_TRIGGER_RIGHT:
			input_state["shoot_water"] = event.axis_value > 0.2
		if event.axis == JOY_AXIS_LEFT_X:
			input_state["ui_left"] = event.axis_value < -0.2
			input_state["ui_right"] = event.axis_value > 0.2
		if event.axis == JOY_AXIS_LEFT_Y:
			input_state["ui_up"] = event.axis_value < -0.2
			input_state["ui_down"] = event.axis_value > 0.2
		#if event.axis == JOY_AXIS_RIGHT_X:
			#input_state["aim_left"] = event.axis_value < -0.2
			#input_state["aim_right"] = event.axis_value > 0.2
		#if event.axis == JOY_AXIS_RIGHT_Y:
			#input_state["aim_up"] = event.axis_value < -0.2
			#input_state["aim_down"] = event.axis_value > 0.2
	
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton:
		for action in input_state.keys():
			if event.is_action(action):
				input_state[action] = event.pressed
		if event.is_action_pressed("take_stairs"):
			take_stairs(global_position.x,global_position.y)
		if event.is_action_pressed("pick_up_put_down"):
			pick_up_put_down()
		

func _physics_process(_delta):
	var dir = Vector2.ZERO
	var new_speed = speed
	if input_state["ui_left"]:
		dir.x -= 1
	if input_state["ui_right"]:
		dir.x += 1
	if input_state["ui_up"]:
		dir.y -= 1
	if input_state["ui_down"]:
		dir.y += 1
		
	if input_state["shoot_water"]:
		shooting_water = true
		var rx = Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_X)
		var ry = Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_Y)
		aim = Vector2(rx, ry)
		if aim.length() < 0.2:
			aim = Vector2.ZERO
		else:
			aim = aim.normalized()
		shoot_water(_delta)
		new_speed = new_speed/3
	elif shooting_water:
		shooting_water = false
		line.clear_points()
		curr_fire_soak_time = 0
		curr_fire_coords = [-1,-1]
		fire_manager.soaking[device_id] = [-1,-1]
	
	#need to clean this up
	var my_fire_tile = pos_to_grid(global_position.x,global_position.y)
	if my_fire_tile:
		if fire_manager.fire_grid[my_fire_tile.x][my_fire_tile.y] == 2:
			new_speed = new_speed/3
	if holding_victim:
		new_speed = new_speed/3

	self.velocity = dir.normalized() * new_speed
	move_and_slide()
