class_name World extends Node3D
## Arazi ve dogal nesneler (agac, tas, calı).
const NATURE := [["pinheiro", "w", 4.2, 50], ["arvore_folhosa", "w", 4.0, 50], ["arvore_seca", "w", 3.4, 50],
    ["pedra", "s", 1.0, 30], ["pedra_grande", "s", 1.6, 30], ["arbusto_verde", "w", 1.1, 30]]
var objs: Array = []

static func height(x: float, z: float) -> float:
    return sin(x * 0.05) * 1.8 + cos(z * 0.043 + 1.0) * 1.5 + sin((x + z) * 0.11) * 0.5

func _ready() -> void:
    _terrain()
    for k in NATURE:
        var ps := load("res://assets/models/%s.glb" % k[0]) as PackedScene
        for i in int(k[3]):
            var x := randf_range(-140.0, 140.0)
            var z := randf_range(-140.0, 140.0)
            if Vector2(x, z).length() < 7.0:
                continue
            var n := Props.fit(ps.instantiate() as Node3D, float(k[2]) * randf_range(0.8, 1.4))
            n.position = Vector3(x, height(x, z), z)
            n.rotation.y = randf() * TAU
            add_child(n)
            objs.append({"n": n, "x": x, "z": z, "type": k[1], "hp": 3, "r": 1.2 if k[1] == "s" else 0.8})

func _terrain() -> void:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    st.set_smooth_group(0)
    var cells := 120
    var size := 320.0
    var step := size / cells
    for i in cells:
        for j in cells:
            var x0 := -size / 2.0 + i * step
            var z0 := -size / 2.0 + j * step
            var p := [Vector3(x0, height(x0, z0), z0), Vector3(x0 + step, height(x0 + step, z0), z0),
                Vector3(x0, height(x0, z0 + step), z0 + step), Vector3(x0 + step, height(x0 + step, z0 + step), z0 + step)]
            for v in [0, 1, 2, 1, 3, 2]:
                st.add_vertex(p[v])
    st.generate_normals()
    var mi := MeshInstance3D.new()
    mi.mesh = st.commit()
    var m := StandardMaterial3D.new()
    m.albedo_color = Color(0.27, 0.43, 0.19)
    m.roughness = 1.0
    mi.material_override = m
    add_child(mi)