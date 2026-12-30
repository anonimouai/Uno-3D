extends Node3D
## Plays (and loops) one animation clip of an instanced rigged model in the demo scenes.

@export var clip := "Idle"
@export var offset := 0.0  ## 0..1 start phase so a crowd doesn't move in lockstep

const HELD := {"Work": "Hoe", "Carry": "Crate"}  ## clip -> the tool that belongs in it


static func hold(model: Node, clip_name: String) -> void:
	## Characters come with their tools as separate "Prop_..." meshes: show only the one that fits the clip.
	for node in model.find_children("*Prop_*", "Node3D", true, false):
		node.visible = HELD.has(clip_name) and String(node.name).contains(HELD[clip_name])


func _ready() -> void:
	hold(self, clip)
	var ap := find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap == null or not ap.has_animation(clip):
		return
	ap.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	ap.play(clip)
	ap.seek(ap.current_animation_length * offset, true)
