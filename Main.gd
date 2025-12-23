extends Node2D

var player1_score := 0
var player2_score := 0
var winning_score := 5
var game_over := false
var goals_enabled := true
var countdown_active := false
var countdown_time := 3

var player1_start_pos: Vector2
var player2_start_pos: Vector2
var ball_start_pos: Vector2

@onready var score_label = $UI/ScoreLabel
@onready var game_over_label = $UI/GameOverLabel
@onready var restart_label = $UI/RestartLabel
@onready var countdown_label = $UI/CountdownLabel
@onready var player1 = $Player1
@onready var player2 = $Player2
@onready var ball = $Ball
@onready var reset_timer = $ResetTimer
@onready var countdown_timer = $CountdownTimer
@onready var goal_sound = $GoalSound
@onready var start_sound = $StartSound
@onready var win_sound = $WinSound

func _ready():
	# Store initial positions from the scene
	player1_start_pos = player1.global_position
	player2_start_pos = player2.global_position
	ball_start_pos = ball.global_position
	
	# Setup AI if in single player mode
	if GameManager.game_mode == GameManager.GameMode.SINGLE_PLAYER:
		player2.is_ai = true
		var ai = Node.new()
		ai.set_script(load("res://AIController.gd"))
		ai.player = player2
		ai.ball = ball
		ai.target_goal = $Goal1
		ai.own_goal = $Goal2
		ai.difficulty = 0.85
		player2.ai_controller = ai
		add_child(ai)
	
	update_score_display()
	start_countdown()

func _on_goal_scored(scorer_id):
	if game_over or not goals_enabled:
		return
	
	goals_enabled = false
	
	# Freeze the ball immediately using call_deferred to avoid physics conflicts
	call_deferred("freeze_ball")
	
	if goal_sound.stream:
		goal_sound.play()
	
	if scorer_id == 1:
		player1_score += 1
	else:
		player2_score += 1
	
	update_score_display()
	
	# Check for win condition
	if player1_score >= winning_score:
		end_game(1)
	elif player2_score >= winning_score:
		end_game(2)
	else:
		# Reset after a short delay
		reset_timer.start()

func update_score_display():
	score_label.text = "Player 1: %d  -  Player 2: %d" % [player1_score, player2_score]

func start_countdown():
	countdown_active = true
	countdown_time = 3
	goals_enabled = false
	
	# Disable player controls
	player1.set_physics_process(false)
	player2.set_physics_process(false)
	
	# Freeze ball
	call_deferred("freeze_ball")
	
	# Start countdown
	countdown_label.visible = true
	update_countdown_display()
	countdown_timer.start()

func update_countdown_display():
	if countdown_time > 0:
		countdown_label.text = str(countdown_time)
	else:
		countdown_label.text = "GO!"

func _on_countdown_timer_timeout():
	if countdown_time > 0:
		countdown_time -= 1
		update_countdown_display()
	else:
		# Countdown finished
		countdown_active = false
		countdown_label.visible = false
		goals_enabled = true
		
		# Play start sound for GO!
		if start_sound.stream:
			start_sound.play()
		
		# Enable player controls
		player1.set_physics_process(true)
		player2.set_physics_process(true)
		
		# Unfreeze ball
		ball.call_deferred("set", "freeze", false)
		
		countdown_timer.stop()

func freeze_ball():
	ball.freeze = true

func reset_positions():
	# Reset player positions and velocities
	player1.global_position = player1_start_pos
	player1.velocity = Vector2.ZERO
	player2.global_position = player2_start_pos
	player2.velocity = Vector2.ZERO
	
	# Reset ball position and velocity (RigidBody2D uses linear_velocity)
	PhysicsServer2D.body_set_state(ball.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, Transform2D(0.0, ball_start_pos))
	PhysicsServer2D.body_set_state(ball.get_rid(), PhysicsServer2D.BODY_STATE_LINEAR_VELOCITY, Vector2.ZERO)
	PhysicsServer2D.body_set_state(ball.get_rid(), PhysicsServer2D.BODY_STATE_ANGULAR_VELOCITY, 0.0)

	
	# Start countdown
	start_countdown()

func _on_reset_timer_timeout():
	reset_positions()

func end_game(winner_id):
	game_over = true
	game_over_label.text = "Player %d Wins!" % winner_id
	if win_sound.stream:
		win_sound.play()
	
	game_over_label.visible = true
	restart_label.visible = true
	
	# Disable player controls
	player1.set_physics_process(false)
	player2.set_physics_process(false)

func _process(_delta):
	if game_over and Input.is_action_just_pressed("ui_accept"):
		get_tree().reload_current_scene()

func _input(event):
	if game_over and event is InputEventKey:
		if event.pressed and event.keycode == KEY_R:
			get_tree().reload_current_scene()


func _on_goal_sound_finished() -> void:
	pass # Replace with function body.
