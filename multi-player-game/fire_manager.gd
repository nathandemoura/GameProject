extends Node

@export var fire_overlay_path : NodePath
@export var smoke_overlay_path : NodePath
@export var POI_overlay_path : NodePath
@export var board_path : NodePath
@export var wall_overlay_path : NodePath
@export var game_over_screen_path : NodePath
@export var players_path : NodePath
@export var scores_path : NodePath

const GRID_WIDTH = 10
const GRID_HEIGHT = 6
const BREAK_LIMIT = 24
const FIRE_TILE_ATLAS_COORDS = Vector2i(0,1)
const SMOKE_TILE_ATLAS_COORDS = Vector2i(0,2)
const POI_TILE_ATLAS_COORDS = Vector2i(3,0)
const VICTIM_TILE_ATLAS_COORDS = Vector2i(1,2)

# Grid tracking for fire tiles
var fire_overlay : TileMapLayer
var smoke_overlay : TileMapLayer
var POI_overlay: TileMapLayer
var wall_overlay : TileMapLayer
var board: TileMap
var game_over_screen : CanvasLayer
#var player: CharacterBody2D
var players: Node2D
var scores: CanvasLayer

# Grid tracking for fire tiles
var fire_grid = []
var POI_grid = []
var POI_count = 0
var victim_ids = 0
var safe_outside_victims = {}
var victims = {}
var safe_victim_count = 0
var burned_victim_count = 0
var fire_clock = 0
var last_fire_time = 0
var directions = [[0,-1],[1,0],[0,1],[-1,0]]
var soaking = {}
var break_count = 0
var victim_scene
var win = false

func _ready():
	fire_overlay = get_node(fire_overlay_path)
	smoke_overlay = get_node(smoke_overlay_path)
	POI_overlay = get_node(POI_overlay_path)
	board = get_node(board_path)
	wall_overlay = get_node(wall_overlay_path)
	game_over_screen = get_node(game_over_screen_path)
	players = get_node(players_path)
	scores = get_node(scores_path)
	victim_scene = preload("res://victim.tscn")
		# Initialize the 2D fire grid
	for x in range(GRID_WIDTH):
		var column_fire = []
		var column_POI = []
		for y in range(GRID_HEIGHT):
			column_fire.append(0) # no fire at start
			column_POI.append(0)
			fire_overlay.set_cell(Vector2i(x, y), -1)
			smoke_overlay.set_cell(Vector2i(x, y), -1)
			POI_overlay.set_cell(Vector2i(x, y), -1) # clear overlay
		fire_grid.append(column_fire)
		POI_grid.append(column_POI)
		
	#initial explosions
	var xs = [0,1,2,3,6,7,8,9]
	var ys = [0,1,2,3,4,5]
	for i in range(2):
		var x = xs.pick_random()
		var y = ys.pick_random()
		print("explosion at: " +str(x) + ", " + str(y))
		add_fire(x,y)
		add_fire(x,y)
		explosion(x,y)
	
	#bugged
	for i in range(2):
		create_POI()
	
func _process(delta):
	for x in len(fire_grid):
		for y in len(fire_grid[0]):
			if fire_grid[x][y] == 2:
				spread_fire(x,y)
	fire_clock+=delta
	if fire_clock > last_fire_time+2:
		last_fire_time=fire_clock
		create_fire()
			
	if safe_victim_count >= 5:
		win = true
		game_over_screen.get_node("WinLabel").visible = true
	if burned_victim_count >= 5 or break_count > BREAK_LIMIT:
		win = false
		game_over_screen.get_node("LoseLabel").visible = true
	
	if POI_count < 2:
		create_POI()
	
	#replace both of these with tree exiting
	for victim_id in safe_outside_victims.keys().duplicate():
		var victim = safe_outside_victims[victim_id]
		if victim.held == false:
			safe_outside_victims.erase(victim_id)
			victims.erase(victim_id)
			victim.queue_free()
			POI_count -=1
			safe_victim_count +=1
			scores.get_node("CiviliansSaved").text = "Civilians\nSaved\n%d" % safe_victim_count
			print(victims)
	
	#replace both of these with tree exiting
	for victim_id in victims.keys().duplicate():
		var victim = victims[victim_id]
		var my_fire_tile = pos_to_grid(victim.global_position.x, victim.global_position.y)
		if my_fire_tile && fire_grid[my_fire_tile.x][my_fire_tile.y] == 2:
			victim.destroyed = true
			victims.erase(victim_id)
			victim.queue_free()
			burned_victim_count+=1
			scores.get_node("CiviliansLost").text = "Civilians\nLost\n%d" % burned_victim_count
			POI_count -=1


func pos_to_grid(x,y):
	var my_fire_tile = Vector2i(floor(x/96)-1, floor(y/96)-1)
	if my_fire_tile.x < GRID_WIDTH and my_fire_tile.x >= 0 and my_fire_tile.y < GRID_HEIGHT and my_fire_tile.y >=0:
		return my_fire_tile
	else:
		return null

func create_POI():
	var xs
	if POI_count % 2 == 0:
		xs = [0,1,2,3]
	else:
		xs = [6,7,8,9]
	var ys = [0,1,2,3,4,5]
	var x = xs.pick_random()
	var y = ys.pick_random()
	while fire_grid[x][y] != 0 and POI_grid[x][y] != 1:
		x = xs.pick_random()
		y = ys.pick_random()
	POI_grid[x][y] = 1
	POI_count +=1
	POI_overlay.set_cell(Vector2i(x,y),0,POI_TILE_ATLAS_COORDS)
	#just for now auto reveal POI
	reveal_POI(x,y)
		

func create_fire():
	var xs = [0,1,2,3,6,7,8,9]
	var ys = [0,1,2,3,4,5]
	var x = xs.pick_random()
	var y = ys.pick_random()
	#print("place fire on: " + str(x) +", " + str(y))
	add_fire(x,y)
	
	# Logic to propagate fire each frame or time step
	pass

func spread_fire(x,y):
	for i in len(directions):
		var new_tile_x = directions[i][0]+x
		var new_tile_y = directions[i][1]+y
		if 0 <= new_tile_x and new_tile_x < GRID_WIDTH and 0 <= new_tile_y and new_tile_y < GRID_HEIGHT:
			if board.wall_grid[x][y][i] == 0 or board.wall_grid[x][y][i] == 10 or board.wall_grid[x][y][i] == 11:
				var this_tile_soaking = false
				for player in soaking.keys():
					if soaking[player][0] == new_tile_x and soaking[player][1] == new_tile_y:
						this_tile_soaking = true
				if !this_tile_soaking:
					if fire_grid[new_tile_x][new_tile_y] == 1:
						smoke_overlay.set_cell(Vector2i(new_tile_x, new_tile_y), -1)
						fire_overlay.set_cell(Vector2i(new_tile_x, new_tile_y), 1,FIRE_TILE_ATLAS_COORDS)
						fire_grid[new_tile_x][new_tile_y] = 2

func add_fire(x, y):
	if x != 4 and x != 5:
		if x < 0 or x >= GRID_WIDTH or y < 0 or y >= GRID_HEIGHT:
			return # out of bounds
		if fire_grid[x][y] == 0:
			print("creating smoke")
			#print("placing smoke at: " + str(x) + ", " + str(y))
			smoke_overlay.set_cell(Vector2i(x, y), 0,SMOKE_TILE_ATLAS_COORDS)
			fire_grid[x][y] = 1
			return
		if fire_grid[x][y] == 1:
			#print("placing fire at: " + str(x) + ", " + str(y))
			smoke_overlay.set_cell(Vector2i(x, y), -1)
			fire_overlay.set_cell(Vector2i(x, y), 1,FIRE_TILE_ATLAS_COORDS)
			fire_grid[x][y] = 2
			return
		if fire_grid[x][y] == 2:
			explosion(x,y)

func explosion(x, y):
	for dir in range(len(directions)):
		var cx = x
		var cy = y

		while true:
			if not damage_wall(cx, cy, dir):
				break

			var nx = cx + directions[dir][0]
			var ny = cy + directions[dir][1]

			if nx < 0 or nx >= GRID_WIDTH or ny < 0 or ny >= GRID_HEIGHT:
				break

			if fire_grid[nx][ny] == 2:
				cx = nx
				cy = ny

			fire_grid[nx][ny] = 2
			fire_overlay.set_cell(Vector2i(nx, ny), 1, FIRE_TILE_ATLAS_COORDS)
			break

func damage_wall(x, y, dir):
	var wall = board.wall_grid[x][y][dir]

	if wall == 0:
		return true

	var nx = x + directions[dir][0]
	var ny = y + directions[dir][1]
	var opposite = (dir + 2) % 4

	if wall == 2:
		board.wall_grid[x][y][dir] = 1
		if in_bounds(nx, ny):
			board.wall_grid[nx][ny][opposite] = 1
		wall_overlay.create_wall(x, y)
		break_count += 1
		scores.get_node("StructureStability").text = "Structure\nStabillity\n%d" % (BREAK_LIMIT-break_count)
		return false

	if wall == 1:
		board.wall_grid[x][y][dir] = 10
		if in_bounds(nx, ny):
			board.wall_grid[nx][ny][opposite] = 10
		wall_overlay.create_wall(x, y)
		break_count += 1
		scores.get_node("StructureStability").text = "Structure\nStabillity\n%d" % (BREAK_LIMIT-break_count)
		return false

	if wall == 5:
		board.wall_grid[x][y][dir] = 10
		if in_bounds(nx, ny):
			board.wall_grid[nx][ny][opposite] = 10
		wall_overlay.create_wall(x, y)
		break_count += 1
		scores.get_node("StructureStability").text = "Structure\nStabillity\n%d" % (BREAK_LIMIT-break_count)
		return false

	if wall == 3 or wall == 4:
		print("window or door should break")
		board.wall_grid[x][y][dir] = 11
		if in_bounds(nx, ny):
			board.wall_grid[nx][ny][opposite] = 11
		wall_overlay.create_wall(x, y)
		return false

	return true

func in_bounds(x, y):
	return x >= 0 and x < GRID_WIDTH and y >= 0 and y < GRID_HEIGHT

func remove_fire(x, y):
	if x < 0 or x >= GRID_WIDTH or y < 0 or y >= GRID_HEIGHT:
		return
	if fire_grid[x][y] == 0:
		return
	elif fire_grid[x][y] == 1:
		smoke_overlay.set_cell(Vector2i(x, y), -1)
		fire_grid[x][y] = 0
	elif fire_grid[x][y] == 2:
		fire_overlay.set_cell(Vector2i(x,y),-1)
		smoke_overlay.set_cell(Vector2i(x, y), 0, SMOKE_TILE_ATLAS_COORDS)
		fire_grid[x][y] = 1
		
#possible bug with top left corner
func reveal_POI(x,y):
	#need to add blanks logic
	POI_grid[x][y] = 0
	var victim = victim_scene.instantiate()
	victim.victim_id = victim_ids
	victims[victim.victim_id] = victim
	victim_ids+=1
	# i don't ike this, i think firemanager should handle changing pos to coord
	add_child(victim)
	victim.tree_exited.connect(_on_victim_removed)
	victim.global_position = Vector2i((x+1.5)*96,(y+1.5)*96)
	POI_overlay.set_cell(Vector2i(x,y),-1)

func remove_victim(x,y):
	if POI_grid[x][y] > 2:
		POI_grid[x][y] -= 1
	else:
		POI_grid[x][y] = 0
		POI_overlay.set_cell(Vector2i(x,y),0,VICTIM_TILE_ATLAS_COORDS)
	POI_count -= 1
	
	# Extinguish fire

func _on_victim_removed():
	print("victim_removed")
	for player in players.player_list:
		if player.holding_victim and get_node(player.grab_joint.node_b) == null:
			player.grab_joint.node_b = ""
			player.holding_victim = false

func _on_safe_outside_body_entered(body: Node2D) -> void:
	print("something outside")
	if body is Victim:
		print("victim brought outside")
		safe_outside_victims[body.victim_id] = body


func _on_safe_outside_body_exited(body: Node2D) -> void:
	if body is Victim:
		safe_outside_victims.erase(body.victim_id)
