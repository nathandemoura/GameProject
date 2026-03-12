extends TileMapLayer

@export var board_path : NodePath

var board

var FLOOR_ATLAS_COORDS = Vector2i(2,3)
var HOLE_ATLAS_COORDS = Vector2i(1,3)
var WALL_ATLAS_COORDS = Vector2i(2,0)
var WINDOW_ATLAS_COORDS = Vector2i(3,2)
var DOOR_ATLAS_COORDS = Vector2i(2,1)
#need to work on thin wall
var THIN_WALL_ATLAS_COORDS = WALL_ATLAS_COORDS


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	board = get_node(board_path)
	
	for x in range(board.GRID_WIDTH):
		for y in range(board.GRID_HEIGHT):
			create_wall(x,y)

#clean up this mess
func create_wall(x,y):
	for i in len(board.wall_grid[x][y]):
		var add_to_coords = []
		if i == 0:
			add_to_coords.append([0,0])
			add_to_coords.append([1,0])
			add_to_coords.append([2,0])
			add_to_coords.append([3,0])
		if i == 1:
			add_to_coords.append([3,0])
			add_to_coords.append([3,1])
			add_to_coords.append([3,2])
			add_to_coords.append([3,3])
		if i == 2:
			add_to_coords.append([0,3])
			add_to_coords.append([1,3])
			add_to_coords.append([2,3])
			add_to_coords.append([3,3])
		if i == 3:
			add_to_coords.append([0,0])
			add_to_coords.append([0,1])
			add_to_coords.append([0,2])
			add_to_coords.append([0,3])
		if board.wall_grid[x][y][i] != 0:
			set_cell(Vector2i(x*3+add_to_coords[0][0],y*3+add_to_coords[0][1]),1,WALL_ATLAS_COORDS)
			set_cell(Vector2i(x*3+add_to_coords[3][0],y*3+add_to_coords[3][1]),1,WALL_ATLAS_COORDS)
		if board.wall_grid[x][y][i] ==  1:
			set_cell(Vector2i(x*3+add_to_coords[1][0],y*3+add_to_coords[1][1]),1,HOLE_ATLAS_COORDS)
			set_cell(Vector2i(x*3+add_to_coords[2][0],y*3+add_to_coords[2][1]),1,HOLE_ATLAS_COORDS)
		if board.wall_grid[x][y][i] ==  2:
			set_cell(Vector2i(x*3+add_to_coords[1][0],y*3+add_to_coords[1][1]),1,WALL_ATLAS_COORDS)
			set_cell(Vector2i(x*3+add_to_coords[2][0],y*3+add_to_coords[2][1]),1,WALL_ATLAS_COORDS)
		elif board.wall_grid[x][y][i] ==  3:
			set_cell(Vector2i(x*3+add_to_coords[1][0],y*3+add_to_coords[1][1]),1,WINDOW_ATLAS_COORDS)
			set_cell(Vector2i(x*3+add_to_coords[2][0],y*3+add_to_coords[2][1]),1,WINDOW_ATLAS_COORDS)
		elif board.wall_grid[x][y][i] ==  4:
			set_cell(Vector2i(x*3+add_to_coords[1][0],y*3+add_to_coords[1][1]),1,DOOR_ATLAS_COORDS)
			set_cell(Vector2i(x*3+add_to_coords[2][0],y*3+add_to_coords[2][1]),1,DOOR_ATLAS_COORDS)
		elif board.wall_grid[x][y][i] ==  5:
			set_cell(Vector2i(x*3+add_to_coords[1][0],y*3+add_to_coords[1][1]),1,THIN_WALL_ATLAS_COORDS)
			set_cell(Vector2i(x*3+add_to_coords[2][0],y*3+add_to_coords[2][1]),1,THIN_WALL_ATLAS_COORDS)
		if board.wall_grid[x][y][i] == 10:
			set_cell(Vector2i(x*3+add_to_coords[1][0],y*3+add_to_coords[1][1]),1,FLOOR_ATLAS_COORDS)
			set_cell(Vector2i(x*3+add_to_coords[2][0],y*3+add_to_coords[2][1]),1,FLOOR_ATLAS_COORDS)
		if board.wall_grid[x][y][i] == 11:
			set_cell(Vector2i(x*3+add_to_coords[1][0],y*3+add_to_coords[1][1]),-1)
			set_cell(Vector2i(x*3+add_to_coords[2][0],y*3+add_to_coords[2][1]),-1)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
