class_name World extends Node3D
## Arazi (renkli, tepeli), cesitli agac/tas/calı, cimen ve uzak daglar.
const TREES := ["treehigh001", "treehigh002", "treehigh003", "treemed001", "treemed002", "treemed003", "treelow001", "treelow002", "treelow003", "treelow004"]
const ROCKS := ["rock001", "rock002", "rock003"]
const BUSHES := ["bush001", "bush002"]
const CLIFFS := ["cliff001", "cliff002", "cliff003"]
const FAR := ["mountain001", "mountain002", "mountain003", "mountainfar001", "mountainfar002", "mountainfar003"]
const GRASS := ["grass001", "grass002", "grass003", "reed001", "reed002"]
var objs: Array = []
var nz := FastNoiseLite.new()
var nz2 := FastNoiseLite.new()

static func height(x: float, z: float) -> float:
    var h := sin(x * 0.03) * 3.0 + cos(z * 0.027 + 1.0) * 2.5 + sin((x + z) * 0.09) * 0.8 + cos((x - z) * 0.05) * 1.2
    return h * smoothstep(6.0, 30.0, sqrt(x * x + z * z))

func _ready() -> void:
    nz.seed = randi()
    nz.frequency = 0.02
    nz2.seed = randi()
    nz2.frequency = 0.035
    _terrain()
    _scatter(TREES, 170, 3.5, 6.5, "w", 3, 0.9, 9.0)
    _scatter(ROCKS, 60, 1.0, 2.2, "s", 4, 1.3, 8.0)
    _scatter(BUSHES, 55, 0.9, 1.5, "b", 2, 0.8, 8.0)
    _scatter(CLIFFS, 10, 5.0, 9.0, "c", 9999, 3.0, 30.0)
    for i in 16:
        var a := TAU * i / 16.0 + randf() * 0.3
        var d := randf_range(185.0, 235.0)
        var n := Props.fit(_inst(FAR[i % FAR.size()]), randf_range(30.0, 70.0))
        n.position = Vector3(cos(a) * d, -6.0, sin(a) * d)
        n.rotation.y = randf() * TAU
        add_child(n)
    for g in GRASS:
        _multi(g, 140, 0.45 if g.begins_with("grass") else 1.2)

func _inst(name: String) -> Node3D:
    return (load("res://assets/models/%s.glb" % name) as PackedScene).instantiate() as Node3D

func _scatter(names: Array, count: int, hmin: float, hmax: float, type: String, hp: int, r: float, clear: float) -> void:
    for i in count:
        var x := randf_range(-145.0, 145.0)
        var z := randf_range(-145.0, 145.0)
        if Vector2(x, z).length() < clear:
            continue
        var n := Props.fit(_inst(names[randi() % names.size()]), randf_range(hmin, hmax))
        n.position = Vector3(x, height(x, z), z)
        n.rotation.y = randf() * TAU
        add_child(n)
        objs.append({"n": n, "x": x, "z": z, "type": type, "hp": hp, "r": r})

func _multi(name: String, count: int, h: float) -> void:
    var inst := _inst(name)
    var found := inst.find_children("*", "MeshInstance3D", true, false)
    if found.is_empty():
        inst.free()
        return
    var mesh := (found[0] as MeshInstance3D).mesh
    var bb := mesh.get_aabb()
    var s0: float = h / maxf(0.01, bb.size.y)
    var mm := MultiMesh.new()
    mm.transform_format = MultiMesh.TRANSFORM_3D
    mm.mesh = mesh
    mm.instance_count = count
    for i in count:
        var x := randf_range(-145.0, 145.0)
        var z := randf_range(-145.0, 145.0)
        var s := s0 * randf_range(0.7, 1.4)
        var b := Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * s)
        mm.set_instance_transform(i, Transform3D(b, Vector3(x, height(x, z) - bb.position.y * s, z)))
    var mi := MultiMeshInstance3D.new()
    mi.multimesh = mm
    mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(mi)
    inst.free()

func _col(x: float, z: float, h: float) -> Color:
    var g := Color(0.27, 0.47, 0.18).lerp(Color(0.4, 0.57, 0.2), clampf(nz.get_noise_2d(x, z) * 0.8 + 0.5, 0.0, 1.0))
    g = g.lerp(Color(0.46, 0.37, 0.23), clampf((nz2.get_noise_2d(x, z) - 0.2) * 3.0, 0.0, 1.0))
    return g.lerp(Color(0.5, 0.5, 0.46), clampf((h - 2.8) * 0.5, 0.0, 1.0))

func _terrain() -> void:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    st.set_smooth_group(0)
    var cells := 130
    var size := 320.0
    var step := size / cells
    for i in cells:
        for j in cells:
            var x0 := -size / 2.0 + i * step
            var z0 := -size / 2.0 + j * step
            var p := [Vector3(x0, height(x0, z0), z0), Vector3(x0 + step, height(x0 + step, z0), z0),
                Vector3(x0, height(x0, z0 + step), z0 + step), Vector3(x0 + step, height(x0 + step, z0 + step), z0 + step)]
            for v in [0, 1, 2, 1, 3, 2]:
                var q: Vector3 = p[v]
                st.set_color(_col(q.x, q.z, q.y))
                st.add_vertex(q)
    st.generate_normals()
    var mi := MeshInstance3D.new()
    mi.mesh = st.commit()
    var m := StandardMaterial3D.new()
    m.vertex_color_use_as_albedo = true
    m.vertex_color_is_srgb = true
    m.roughness = 1.0
    mi.material_override = m
    add_child(mi)
