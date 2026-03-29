extends Node

@export var mob_scene: PackedScene
var score = 0
var retry_bool = false
var timesout = 0
var scene = 0 # Determines what scene we're in
var sanity = 0 # Determines factors such as halucinations, headache level and more :>

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$HUD/RetryButton.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func game_over() -> void:
	$ScoreTimer.stop()
	$MobTimer.stop()
	$HUD.show_game_over()
	$Music.stop()
	$Retry.stop()
	if retry_bool == true:
		retry_bool != retry_bool
		$DeathSound.play()
	elif score > 4:
		$RetryDeath.play()
		$HUD.show_retry()
	else:
		$DeathSound.play()


func new_game():
	scene = 0;
	sanity = 0;
	retry_bool = false
	$RetryDeath.stop()
	$HUD/RetryButton.hide()
	score = 0;
	$Player.start($StartPosition.position)
	$StartTimer.start()
	$HUD.update_score(score)
	$HUD.show_message("Get Ready")
	get_tree().call_group("items", "queue_free")
	get_tree().call_group("secrets", "queue_free")
	# $Music.play()
	$HEADACHE.volume_db(-80+sanity)
	

func retry():
	retry_bool = true
	$RetryDeath.stop()
	$HUD/StartButton.hide()
	$Player.start($StartPosition.position)
	get_tree().call_group("mobs", "queue_free")
	$Retry.play()
	$HUD.show_message("Your mission...")
	await get_tree().create_timer(1.0).timeout
	$HUD.show_message("isn't complete...")
	await get_tree().create_timer(2.0).timeout
	$HUD.show_message("yet you still...")
	await get_tree().create_timer(1.8).timeout
	$HUD.show_message("wish...")
	await get_tree().create_timer(1.5).timeout
	$HUD.show_message("to remain...")
	$StartTimer.start()
	await get_tree().create_timer(1.5).timeout
	$HUD.update_score(score)
	$HUD.show_message("Go.")
	get_tree().call_group("mobs", "queue_free")


func _on_mob_timer_timeout() -> void:
	var mob = mob_scene.instantiate()
	var mob_spawn_location
	var direction
	var max_speed = 250.0
	var min_speed = 150.0
	if score > 10:
		max_speed = 300.0
		min_speed = 225.0
	if score > 15:
		max_speed = 350.0
		min_speed = 275.0
	if score > 20:
		max_speed = 400.0
		min_speed = 350.0
	if score > 25:
		max_speed = 450.0
		min_speed = 425.0
	if score > 30:
		max_speed = 550.0
		min_speed = 550.0
	if score > 35:
		max_speed = 650.0
		min_speed = 650.0
		
	var velocity = Vector2(randf_range(min_speed, max_speed), 0.0)
	
	if retry_bool == false:
		mob_spawn_location = $MobPath/MobSpawnLocation
		mob_spawn_location.progress_ratio = randf()
		direction = mob_spawn_location.rotation + PI / 2
		direction += randf_range(-PI / 4, PI / 4)
	
	if retry_bool == true:
		mob_spawn_location = $RetryPath/RetryMobSpawnLocation
		mob_spawn_location.progress_ratio = randf()
		velocity = velocity * 2
		mob.set("scale", 0.5)
		direction = PI/2
		
	mob.rotation = direction
	mob.position = mob_spawn_location.position
	mob.linear_velocity = velocity.rotated(direction)
	
	add_child(mob)


func _on_score_timer_timeout() -> void:
	score += 1
	$HUD.update_score(score)


func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()


func _on_retry_timer_timeout() -> void:
	pass
