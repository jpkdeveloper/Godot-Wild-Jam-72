extends CharacterBody3D

const SPEED = 5.0
const MOUSE_SENSITIVITY = 0.05

var camera
var rotation_helper
var facing_dir : Map.Direction

func _ready():
	camera = $RotationHelper/Camera
	rotation_helper = $RotationHelper
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	facing_dir = _get_facing_dir()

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

			var camera_rot = rotation_helper.rotation_degrees
			camera_rot.x = clamp(camera_rot.x, -70, 70)
			rotation_helper.rotation_degrees = camera_rot

			# Update the direction we're facing
			facing_dir = _get_facing_dir()

func _get_facing_dir():
	if self.rotation.y < 0.75 and self.rotation.y >= -0.75:
		return Map.Direction.North
	elif self.rotation.y < -0.75 and self.rotation.y >= -2.25:
		return Map.Direction.East
	elif self.rotation.y < -2.25 or self.rotation.y >= 2.25:
		return Map.Direction.South
	else:
		return Map.Direction.West
