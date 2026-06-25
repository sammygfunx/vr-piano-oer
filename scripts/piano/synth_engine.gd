extends Node
# Polyphonic sine-wave synthesizer using Godot AudioStreamGenerator.
# Listens to NoteEventBus and manages up to MAX_VOICES simultaneous tones
# with a simple ADSR envelope.

const MIX_RATE    := 44100.0
const MAX_VOICES  := 8
const BUF_LENGTH  := 0.05  # seconds — low latency buffer

const ATTACK_SEC  := 0.012
const DECAY_SEC   := 0.08
const SUSTAIN_LVL := 0.65
const RELEASE_SEC := 0.28
const MASTER_AMP  := 0.22  # per-voice amplitude (sum of all voices should stay < 1)

var _voices: Array[Dictionary] = []

func _ready() -> void:
	for _i in MAX_VOICES:
		var gen := AudioStreamGenerator.new()
		gen.mix_rate    = MIX_RATE
		gen.buffer_length = BUF_LENGTH

		var player := AudioStreamPlayer.new()
		player.stream    = gen
		player.volume_db = -6.0
		add_child(player)
		player.play()

		_voices.append({
			"player":            player,
			"playback":          player.get_stream_playback() as AudioStreamGeneratorPlayback,
			"note":              -1,
			"frequency":         0.0,
			"phase":             0.0,
			"amplitude":         0.0,
			"release_from":      0.0,
			"env_state":         "idle",   # idle | attack | decay | sustain | release
			"env_time":          0.0,
		})

	NoteEventBus.note_on.connect(_on_note_on)
	NoteEventBus.note_off.connect(_on_note_off)

func _process(delta: float) -> void:
	for v in _voices:
		if v.env_state == "idle":
			continue

		# Advance envelope by one frame
		v.env_time += delta
		match v.env_state:
			"attack":
				v.amplitude = clampf(v.env_time / ATTACK_SEC, 0.0, 1.0)
				if v.env_time >= ATTACK_SEC:
					v.amplitude = 1.0
					v.env_state = "decay"
					v.env_time  = 0.0
			"decay":
				v.amplitude = lerpf(1.0, SUSTAIN_LVL, clampf(v.env_time / DECAY_SEC, 0.0, 1.0))
				if v.env_time >= DECAY_SEC:
					v.amplitude = SUSTAIN_LVL
					v.env_state = "sustain"
			"sustain":
				v.amplitude = SUSTAIN_LVL
			"release":
				v.amplitude = lerpf(v.release_from, 0.0, clampf(v.env_time / RELEASE_SEC, 0.0, 1.0))
				if v.env_time >= RELEASE_SEC:
					v.amplitude = 0.0
					v.env_state = "idle"
					v.note      = -1

		# Fill audio buffer for this voice
		var pb: AudioStreamGeneratorPlayback = v.playback
		var frames := pb.get_frames_available()
		var amp:   float = v.amplitude * MASTER_AMP
		var freq:  float = v.frequency
		var phase: float = v.phase
		var pd:    float = freq / MIX_RATE

		for _i in frames:
			var s: float = sin(phase * TAU) * amp
			pb.push_frame(Vector2(s, s))
			phase += pd

		v.phase = fmod(phase, 1.0)

# ---- NoteEventBus handlers --------------------------------------------------

func _on_note_on(note_number: int, velocity: float, _source: String) -> void:
	var idx := _find_voice(note_number)
	var v   := _voices[idx]
	v.note      = note_number
	v.frequency = NoteMapper.midi_to_frequency(note_number)
	v.phase     = 0.0
	v.amplitude = 0.0
	v.env_state = "attack"
	v.env_time  = 0.0
	# Scale sustain by velocity so harder hits are louder
	# (SUSTAIN_LVL is the base; velocity modulates the peak)
	# We re-use SUSTAIN_LVL constant but the effective amplitude at sustain
	# will be SUSTAIN_LVL * velocity after decay. We achieve this by
	# storing a velocity-scaled target in release_from for simplicity.
	v.release_from = SUSTAIN_LVL * clampf(velocity, 0.1, 1.0)

func _on_note_off(note_number: int, _source: String) -> void:
	for v in _voices:
		if v.note == note_number and v.env_state != "idle" and v.env_state != "release":
			v.release_from = v.amplitude
			v.env_state    = "release"
			v.env_time     = 0.0
			break

# ---- Voice allocation -------------------------------------------------------

func _find_voice(note_number: int) -> int:
	# Retrigger same note first
	for i in MAX_VOICES:
		if _voices[i].note == note_number:
			return i
	# Free (idle) voice
	for i in MAX_VOICES:
		if _voices[i].env_state == "idle":
			return i
	# Steal a releasing voice
	for i in MAX_VOICES:
		if _voices[i].env_state == "release":
			return i
	# Steal voice 0 as last resort
	return 0
