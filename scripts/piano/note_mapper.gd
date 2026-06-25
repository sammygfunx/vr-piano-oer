extends Node
class_name NoteMapper
# Static helpers for MIDI note number ↔ frequency / name conversions.
# Use as NoteMapper.midi_to_frequency(60) — no instance needed.

const NOTE_NAMES: Array[String] = [
	"C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"
]

# White-key semitones within an octave (C=0 … B=11)
const WHITE_SEMITONES: Array[int] = [0, 2, 4, 5, 7, 9, 11]

static func midi_to_frequency(note: int) -> float:
	return 440.0 * pow(2.0, (note - 69) / 12.0)

static func midi_to_name(note: int) -> String:
	var octave: int = (note / 12) - 1
	return NOTE_NAMES[note % 12] + str(octave)

static func is_white_key(note: int) -> bool:
	return (note % 12) in WHITE_SEMITONES
