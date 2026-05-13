@abstract class_name BodyPartInterpolator extends SkeletonModifier3D


const SHARED_TRACK_ACCESSORS = {
	"TRACK_TYPE" : "type",
	"LOCATION" : "location",
	"ROTATION" : "rotation" ,
	"VELOCITY" : "velocity",
	"ANGULAR_VELOCITY" : "angular_velocity"
}

var prev_keyframe : Keyframe:
	get:
		return anim_track_holder.keyframes[prev_keyframe_idx]
var next_keyframe : Keyframe:
	get:
		return anim_track_holder.keyframes[next_keyframe_idx]

var prev_keyframe_idx : int = -1
var next_keyframe_idx : int = -1


@export var anim_track_holder : AnimTackHolder

@export var editing := true

@export_range(0.0, 10.0, 0.03333) var animation_length : float:
	set(v):
		animation_length = v
		current_time = min(current_time, animation_length)

@export_range(0.0, 10.0, 0.03333) var current_time : float:
	set(v):
		current_time = min(v, animation_length)

func _ready() -> void:
	anim_track_holder.time_changed.connect(on_time_changed)
	anim_track_holder.keyframe_added.connect(on_keyframe_added)


func on_time_changed(t : float):
	if anim_track_holder.keyframes.size() == 0:
		return
	if anim_track_holder.keyframes.size() == 1:
		prev_keyframe_idx = 0
		next_keyframe_idx = 0
		return
	if current_time > anim_track_holder.keyframes[-1].time:
		next_keyframe_idx = anim_track_holder.keyframes.size() - 1
		prev_keyframe_idx = next_keyframe_idx - 1
		return
	if current_time < anim_track_holder.keyframes[0].time:
		prev_keyframe_idx = 0
		next_keyframe_idx = 1
		return
	prev_keyframe_idx = 0
	while current_time < prev_keyframe.time:
		prev_keyframe_idx += 1
	next_keyframe_idx = prev_keyframe_idx + 1

@abstract func interpolate_keyframes()
@abstract func on_keyframe_added(key : Keyframe)
