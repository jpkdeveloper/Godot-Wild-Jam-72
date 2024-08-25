class_name Player
extends Entity

const MOUSE_SENSITIVITY: float = 0.05
const SPEED: float = 13.0
const MOVEMENT_STOPPING_DISTANCE: float = 0.025

var camera: Camera3D
var rotation_helper: Node3D
var facing_dir: MapUtility.Direction

var current_grid_location: Vector3i

var target_position: Vector3
var target_grid_pos: Vector3i

var spellbook_enabled: bool = true

var pitch: float = 0.0
var yaw: float = 0.0

@export var spellbook: SpellBook
@export var staff: Staff
@export var mouse_sensitivity: float = 0.1
@export var animation_player: AnimationPlayer
@export var animation_tree: AnimationTree
@export var health_bar: ProgressBar
@export var mana_bar: ProgressBar

func _ready() -> void:
	super()
	camera = $RotationHelper/Camera
	rotation_helper = $RotationHelper
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	facing_dir = MapUtility.Direction.South
	look_at(position + MapUtility.direction_vectors[facing_dir], Vector3.UP)
	health_bar.max_value = _default_health
	health_bar.value = _default_health

	var new_pos: Vector3 = Vector3(position.x, 0, position.z)
	current_grid_location = GameManager.current_level.grid.world_to_grid_index(new_pos)
	# TODO: Figure out why get_grid_cell fails here
	var cell: GridCell = GameManager.current_level.grid.get_grid_cell(current_grid_location.x, current_grid_location.z)
	cell.occupied = true

func _physics_process(delta: float) -> void:
	super(delta)
	if _movement_state == Entity.MovementState.Moving:
		if GameManager.current_level.grid.world_to_grid_index(position) != current_grid_location:
			var cell: GridCell = GameManager.current_level.grid.get_grid_cell(current_grid_location.x, current_grid_location.z)
			cell.occupied = false
			#print("Player moved from %s to %s" % [str(current_grid_location), str(target_grid_pos)])
			current_grid_location = target_grid_pos
			#print(current_grid_location)
		if position.distance_to(target_position) > MOVEMENT_STOPPING_DISTANCE:
			position = position.move_toward(target_position, SPEED * delta)
		else:
			_movement_state = Entity.MovementState.None
			current_grid_location = target_grid_pos

	elif _movement_state == Entity.MovementState.Rotating:
		var target_dir: Vector3 = MapUtility.direction_vectors[facing_dir]
		if((-basis.z).dot(target_dir) >= 1.0 - 0.01):
			look_at(position + MapUtility.direction_vectors[facing_dir], Vector3.UP)
			_movement_state = Entity.MovementState.None
		else:
			var target_quat: Quaternion = basis.looking_at(target_dir)
			var current_quat: Quaternion = basis.get_rotation_quaternion()
			global_transform.basis = Basis(SpatialUtility.rotate_towards(current_quat, target_quat, SPEED * delta))


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
		# Re-capture mouse when the window is clicked
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		return

	if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
		# Ignore all other input if the mouse is not captured
		pass

	if event is InputEventKey:
		if Input.is_action_just_pressed("ui_cancel"):
			# Free the cursor
			if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
				Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	# Handle mouse movement
	if event is InputEventMouseMotion:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:

			var mouse_delta: Vector2 = event.relative
			yaw -= mouse_delta.x * mouse_sensitivity
			yaw = clamp(yaw, -45, 45)
			pitch -= mouse_delta.y * mouse_sensitivity
			pitch = clamp(pitch, -45, 45)

			rotation_helper.rotation_degrees.x = pitch
			rotation_helper.rotation_degrees.y = yaw

			#rotation_helper.rotate_x(deg_to_rad(event.relative.y * MOUSE_SENSITIVITY * -1))

			#rotation_helper.rotate_y(deg_to_rad(event.relative.x * MOUSE_SENSITIVITY * -1))
			#if facing_dir == MapUtility.Direction.North:
				#self.rotation.y = clamp(self.rotation.y, -0.75, 0.75)
			#elif facing_dir == MapUtility.Direction.East:
				#self.rotation.y = clamp(self.rotation.y, -2.25, -0.75)
			#elif facing_dir == MapUtility.Direction.West:
				#self.rotation.y = clamp(self.rotation.y, 0.75, 2.25)
			#else:
				#var rot = clamp(abs(self.rotation.y), 2.25, 3.15)
				#if self.rotation.y < 0:
					#rot *= -1
				#self.rotation.y = rot

			#var camera_rot = rotation_helper.rotation_degrees
			#camera_rot.x = clamp(camera_rot.x, -45, 45)
			#camera_rot.y = clamp(camera_rot.y, -45, 45)
			#rotation_helper.rotation_degrees = camera_rot

	if(Input.is_action_just_pressed("Interact")):
		_interact()

	if(Input.is_action_just_pressed("Toggle_SpellBook")):
		if(spellbook_enabled):
			animation_tree.set("parameters/SpellBook_Transition/transition_request", "SpellBook_Disabled")
			spellbook_enabled = false
		else:
			animation_tree.set("parameters/SpellBook_Transition/transition_request", "SpellBook_Enabled")
			spellbook_enabled = true

	if _movement_state != Entity.MovementState.None:
		return

	if Input.is_action_pressed("Forwards"):
		_move_towards_dir(facing_dir)
	elif Input.is_action_pressed("Backwards"):
		_move_towards_dir(MapUtility.opposite_direction(facing_dir))
	elif Input.is_action_pressed("Strafe_Left"):
		_move_towards_dir(MapUtility.left_direction(facing_dir))
	elif Input.is_action_pressed("Strafe_Right"):
		_move_towards_dir(MapUtility.right_direction(facing_dir))
	elif Input.is_action_pressed("Rotate_Left"):
		facing_dir = MapUtility.left_direction(facing_dir)
		_movement_state = Entity.MovementState.Rotating
	elif Input.is_action_pressed("Rotate_Right"):
		facing_dir = MapUtility.right_direction(facing_dir)
		_movement_state = Entity.MovementState.Rotating


func _get_facing_dir() -> MapUtility.Direction:
	if self.rotation.y < 0.75 and self.rotation.y >= -0.75:
		return MapUtility.Direction.North
	elif self.rotation.y < -0.75 and self.rotation.y >= -2.25:
		return MapUtility.Direction.East
	elif self.rotation.y < 2.25 and self.rotation.y >= 0.75:
		return MapUtility.Direction.West
	else:
		return MapUtility.Direction.South

func _interact() -> void:
	var result: Dictionary = _try_raycast()
	if(result == null):
		return

func _try_raycast() -> Dictionary:
	var ray_origin: Vector3 = camera.project_ray_origin(get_viewport().get_mouse_position())
	var ray_direction: Vector3 = camera.project_ray_normal(get_viewport().get_mouse_position())

	var ray_length: float = 15.0
	var ray_end: Vector3 = ray_origin + ray_direction * ray_length

	var ray_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	ray_query.collide_with_areas = true
	ray_query.collide_with_bodies = true

	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var result: Dictionary = space_state.intersect_ray(ray_query)

	if result.size() > 0:
		#print("Ray hit at: ", result.position)
		#var mesh: Node3D = mesh_test.instantiate() as Node3D
		#mesh.position = result.position
		#get_tree().root.add_child(mesh)
		#print(result.collider)
		if(_raycast_is_within_cell(result.position)):
			if(result.collider is Door):
				var door: Door = result.collider as Door
				door.destroy()
			elif(result.collider is Rune):
				var rune: Rune = result.collider as Rune
				rune.toggle_rune()
			elif(result.collider is Staff):
				if(staff == self.staff):
					_cast_ability()

	return result

func _cast_ability() -> void:
	if(staff.try_cast_spell(self, current_grid_location, facing_dir, spellbook.get_active_rune_mask())):
		var state_machine: AnimationNodeStateMachinePlayback
		if(spellbook_enabled):
			state_machine = animation_tree["parameters/SpellBook_Enabled_FSM/playback"]
			state_machine.travel("Shoot_SpellBook_Open_Blend")
		else:
			state_machine = animation_tree["parameters/SpellBook_Disabled_FSM/playback"]
			state_machine.travel("Shoot_SpellBook_Close_Blend")

func _raycast_is_within_cell(hit_position: Vector3) -> bool:
	return abs(hit_position.x - position.x) <= MapUtility.CELL_SIZE / 2 && \
	abs(hit_position.y - position.y) <= MapUtility.CELL_SIZE && \
	abs(hit_position.z - position.z) <= MapUtility.CELL_SIZE / 2

func _move_towards_dir(dir: MapUtility.Direction) -> void:
	var next_index: Vector3i = GameManager.current_level.grid.get_next_index_from_dir(current_grid_location, dir)
	var grid_cell: GridCell = GameManager.current_level.grid.grid_dict.get(next_index, null)

	if(grid_cell != null && grid_cell.ground == true):
		var target_cell: GridCell = GameManager.current_level.grid.get_grid_cell(next_index.x, next_index.z)
		if target_cell.occupied:
			return

		var has_boundary: bool = GameManager.current_level.grid.check_boundary_from_dir(current_grid_location, dir)
		if has_boundary:
			return

		var new_pos: Vector3 = next_index * MapUtility.CELL_SIZE
		new_pos.x += MapUtility.CELL_SIZE / 2
		new_pos.z += MapUtility.CELL_SIZE / 2
		target_position = new_pos
		target_grid_pos = next_index
		target_cell.occupied = true
		_movement_state = Entity.MovementState.Moving

func add_health(amount: int) -> void:
	super(amount)
	health_bar.value = get_current_health()

func add_max_health(amount: int) -> void:
	super(amount)
	health_bar.max_value = get_max_health()

func reduce_health(amount: int) -> void:
	super(amount)
	health_bar.value = get_current_health()
