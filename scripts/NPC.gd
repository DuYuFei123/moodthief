extends CharacterBody2D

enum EmotionType {
	ANGRY,
	SLEEPY, 
	CURIOUS,
	FEARFUL,
	EXCITED
}

enum State {
	PATROLLING,
	CHASING,
	INVESTIGATING,
	FLEEING
}

@export var patrol_points: Array = []
@export var detection_range: float = 150.0
@export var vision_angle: float = 60.0

var emotions: Array = []
var current_state: State = State.PATROLLING
var current_patrol_index: int = 0
var player_ref: Node2D
var original_speed: float = 100.0
var current_speed: float
var chase_timer: float = 0.0
var last_known_player_pos: Vector2
var lost_sight_timer: float = 0.0
var lost_sight_duration: float = 1.0
var hiding_timer: float = 0.0
var hiding_duration: float = 3.0
var player_was_hiding: bool = false
var gave_up_chase: bool = false
var cooldown_timer: float = 0.0
var cooldown_duration: float = 2.0
var initial_position: Vector2
var initial_emotions: Array

func _ready():
	add_to_group("npcs")
	player_ref = get_tree().get_first_node_in_group("player")
	current_speed = original_speed

func _physics_process(delta):
	update_behavior()
	move_based_on_state(delta)
	move_and_slide()

func add_emotion(emotion: EmotionType):
	if emotions.size() < 2 and emotion not in emotions:
		emotions.append(emotion)
		update_behavior()

func remove_emotion(emotion: EmotionType):
	emotions.erase(emotion)
	update_behavior()

func get_current_emotion():
	if emotions.size() > 0:
		return emotions[0]
	return EmotionType.CURIOUS

func update_behavior():
	current_speed = original_speed
	
	for emotion in emotions:
		match emotion:
			EmotionType.SLEEPY:
				current_speed *= 0.5
			EmotionType.ANGRY:
				current_speed *= 1.5
			EmotionType.EXCITED:
				current_speed *= 1.2

func move_based_on_state(delta):
	match current_state:
		State.PATROLLING:
			patrol_behavior(delta)
		State.CHASING:
			chase_behavior(delta)
		State.INVESTIGATING:
			investigate_behavior(delta)
		State.FLEEING:
			flee_behavior(delta)
	
	check_player_detection()

func patrol_behavior(delta):
	# 处理冷却时间
	if gave_up_chase:
		cooldown_timer += delta
		if cooldown_timer >= cooldown_duration:
			gave_up_chase = false
			cooldown_timer = 0.0
			print(name, " cooldown ended, can chase again")
	
	if patrol_points.size() == 0:
		return
		
	var target_point = patrol_points[current_patrol_index]
	var direction = (target_point - global_position).normalized()
	
	velocity = direction * current_speed
	
	if global_position.distance_to(target_point) < 20:
		current_patrol_index = (current_patrol_index + 1) % patrol_points.size()

func chase_behavior(delta):
	if not player_ref:
		current_state = State.PATROLLING
		return
	
	chase_timer += delta
	if chase_timer > 10.0:  # 增加总追逐时间
		current_state = State.PATROLLING
		chase_timer = 0.0
		lost_sight_timer = 0.0
		hiding_timer = 0.0
		return
	
	var player_is_hiding = player_ref.has_method("is_player_hiding") and player_ref.is_player_hiding()
	var has_sight = has_line_of_sight_to_player()
	
	# 检查玩家是否开始躲藏
	if player_is_hiding and not player_was_hiding:
		player_was_hiding = true
		hiding_timer = 0.0
		print(name, " player started hiding, starting timer")
	elif not player_is_hiding and player_was_hiding:
		player_was_hiding = false
		print(name, " player stopped hiding")
	
	# 如果玩家在躲藏
	if player_is_hiding:
		hiding_timer += delta
		velocity = Vector2.ZERO
		print(name, " waiting for player to come out... ", hiding_timer)
		
		if hiding_timer >= hiding_duration:
			print(name, " player hid too long, giving up")
			current_state = State.PATROLLING
			chase_timer = 0.0
			lost_sight_timer = 0.0
			hiding_timer = 0.0
			player_was_hiding = false
			gave_up_chase = true
			cooldown_timer = 0.0
			return
	# 如果玩家没躲藏但能看到
	elif has_sight:
		# 能看到玩家，重置所有计时器并追逐
		lost_sight_timer = 0.0
		hiding_timer = 0.0
		last_known_player_pos = player_ref.global_position
		var direction = (last_known_player_pos - global_position).normalized()
		velocity = direction * current_speed
	else:
		# 失去视线（被墙遮挡），开始计时并停在原地
		lost_sight_timer += delta
		velocity = Vector2.ZERO
		
		print(name, " lost sight behind obstacle, waiting... ", lost_sight_timer)
		
		if lost_sight_timer >= lost_sight_duration:
			print(name, " gave up chase, returning to patrol")
			current_state = State.PATROLLING
			chase_timer = 0.0
			lost_sight_timer = 0.0
			hiding_timer = 0.0
			player_was_hiding = false
			gave_up_chase = true
			cooldown_timer = 0.0

func investigate_behavior(_delta):
	if global_position.distance_to(last_known_player_pos) < 30:
		current_state = State.PATROLLING
		return
	
	var direction = (last_known_player_pos - global_position).normalized()
	velocity = direction * current_speed * 0.8

func flee_behavior(_delta):
	if not player_ref:
		current_state = State.PATROLLING
		return
		
	var direction = (global_position - player_ref.global_position).normalized()
	velocity = direction * current_speed * 1.5

func check_player_detection():
	if not player_ref:
		return
	
	# 如果在冷却期，不能开始新的追逐
	if gave_up_chase:
		return
		
	var distance_to_player = global_position.distance_to(player_ref.global_position)
	
	if distance_to_player > detection_range:
		return
	
	if player_ref.has_method("is_player_hiding") and player_ref.is_player_hiding():
		return
	
	# 简化检测 - 暂时移除角度限制，让NPC能从任何方向检测到玩家
	# var direction_to_player = (player_ref.global_position - global_position).normalized()
	# var forward_direction = Vector2.UP.rotated(rotation)
	# var angle_to_player = forward_direction.angle_to(direction_to_player)
	
	# if abs(angle_to_player) > deg_to_rad(vision_angle / 2):
	#	return
	
	if has_line_of_sight_to_player():
		react_to_player_detection()

func has_line_of_sight_to_player():
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, player_ref.global_position)
	query.exclude = [self]
	# 确保检测所有静态物体
	query.collision_mask = 0xFFFFFFFF
	var result = space_state.intersect_ray(query)
	
	# 如果没有碰撞或者直接碰撞到玩家，说明有视线
	if result.is_empty() or result.collider == player_ref:
		return true
	
	# 检查碰撞的是什么物体
	var collider = result.collider
	if collider:
		# 检查碰撞物体的类型
		if collider is StaticBody2D:
			return false  # 任何静态物体都会阻挡视线
		
		var parent = collider.get_parent()
		if parent:
			# 如果碰撞到墙壁，视线被阻挡
			if parent.name == "Walls":
				return false
			# 如果碰撞到桌子或其他障碍物，也会阻挡视线
			if parent.name in ["Table1", "Table2", "Pillar", "Obstacles"]:
				return false
	
	return true

func react_to_player_detection():
	last_known_player_pos = player_ref.global_position
	chase_timer = 0.0
	
	print(name, " detected player! Emotions: ", emotions)
	
	if EmotionType.ANGRY in emotions:
		current_state = State.CHASING
		print(name, " is now CHASING (angry)")
	elif EmotionType.FEARFUL in emotions:
		current_state = State.FLEEING
		print(name, " is now FLEEING (fearful)")
	elif EmotionType.CURIOUS in emotions:
		current_state = State.INVESTIGATING
		print(name, " is now INVESTIGATING (curious)")
	else:
		current_state = State.CHASING
		print(name, " is now CHASING (default)")

func return_to_patrol():
	# 玩家躲藏时重置NPC状态
	current_state = State.PATROLLING
	chase_timer = 0.0
	print(name, " lost the player, returning to patrol")

func set_initial_state(pos: Vector2, initial_emo: Array):
	# 设置初始状态，由GameSetup调用
	initial_position = pos
	initial_emotions = initial_emo.duplicate()

func reset_to_initial_state():
	# 重置到游戏开始时的状态
	global_position = initial_position
	emotions = initial_emotions.duplicate()
	current_state = State.PATROLLING
	current_patrol_index = 0
	velocity = Vector2.ZERO
	
	# 重置所有计时器和状态
	chase_timer = 0.0
	lost_sight_timer = 0.0
	hiding_timer = 0.0
	player_was_hiding = false
	gave_up_chase = false
	cooldown_timer = 0.0
	
	print(name, " reset to initial state")
