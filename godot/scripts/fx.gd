class_name Fx extends RefCounted
## Parcacik efektleri: vurus kivilcimi, toz, ates alevi.
static var root: Node3D

static func _mesh(col: Color, size: float) -> SphereMesh:
    var m := SphereMesh.new()
    m.radius = size
    m.height = size * 2.0
    m.radial_segments = 4
    m.rings = 2
    var mat := StandardMaterial3D.new()
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.albedo_color = col
    mat.vertex_color_use_as_albedo = true
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.material = mat
    return m

static func burst(pos: Vector3, col: Color, n := 10, speed := 3.0, life := 0.5, size := 0.12) -> void:
    if root == null:
        return
    var p := CPUParticles3D.new()
    p.mesh = _mesh(col, size)
    p.amount = n
    p.lifetime = life
    p.one_shot = true
    p.explosiveness = 1.0
    p.direction = Vector3.UP
    p.spread = 80.0
    p.initial_velocity_min = speed * 0.5
    p.initial_velocity_max = speed
    p.gravity = Vector3(0, -9.0, 0)
    p.emitting = true
    root.add_child(p)
    p.global_position = pos
    root.get_tree().create_timer(life + 0.3).timeout.connect(p.queue_free)

static func flame(parent: Node3D) -> void:
    var p := CPUParticles3D.new()
    p.mesh = _mesh(Color(1.0, 0.55, 0.15), 0.18)
    p.amount = 16
    p.lifetime = 0.9
    p.direction = Vector3.UP
    p.spread = 15.0
    p.initial_velocity_min = 0.8
    p.initial_velocity_max = 1.8
    p.gravity = Vector3(0, 1.5, 0)
    var g := Gradient.new()
    g.set_color(0, Color(1.0, 0.7, 0.2, 1.0))
    g.set_color(1, Color(0.9, 0.2, 0.05, 0.0))
    p.color_ramp = g
    p.position = Vector3(0, 0.7, 0)
    parent.add_child(p)
    p.emitting = true
