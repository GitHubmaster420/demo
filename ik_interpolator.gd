@tool
extends SkeletonModifier3D
class_name IkInterpolator

@export var ref_1 : Node3D
@export var ref_2 : Node3D

enum FkInterMode{
	SLERP,
	HERMITE
}

@export var fk_interp_mode : FkInterMode

enum BlendMode{
	IK,
	FK
}

@export var blend_mode : BlendMode

@export_range(0.0, 1.0, 0.02) var interpolation : float

@export var thigh_origin_1 : Vector3
@export var thigh_origin_2 : Vector3

@export var transform_1 : Transform3D
@export var transform_2 : Transform3D

@export var thigh : String:
	set(v):
		thigh = v
		if not is_node_ready():
			return
		thigh_id = get_skeleton().find_bone(thigh)
@export var shin : String:
	set(v):
		shin = v
		if not is_node_ready():
			return
		shin_id = get_skeleton().find_bone(shin)
@export var foot : String:
	set(v):
		foot = v
		if not is_node_ready():
			return
		foot_id = get_skeleton().find_bone(foot)

var thigh_id : int:
	set(v):
		thigh_id = v
var shin_id : int:
	set(v):
		shin_id = v
var foot_id : int:
	set(v):
		foot_id = v

var thigh_length : float
var shin_length : float

func _validate_property(property: Dictionary) -> void:
	if property.name == "bone":
		var skeleton: Skeleton3D = get_skeleton()
		if skeleton:
			property.hint = PROPERTY_HINT_ENUM
			property.hint_string = skeleton.get_concatenated_bone_names()

func _ready() -> void:
	shin = shin
	thigh = thigh
	foot = foot
	thigh_length = get_skeleton().get_bone_global_rest(thigh_id).origin.distance_to(get_skeleton().get_bone_global_rest(shin_id).origin)
	shin_length = get_skeleton().get_bone_global_rest(foot_id).origin.distance_to(get_skeleton().get_bone_global_rest(shin_id).origin)


func get_ik_interpolation(origin : Vector3, target : Vector3, roll : float) -> Array[Quaternion]:
	var to_target := target - origin
	var dir := to_target.normalized()
	var c_squared := to_target.length_squared()
	var a := thigh_length
	var b := shin_length
	var div := (a ** 2 + b ** 2 - c_squared) / (2.0 * a * b)
	var angle := acos(div)
	
	var rotate_around := Vector3.FORWARD.rotated(Vector3.UP, roll)
	var tmp := rotate_around.cross(to_target).normalized()
	rotate_around = to_target.cross(tmp)
	var thigh_dir := (dir).rotated(rotate_around, angle)
	var knee_pos := origin + thigh_dir * a
	var shin_dir := (target - knee_pos).normalized()
	var right := thigh_dir.cross(dir).normalized()
	#TODO: edge case when straight
	
	var b1 : Basis
	
	b1.y = thigh_dir
	b1.z = right.cross(thigh_dir).normalized()
	b1.x = b1.y.cross(b1.z)
	
	var b2 : Basis
	b2.y = shin_dir
	b2.z = right.cross(shin_dir).normalized()
	b2.x = b2.y.cross(b2.z)
	
	return [
		Quaternion(b1),
		Quaternion(b2)
	]

func y_look_at(t : Vector3, o : Vector3, up : Vector3) -> Basis:
	var y := (t - o).normalized()
	var z := up
	var x := y.cross(z).normalized()
	z = x.cross(y).normalized()
	var b := Basis(x, y, z)
	return b

func _process_modification() -> void:
	if not thigh or not shin:
		return
