extends Node3D
# Generates a 25-key (C3–C5) virtual piano keyboard as 3D Area3D nodes.
# Handles mouse-click note triggering and visual press/release animation.
# Listens to NoteEventBus so any input source (XR, MIDI, etc.) can
# trigger the same visual feedback.

const START_MIDI := 48   # C3
const KEY_COUNT  := 25

const WHITE_W := 0.052   # metres
const WHITE_H := 0.020
const WHITE_D := 0.220
const BLACK_W := 0.032
const BLACK_H := 0.028
const BLACK_D := 0.135

# Black key Z offset inside keyboard: back-aligned to white key back face
const BLACK_Z := -(WHITE_D - BLACK_D) / 2.0   # ≈ -0.0425

const COL_WHITE         := Color(0.93, 0.91, 0.87)
const COL_WHITE_PRESSED := Color(0.65, 0.82, 0.96)
const COL_BLACK         := Color(0.10, 0.10, 0.10)
const COL_BLACK_PRESSED := Color(0.18, 0.34, 0.58)

const PRESS_DEPTH := 0.005   # metres key depresses on press

var _keys: Dictionary = {}          # note_number -> Area3D
var _pressed: Array[int]  = []      # notes currently held by mouse

# ---- Build ------------------------------------------------------------------

func _ready() -> void:
	_build_keyboard()
	NoteEventBus.note_on.connect(_on_note_on)
	NoteEventBus.note_off.connect(_on_note_off)

func _build_keyboard() -> void:
	# First pass: assign white-key index to every white note
	var white_idx: Dictionary = {}
	var wi := 0
	for i in KEY_COUNT:
		var note := START_MIDI + i
		if NoteMapper.is_white_key(note):
			white_idx[note] = wi
			wi += 1

	# Second pass: create key nodes (white first so black renders on top)
	for pass_black in [false, true]:
		for i in KEY_COUNT:
			var note := START_MIDI + i
			var is_white := NoteMapper.is_white_key(note)
			if is_white == pass_black:
				continue
			var area := _make_key(note, is_white, white_idx)
			add_child(area)
			_keys[note] = area

func _make_key(note: int, is_white: bool, white_idx: Dictionary) -> Area3D:
	var area := Area3D.new()
	area.name = "Key_%d" % note

	# --- Mesh -----------------------------------------------------------------
	var mi   := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	var mat  := StandardMaterial3D.new()

	if is_white:
		mesh.size      = Vector3(WHITE_W - 0.002, WHITE_H, WHITE_D)
		mat.albedo_color = COL_WHITE
		var wx: float  = white_idx[note] * WHITE_W + WHITE_W * 0.5
		area.position  = Vector3(wx, 0.0, 0.0)
	else:
		mesh.size      = Vector3(BLACK_W, BLACK_H, BLACK_D)
		mat.albedo_color = COL_BLACK
		# Center black key between its neighbouring white keys
		var left  := note - 1
		var right := note + 1
		var lx: int = white_idx.get(left,  -1)
		var rx: int = white_idx.get(right, -1)
		var bx: float
		if lx >= 0 and rx >= 0:
			bx = (lx + rx) * WHITE_W * 0.5 + WHITE_W * 0.5
		elif lx >= 0:
			bx = lx * WHITE_W + WHITE_W
		else:
			bx = rx * WHITE_W
		area.position = Vector3(bx, BLACK_H * 0.5 + WHITE_H * 0.5, BLACK_Z)

	mi.mesh              = mesh
	mi.material_override = mat
	area.add_child(mi)

	# --- Collision ------------------------------------------------------------
	var col   := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = mesh.size
	col.shape  = shape
	area.add_child(col)

	# --- Debug label ----------------------------------------------------------
	var lbl         := Label3D.new()
	lbl.text        = NoteMapper.midi_to_name(note) + "\n" + str(note)
	lbl.font_size   = 10
	lbl.pixel_size  = 0.0018
	lbl.billboard   = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.modulate    = Color(0.1, 0.1, 0.1, 0.85) if is_white else Color(0.9, 0.9, 0.9, 0.85)
	lbl.position    = Vector3(0.0, (WHITE_H if is_white else BLACK_H) * 0.5 + 0.004, WHITE_D * 0.35)
	area.add_child(lbl)

	# --- Mouse input ----------------------------------------------------------
	area.set_meta("orig_y",   area.position.y)
	area.set_meta("mat",      mat)
	area.set_meta("is_white", is_white)

	area.input_event.connect(_on_area_input.bind(note))

	return area

# ---- Input ------------------------------------------------------------------

func _on_area_input(_cam: Node, event: InputEvent, _pos: Vector3, _normal: Vector3, _idx: int, note: int) -> void:
	if not event is InputEventMouseButton:
		return
	var mb := event as InputEventMouseButton
	if mb.button_index != MOUSE_BUTTON_LEFT:
		return
	if mb.pressed and note not in _pressed:
		_pressed.append(note)
		NoteEventBus.emit_note_on(note, 0.80, "mouse")

func _unhandled_input(event: InputEvent) -> void:
	# Release all held notes when mouse button is released anywhere
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			for note in _pressed.duplicate():
				NoteEventBus.emit_note_off(note, "mouse")
			_pressed.clear()

# ---- Visual animation -------------------------------------------------------

func _on_note_on(note_number: int, _velocity: float, _source: String) -> void:
	if not _keys.has(note_number):
		return
	var area: Area3D = _keys[note_number]
	area.position.y  = area.get_meta("orig_y") - PRESS_DEPTH
	var mat: StandardMaterial3D = area.get_meta("mat")
	mat.albedo_color = COL_WHITE_PRESSED if area.get_meta("is_white") else COL_BLACK_PRESSED

func _on_note_off(note_number: int, _source: String) -> void:
	if not _keys.has(note_number):
		return
	var area: Area3D = _keys[note_number]
	area.position.y  = area.get_meta("orig_y")
	var mat: StandardMaterial3D = area.get_meta("mat")
	mat.albedo_color = COL_WHITE if area.get_meta("is_white") else COL_BLACK
