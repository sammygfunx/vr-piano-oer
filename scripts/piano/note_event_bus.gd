extends Node
# Singleton autoload (NoteEventBus) — central note-event pipeline.
# All input sources (mouse, XR controller, hand tracking, MIDI) call
# emit_note_on / emit_note_off. All consumers (synth, visual keyboard,
# exercise manager) connect to the signals.

signal note_on(note_number: int, velocity: float, source: String)
signal note_off(note_number: int, source: String)

func emit_note_on(note_number: int, velocity: float = 1.0, source: String = "unknown") -> void:
	note_on.emit(note_number, velocity, source)

func emit_note_off(note_number: int, source: String = "unknown") -> void:
	note_off.emit(note_number, source)
