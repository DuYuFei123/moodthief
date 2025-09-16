extends CharacterBody2D

const SPEED = 300.0
var is_hiding = false
var copied_emotion = ""

signal emotion_copied(emotion_type)
signal emotion_released(target_npc, emotion_type)

func _ready():
	pass

func _physics_process(_delta):
	handle_movement()
	handle_input()
	check_auto_unhide()
	
	move_and_slide()
	
	check_npc_collision()

func handle_movement():
	var input_direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	if input_direction != Vector2.ZERO:
		velocity = input_direction * SPEED
	else:
		velocity = velocity.move_toward(Vector2.ZERO, SPEED)

func handle_input():
	if Input.is_action_just_pressed("copy_emotion"):
		try_copy_emotion()
	
	if Input.is_action_just_pressed("release_emotion"):
		try_release_emotion()
	
	if Input.is_action_just_pressed("hide"):
		toggle_hiding()

func try_copy_emotion():
	var nearby_npcs = get_nearby_npcs()
	if nearby_npcs.size() > 0:
		var target_npc = nearby_npcs[0]
		if target_npc.has_method("get_current_emotion"):
			var emotion_int = target_npc.get_current_emotion()
			copied_emotion = str(emotion_int)
			print("Copied emotion: ", copied_emotion)
			emotion_copied.emit(copied_emotion)

func try_release_emotion():
	if copied_emotion == "":
		return
		
	var nearby_npcs = get_nearby_npcs()
	if nearby_npcs.size() > 0:
		var target_npc = nearby_npcs[0]
		if target_npc.has_method("add_emotion"):
			var emotion_int = int(copied_emotion)
			target_npc.add_emotion(emotion_int)
			print("Released emotion: ", copied_emotion, " to ", target_npc.name)
			emotion_released.emit(target_npc, copied_emotion)
			copied_emotion = ""

func get_nearby_npcs():
	var nearby_npcs = []
	
	var bodies = get_tree().get_nodes_in_group("npcs")
	for body in bodies:
		if global_position.distance_to(body.global_position) < 100:
			nearby_npcs.append(body)
	
	return nearby_npcs

func toggle_hiding():
	# 检查是否靠近可躲藏的障碍物
	if can_hide_here():
		is_hiding = not is_hiding
		modulate.a = 0.5 if is_hiding else 1.0
		print("Hiding: ", is_hiding)
		
		# 如果开始躲藏，让所有追逐的NPC恢复巡逻状态
		if is_hiding:
			reset_npc_states()
	else:
		print("No hiding spot nearby!")

func can_hide_here():
	# 检查周围是否有障碍物可以躲藏
	var space_state = get_world_2d().direct_space_state
	var check_distance = 50.0
	
	# 检查四个方向是否有障碍物
	var directions = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
	
	for direction in directions:
		var query = PhysicsRayQueryParameters2D.create(
			global_position, 
			global_position + direction * check_distance
		)
		query.exclude = [self]
		var result = space_state.intersect_ray(query)
		
		# 如果某个方向有障碍物，检查是否可以躲藏
		if not result.is_empty():
			var collider = result.collider
			if collider:
				var parent = collider.get_parent()
				if parent:
					# 检查是否是可躲藏的物体
					if parent.name in ["Walls", "Table1", "Table2", "Pillar"] or collider.is_in_group("hiding_spots"):
						return true
	
	# 检查是否靠近标记的躲藏点
	var hiding_spots = get_tree().get_nodes_in_group("hiding_spots")
	for spot in hiding_spots:
		if global_position.distance_to(spot.global_position) < 80:
			return true
			
	return false

func reset_npc_states():
	# 让所有NPC恢复巡逻状态
	var npcs = get_tree().get_nodes_in_group("npcs")
	for npc in npcs:
		if npc.has_method("return_to_patrol"):
			npc.return_to_patrol()

func check_auto_unhide():
	# 如果玩家正在躲藏，检查是否还在掩体附近
	if is_hiding:
		if not can_hide_here():
			is_hiding = false
			modulate.a = 1.0
			print("Auto-unhide: left hiding spot")

func check_npc_collision():
	# 检查与NPC的碰撞
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		
		if collider and collider.is_in_group("npcs"):
			print("Caught by ", collider.name, "! Game Over!")
			restart_game()

func restart_game():
	# 重置玩家状态
	is_hiding = false
	copied_emotion = ""
	modulate.a = 1.0
	
	# 重置玩家位置到起始点
	global_position = Vector2(0, 200)
	velocity = Vector2.ZERO
	
	# 重置所有NPC状态
	var npcs = get_tree().get_nodes_in_group("npcs")
	for npc in npcs:
		if npc.has_method("reset_to_initial_state"):
			npc.reset_to_initial_state()
	
	print("Game restarted!")

func is_player_hiding():
	return is_hiding
