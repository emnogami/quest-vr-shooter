extends Node3D

var score := 0
var score_label: Label3D
var targets: Array = []
var right_controller: XRController3D

func _ready() -> void:
	score_label = Label3D.new()
	score_label.text = "SCORE: 0"
	score_label.font_size = 96
	score_label.pixel_size = 0.005
	score_label.position = Vector3(0, 2.2, -2.5)
	score_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(score_label)

	right_controller = $XROrigin/RightController
	right_controller.button_pressed.connect(_on_button_pressed)

	for i in range(3):
		_spawn_target()

func _spawn_target() -> void:
	var target := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.15
	mesh.height = 0.3
	target.mesh = mesh

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(randf(), randf(), randf())
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = 0.5
	target.material_override = mat

	var x := randf_range(-3.0, 3.0)
	var y := randf_range(0.8, 2.2)
	var z := randf_range(-5.0, -2.0)
	target.position = Vector3(x, y, z)

	add_child(target)
	targets.append(target)

	get_tree().create_timer(15.0).timeout.connect(func():
		if is_instance_valid(target):
			targets.erase(target)
			target.queue_free()
			_spawn_target()
	)

func _on_button_pressed(button_name: String) -> void:
	if button_name != "trigger_click":
		return

	var origin := right_controller.global_position
	var direction := -right_controller.global_transform.basis.z

	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 20.0)
	var result := space.intersect_ray(query)

	if result.is_empty():
		return

	var hit = result.get("collider")
	if hit in targets:
		targets.erase(hit)
		hit.queue_free()
		score += 1
		score_label.text = "SCORE: %d" % score
		_spawn_target()
