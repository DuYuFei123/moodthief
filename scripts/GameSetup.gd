extends Node

const NPC = preload("res://scripts/NPC.gd")

func _ready():
	setup_hiding_spots()
	setup_npcs()

func setup_hiding_spots():
	var spots = [
		get_node("../Room/HidingSpots/HidingSpot1"),
		get_node("../Room/HidingSpots/HidingSpot2")
	]
	for spot in spots:
		if spot:
			spot.add_to_group("hiding_spots")
			print("Added hiding spot: ", spot.name)

func setup_npcs():
	var npc1 = get_node("../NPC1")
	var npc2 = get_node("../NPC2") 
	var npc3 = get_node("../NPC3")
	
	if npc1:
		var initial_emotions = [NPC.EmotionType.ANGRY]
		npc1.emotions = initial_emotions
		npc1.patrol_points = [Vector2(-200, -50), Vector2(-100, -100), Vector2(-150, 0)]
		npc1.set_initial_state(npc1.global_position, initial_emotions)
	
	if npc2:
		var initial_emotions = [NPC.EmotionType.SLEEPY]
		npc2.emotions = initial_emotions
		npc2.patrol_points = [Vector2(100, -50), Vector2(200, -100), Vector2(150, 0)]
		npc2.set_initial_state(npc2.global_position, initial_emotions)
	
	if npc3:
		var initial_emotions = [NPC.EmotionType.CURIOUS]
		npc3.emotions = initial_emotions
		npc3.patrol_points = [Vector2(-50, -150), Vector2(50, -150), Vector2(0, -100)]
		npc3.set_initial_state(npc3.global_position, initial_emotions)
