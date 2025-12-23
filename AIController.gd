extends Node

@export var player: CharacterBody2D
@export var ball: RigidBody2D
@export var target_goal: Area2D
@export var own_goal: Area2D
@export var difficulty := 0.8  # 0.0 to 1.0, higher is smarter

var reaction_time := 0.15
var time_since_last_update := 0.0
var current_decision := Vector2.ZERO
var should_jump := false

func _physics_process(delta):
	if not player or not ball or not player.is_physics_processing():
		return
	
	time_since_last_update += delta
	
	# Update AI decision periodically for more natural movement
	var adjusted_reaction = reaction_time * (1.0 - difficulty * 0.5)
	if time_since_last_update >= adjusted_reaction:
		time_since_last_update = 0.0
		make_decision()

func predict_ball_position(time_ahead: float) -> Vector2:
	# Predict where the ball will be based on current velocity
	var predicted_pos = ball.global_position + ball.linear_velocity * time_ahead
	# Simple gravity prediction
	predicted_pos.y += 0.5 * ball.gravity_scale * 980 * time_ahead * time_ahead
	return predicted_pos

func make_decision():
	var player_pos = player.global_position
	var ball_pos = ball.global_position
	var ball_velocity = ball.linear_velocity
	
	# Calculate distances
	var distance_to_ball = player_pos.distance_to(ball_pos)
	var goal_pos = target_goal.global_position if target_goal else Vector2(1250, 580)
	var own_goal_pos = own_goal.global_position if own_goal else Vector2(30, 580)
	
	# Determine game state
	var ball_heading_to_own_goal = false
	var ball_heading_to_target_goal = false
	
	if ball_velocity.length() > 50:
		var direction_to_own_goal = (own_goal_pos - ball_pos).normalized()
		var direction_to_target_goal = (goal_pos - ball_pos).normalized()
		var ball_direction = ball_velocity.normalized()
		
		ball_heading_to_own_goal = direction_to_own_goal.dot(ball_direction) > 0.6
		ball_heading_to_target_goal = direction_to_target_goal.dot(ball_direction) > 0.4
	
	# Strategic decision making
	var ball_distance_to_own_goal = ball_pos.distance_to(own_goal_pos)
	var ball_distance_to_target_goal = ball_pos.distance_to(goal_pos)
	
	# Determine if we should defend (only when ball is really threatening)
	var critical_defense = ball_heading_to_own_goal and ball_distance_to_own_goal < 400 and distance_to_ball < 350
	
	# If critical defense needed
	if critical_defense:
		# DEFEND: Get between ball and own goal
		var defend_pos = ball_pos + (own_goal_pos - ball_pos).normalized() * 80
		
		if defend_pos.x < player_pos.x - 30:
			current_decision.x = -1.0
		elif defend_pos.x > player_pos.x + 30:
			current_decision.x = 1.0
		else:
			current_decision.x = 0.0
		
		# Jump to intercept dangerous balls
		should_jump = false
		if player.is_on_floor() and distance_to_ball < 200:
			if ball_pos.y < player_pos.y and abs(ball_pos.x - player_pos.x) < 100:
				should_jump = true
	
	elif distance_to_ball < 300 or ball_distance_to_target_goal < ball_distance_to_own_goal:
		# ATTACK: Go for the ball when it's close OR when it's in offensive territory
		var direction_to_goal = (goal_pos - ball_pos).normalized()
		
		# Position to kick ball towards goal
		var approach_angle = -direction_to_goal.x * 80
		var target_x = ball_pos.x + approach_angle
		
		if target_x < player_pos.x - 25:
			current_decision.x = -1.0
		elif target_x > player_pos.x + 25:
			current_decision.x = 1.0
		else:
			current_decision.x = 0.0
		
		# Smart jumping for attacking
		should_jump = false
		if player.is_on_floor():
			# Jump if ball is elevated
			if ball_pos.y < player_pos.y - 40 and distance_to_ball < 150:
				should_jump = true
			# Jump over ball to get better angle sometimes
			elif distance_to_ball < 60 and abs(ball_pos.y - player_pos.y) < 40:
				if randf() < difficulty * 0.3:
					should_jump = true
	
	else:
		# POSITION: Move to strategic defensive position
		var defensive_x = (own_goal_pos.x + ball_pos.x) / 2
		var ideal_x = clamp(defensive_x, own_goal_pos.x + 150, own_goal_pos.x + 400)
		
		if ideal_x < player_pos.x - 40:
			current_decision.x = -1.0
		elif ideal_x > player_pos.x + 40:
			current_decision.x = 1.0
		else:
			current_decision.x = 0.0
		
		# Occasional positioning jumps
		should_jump = false
		if player.is_on_floor() and randf() < 0.01:
			should_jump = true

func get_move_input() -> float:
	return current_decision.x

func get_jump_input() -> bool:
	return should_jump
