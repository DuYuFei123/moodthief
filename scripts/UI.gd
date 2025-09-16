extends Control

var player_ref: Node2D

func _ready():
	player_ref = get_tree().get_first_node_in_group("player")

func _process(_delta):
	update_ui()

func update_ui():
	if not player_ref:
		return
		
	var status_text = "Controls:\n"
	status_text += "WASD/Arrow Keys - Move\n"
	status_text += "E - Copy Emotion (近距离)\n"
	status_text += "R - Release Emotion (近距离)\n" 
	status_text += "Space - Hide (需要障碍物掩护)\n\n"
	status_text += "躲藏点: 墙后/桌子后/绿色方块\n"
	status_text += "⚠️ 碰到NPC会重新开始!\n\n"
	
	if player_ref.copied_emotion != "":
		status_text += "Copied Emotion: " + str(player_ref.copied_emotion) + "\n"
	else:
		status_text += "No emotion copied\n"
		
	status_text += "Hiding: " + ("Yes" if player_ref.is_hiding else "No") + "\n"
	
	$Label.text = status_text
