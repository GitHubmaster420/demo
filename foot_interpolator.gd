@tool
extends BodyPartInterpolator
class_name FootInterpolator

@export var thigh_rot_setter : BoneRotSetter
@export var shin_rot_setter : BoneRotSetter
@export var foot_rot_setter : BoneRotSetter

@export var thigh_name : String:
	set(v):
		thigh_name = v
		if not is_node_ready():
			return
		thigh_id = get_skeleton().find_bone(thigh_name)
@export var shin_name : String:
	set(v):
		shin_name = v
		if not is_node_ready():
			return
		shin_id = get_skeleton().find_bone(shin_name)
		
@export var foot_name : String:
	set(v):
		foot_name = v
		if not is_node_ready():
			return
		foot_id = get_skeleton().find_bone(foot_name)

@export var thigh_id : int
@export var shin_id : int
@export var foot_id : int

func _ready() -> void:
	super()
	thigh_name = thigh_name
	shin_name = shin_name
	foot_name = foot_name

func _validate_property(property: Dictionary) -> void:
	if property.name == "thigh_name" or property.name == "shin_name" or property.name == "foot_name":
		var skeleton: Skeleton3D = get_skeleton()
		if skeleton:
			property.hint = PROPERTY_HINT_ENUM
			property.hint_string = skeleton.get_concatenated_bone_names()

func _process_modification() -> void:
	interpolate_keyframes()

func on_keyframe_added(key : Keyframe):
	await get_skeleton().skeleton_updated
	var animator := key.animator as FootAnimator
	var tt := get_skeleton().get_bone_global_pose(thigh_id) #TODO: get interpolated in time insted
	var st := get_skeleton().get_bone_global_pose(shin_id)
	var ft := get_skeleton().get_bone_global_pose(foot_id)
	animator.thigh_length = tt.origin.distance_to(st.origin)
	animator.shin_length = st.origin.distance_to(ft.origin)
	var thigh_pose := animator.thigh_pose
	thigh_pose.global_transform = tt
	var shin_pose := animator.shin_pose
	shin_pose.global_transform = st
	var foot_pose := animator.foot_pose
	foot_pose.global_transform = ft
	var foot_ik_pose := animator.foot_ik_pose
	foot_ik_pose.global_transform = ft
	thigh_rot_setter.global_transform = tt

func interpolate_keyframes():
	if anim_track_holder.keyframes.size() == 0:
		return
	if prev_keyframe_idx < 0 or next_keyframe_idx < 0:
		prev_keyframe_idx = 0
		next_keyframe_idx = 0
	var p := prev_keyframe
	var n := next_keyframe
	var t : float
	if p == n:
		t = 0
	else:
		t = remap(anim_track_holder.time, p.time, n.time, 0, 1)
	
	t = minf(t, 1)
	var animator_1 := prev_keyframe.animator as FootAnimator
	var animator_2 := next_keyframe.animator as FootAnimator
	
	var thigh_offset := (get_skeleton().get_bone_global_rest(thigh_id).basis as Quaternion).inverse() * (get_skeleton().get_bone_rest(thigh_id).basis as Quaternion)
	
	var r00 := thigh_offset * Quaternion.from_euler(animator_1.thigh_pose.rotation)
	var r01 := thigh_offset * Quaternion.from_euler(animator_2.thigh_pose.rotation)
	thigh_rot_setter.rot = r00.slerp(r01, t)
	
	var r10 := Quaternion.from_euler(animator_1.shin_pose.rotation)
	var r11 := Quaternion.from_euler(animator_2.shin_pose.rotation)
	
	
	shin_rot_setter.rot = r10.slerp(r11, t)
	
	var foot_offset := get_skeleton().get_bone_global_rest(foot_id).basis as Quaternion
	
	var r20 := foot_offset * Quaternion.from_euler(animator_1.foot_pose.rotation)
	var r21 := foot_offset * Quaternion.from_euler(animator_2.foot_pose.rotation)
	
	foot_rot_setter.rot = r20.slerp(r21, t)
	
