extends Node3D

func _ready() -> void:
	get_viewport().physics_object_picking = true
	_setup_environment()
	_setup_camera()
	_setup_synth()
	_setup_keyboard()
	_setup_debug_ui()

func _setup_environment() -> void:
	var light := DirectionalLight3D.new()
	light.position = Vector3(0.0, 5.0, 2.0)
	light.rotation_degrees = Vector3(-55.0, 20.0, 0.0)
	light.light_energy = 1.2
	add_child(light)

	var env_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.13, 0.14, 0.18)
	environment.ambient_light_color = Color(0.5, 0.52, 0.58)
	environment.ambient_light_energy = 0.7
	env_node.environment = environment
	add_child(env_node)

func _setup_camera() -> void:
	var cam := Camera3D.new()
	cam.position = Vector3(0.0, 0.5, 0.72)
	add_child(cam)
	# Look at keyboard center (keyboard is centered at X=0, extends in Z)
	cam.look_at(Vector3(0.0, 0.0, 0.08), Vector3.UP)

func _setup_synth() -> void:
	var synth := Node.new()
	synth.name = "SynthEngine"
	synth.set_script(load("res://scripts/piano/synth_engine.gd"))
	add_child(synth)

func _setup_keyboard() -> void:
	var kb := Node3D.new()
	kb.name = "VirtualKeyboard"
	kb.set_script(load("res://scripts/piano/virtual_keyboard.gd"))
	# Center the 25-key keyboard (15 white keys * 0.052m = 0.78m total)
	kb.position = Vector3(-0.39, 0.0, -0.02)
	add_child(kb)

func _setup_debug_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)

	var panel := PanelContainer.new()
	panel.position = Vector2(10.0, 10.0)
	canvas.add_child(panel)

	var vbox := VBoxContainer.new()
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "VR Piano OER — Desktop Sandbox  (M1)"
	vbox.add_child(title)

	var hint := Label.new()
	hint.text = "Click keys to play. Release mouse to stop note."
	vbox.add_child(hint)

	var note_label := Label.new()
	note_label.text = "—"
	vbox.add_child(note_label)

	NoteEventBus.note_on.connect(func(note: int, vel: float, src: String) -> void:
		note_label.text = "ON  %s  MIDI %d  vel %.2f  [%s]" % [
			NoteMapper.midi_to_name(note), note, vel, src
		]
	)
	NoteEventBus.note_off.connect(func(note: int, src: String) -> void:
		note_label.text = "OFF %s  [%s]" % [NoteMapper.midi_to_name(note), src]
	)
