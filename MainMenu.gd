extends Control

func _on_two_player_button_pressed():
	GameManager.game_mode = GameManager.GameMode.TWO_PLAYER
	get_tree().change_scene_to_file("res://Main.tscn")

func _on_single_player_button_pressed():
	GameManager.game_mode = GameManager.GameMode.SINGLE_PLAYER
	get_tree().change_scene_to_file("res://Main.tscn")
