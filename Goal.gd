extends Area2D

@export var player_id := 1  # Which player owns this goal (1 or 2)

signal goal_scored(scorer_id)

func _on_body_entered(body):
	if body.is_in_group("ball"):
		# The OTHER player scores when ball enters this goal
		var scorer_id = 2 if player_id == 1 else 1
		goal_scored.emit(scorer_id)
