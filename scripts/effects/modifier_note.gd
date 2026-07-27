class_name ModifierNote
extends RefCounted

enum Tone {
	POSITIVE,
	NEGATIVE
}

var text: String
var tone: Tone


func _init(note_text: String, note_tone: Tone) -> void:
	text = note_text
	tone = note_tone


static func positive(note_text: String) -> ModifierNote:
	return ModifierNote.new(note_text, Tone.POSITIVE)


static func negative(note_text: String) -> ModifierNote:
	return ModifierNote.new(note_text, Tone.NEGATIVE)
