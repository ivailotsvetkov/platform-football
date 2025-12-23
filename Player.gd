extends CharacterBody2D

@export var player_number := 1
@export var move_speed := 300.0
@export var jump_velocity := -600.0
@export var kick_force := 500.0
@export var player_color := Color.WHITE
@export var is_ai := false

var gravity = 1500.0
var ai_controller: Node = null

func _ready():
	# Apply color to visuals
	$Visuals/Body.color = player_color
	$Visuals/Head.modulate = player_color

func _physics_process(delta):
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# Get input based on player type (AI or human)
	var direction = 0.0
	var jump_pressed = false
	
	if is_ai and ai_controller:
		# AI control
		direction = ai_controller.get_move_input()
		jump_pressed = ai_controller.get_jump_input()
	else:
		# Human control
		var input_left = ""
		var input_right = ""
		var input_jump = ""
		
		if player_number == 1:
			input_left = "player2_left"
			input_right = "player2_right"
			input_jump = "player2_jump"
		else:
			input_left = "ui_left"
			input_right = "ui_right"
			input_jump = "ui_up"
		
		if Input.is_action_pressed(input_left):
			direction = -1.0
		elif Input.is_action_pressed(input_right):
			direction = 1.0
		
		jump_pressed = Input.is_action_just_pressed(input_jump)
	
	velocity.x = direction * move_speed
	
	# Handle jump
	if jump_pressed and is_on_floor():
		velocity.y = jump_velocity
	
	move_and_slide()
	
	# Check for ball collision to kick it
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider and collider.is_in_group("ball"):
			var kick_direction = (collider.global_position - global_position).normalized()
			# Add upward bounce component
			kick_direction.y -= 0.5
			kick_direction = kick_direction.normalized()
			collider.apply_kick(kick_direction * kick_force)
			
			# Play kick sound
			if $KickSound.stream:
				$KickSound.play()
