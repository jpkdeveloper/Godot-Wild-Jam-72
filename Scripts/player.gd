class_name Player
extends CharacterBody3D

const SPEED = 5.0
const MOUSE_SENSITIVITY = 0.05

var camera
var rotation_helper
var facing_dir: MapUtility.Direction
var mouse_rotation: bool = false

var current_grid_location: Vector3i = Vector3i.ZERO

func _ready():
	camera = $RotationHelper/Camera
	rotation_helper = $RotationHelper
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	facing_dir = MapUtility.Direction.South
	look_at(position + MapUtility.direction_vectors[facing_dir], Vector3.UP)
	var new_pos: Vector3 = Vector3(position.x, 0, position.z)
	current_grid_location = GameManager.current_level.grid.world_to_grid_index(new_pos)

func _physics_process(delta):
	pass

func _input(event):
	if event is InputEventMouseButton and Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
		# Re-capture mouse when the window is clicked
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		return

	if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
		# Ignore all other input if the mouse is not captured
		return

	if event is InputEventKey:
		if Input.is_action_just_pressed("ui_cancel"):
			# Free the cursor
			if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
				Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	# Handle mouse movement
	if event is InputEventMouseMotion:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			rotation_helper.rotate_x(deg_to_rad(event.relative.y * MOUSE_SENSITIVITY * -1))

			self.rotate_y(deg_to_rad(event.relative.x * MOUSE_SENSITIVITY * -1))
			if not mouse_rotation:
				if facing_dir == MapUtility.Direction.North:
					self.rotation.y = clamp(self.rotation.y, -0.75, 0.75)
				elif facing_dir == MapUtility.Direction.East:
					self.rotation.y = clamp(self.rotation.y, -2.25, -0.75)
				elif facing_dir == MapUtility.Direction.West:
					self.rotation.y = clamp(self.rotation.y, 0.75, 2.25)
				else:
					var rot = clamp(abs(self.rotation.y), 2.25, 3.15)
					if self.rotation.y < 0:
						rot *= -1
					self.rotation.y = rot

			var camera_rot = rotation_helper.rotation_degrees
			camera_rot.x = clamp(camera_rot.x, -45, 45)
			rotation_helper.rotation_degrees = camera_rot

			if mouse_rotation:
				# Update the direction we're facing
				facing_dir = _get_facing_dir()

	if Input.is_action_just_pressed("Up"):
		var new_pos: Vector3 = position + (MapUtility.direction_vectors[facing_dir] * MapUtility.CELL_SIZE)
		var local_pos = Vector3(new_pos.x, 0, new_pos.z)
		var map_pos = GameManager.current_level.map.grid_map_floor.local_to_map(local_pos);

		if(GameManager.current_level.map.grid_map_floor.get_cell_item_orientation(map_pos) != -1):
			position = new_pos
			current_grid_location = map_pos

	elif Input.is_action_just_pressed("Down"):
		var new_pos: Vector3 = position + (-MapUtility.direction_vectors[facing_dir] * MapUtility.CELL_SIZE)
		var local_pos = Vector3(new_pos.x, 0, new_pos.z)
		var map_pos = GameManager.current_level.map.grid_map_floor.local_to_map(local_pos);

		if(GameManager.current_level.map.grid_map_floor.get_cell_item_orientation(map_pos) != -1):
			position = new_pos
			current_grid_location = map_pos

	elif Input.is_action_just_pressed("Left"):
		if mouse_rotation:
			pass
		else:
			facing_dir = MapUtility.left_direction(facing_dir)
			look_at(position + MapUtility.direction_vectors[facing_dir], Vector3.UP)

	elif Input.is_action_just_pressed("Right"):
		if mouse_rotation:
			pass
		else:
			facing_dir = MapUtility.right_direction(facing_dir)
			look_at(position + MapUtility.direction_vectors[facing_dir], Vector3.UP)

func _move_in_dir(dir: MapUtility.Direction):
	var new_pos: Vector3 = position + (-MapUtility.direction_vectors[dir] * MapUtility.CELL_SIZE)
	var local_pos = Vector3(new_pos.x, 0, new_pos.z)
	var map_pos = GameManager.current_level.map.grid_map_floor.local_to_map(local_pos);
	if(GameManager.current_level.map.grid_map_floor.get_cell_item_orientation(map_pos) != -1):
		position = new_pos
		current_grid_location = map_pos

func _get_facing_dir():
	if self.rotation.y < 0.75 and self.rotation.y >= -0.75:
		return MapUtility.Direction.North
	elif self.rotation.y < -0.75 and self.rotation.y >= -2.25:
		return MapUtility.Direction.East
	elif self.rotation.y < 2.25 and self.rotation.y >= 0.75:
		return MapUtility.Direction.West
	else:
		return MapUtility.Direction.South
