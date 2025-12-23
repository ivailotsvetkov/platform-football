extends RigidBody2D

var max_velocity := 800.0

func _ready():
	contact_monitor = true
	max_contacts_reported = 10
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.bounce = 0.8
	physics_material_override.friction = 0.3

func apply_kick(force: Vector2):
	apply_central_impulse(force)

func _physics_process(_delta):
	# Limit velocity
	if linear_velocity.length() > max_velocity:
		linear_velocity = linear_velocity.normalized() * max_velocity
