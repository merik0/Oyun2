class_name World extends Node3D
## Arazi, cesitli agac/tas/cali, olu agaclar, loot kamplari, yikik kasaba, barikatlar.
const TREES := ["treehigh001", "treehigh002", "treehigh003", "treemed001", "treemed002", "treemed003", "treelow001", "treelow002", "treelow003", "treelow004"]
const DEAD := ["hw/tree_dead_large", "hw/tree_dead_medium", "hw/tree_dead_small"]
const ROCKS := ["rock001", "rock002", "rock003"]
const BUSHES := ["bush001", "bush002"]
const CLIFFS := ["cliff001", "cliff002", "cliff003"]
const FAR := ["mountain001", "mountain002", "mountain003", "mountainfar001", "mountainfar002", "mountainfar003"]
const GRASS := ["grass001", "grass002", "grass003", "reed001", "reed002"]
signal message(text: String)
signal wall_broken(pos: Vector3)
const QN_TREES := ["qn/pine_tree_1", "qn/pine_tree_2", "qn/pine_tree_3", "qn/pine_tree_4", "qn/pine_tree_5", "qn/pine_tree_1", "qn/pine_tree_3", "qn/pine_tree_5", "qn/maple_tree_1", "qn/maple_tree_4", "qn/normal_tree_5", "qn/birch_tree_4"]
const QN_DEAD := ["qn/dead_tree_1", "qn/dead_tree_2", "qn/dead_tree_3", "qn/dead_tree_4", "qn/dead_tree_5", "qn/dead_tree_6", "qn/dead_tree_7", "qn/dead_tree_8", "qn/dead_tree_9", "qn/dead_tree_10"]
const QN_ROCKS := ["qn/rock_1", "qn/rock_2", "qn/rock_3", "qn/rock_4", "qn/rock_5"]
const QN_BUSHES := ["qn/bush", "qn/bush_large", "qn/bush_small", "qn/bush_flowers"]
const QN_GRASS := [["qn/grass_large", 0.8], ["qn/grass_large", 0.6], ["qn/grass_small", 0.45], ["qn/plant_1", 0.7], ["qn/flower_1_clump", 0.5], ["qn/flower_3_clump", 0.5], ["qn/flower_5_clump", 0.5]]
const LOOT := ["chest", "crates_stacked", "box_large", "barrel_large", "box_small"]
const DECOR := ["pillar", "table_medium", "barrier_half", "barrier", "torch_lit", "hw/fence", "hw/fence_broken", "hw/gravestone"]
const CARS := ["city/car_hatchback", "city/car_police", "city/car_sedan", "city/car_stationwagon", "city/car_taxi"]
const LOOT_H := {"chest": 1.0, "crates_stacked": 1.6, "box_large": 1.0, "barrel_large": 1.2, "box_small": 0.7,
    "city/dumpster": 1.4, "city/box_A": 1.0, "city/box_B": 1.0}
static var town := Vector2(9999.0, 9999.0)
var objs: Array = []
var walls: Array = []
var sleepers: Array = []
var world_seed: int = 0
var removed: Array = []
var total: int = 0
var nz := FastNoiseLite.new()
var nz2 := FastNoiseLite.new()

static func height(x: float, z: float) -> float:
    var h := sin(x * 0.03) * 3.0 + cos(z * 0.027 + 1.0) * 2.5 + sin((x + z) * 0.09) * 0.8 + cos((x - z) * 0.05) * 1.2
    var f := smoothstep(6.0, 30.0, sqrt(x * x + z * z)) * smoothstep(40.0, 62.0, Vector2(x, z).distance_to(town))
    return h * f

func _ready() -> void:
    seed(world_seed)
    var a0 := randf() * TAU
    town = Vector2(cos(a0), sin(a0)) * 78.0
    nz.seed = randi()
    nz.frequency = 0.02
    nz2.seed = randi()
    nz2.frequency = 0.035
    _terrain()
    var qn := ResourceLoader.exists("res://ultimate-stylized-nature/prefabs/pine_tree_1.tscn")
    if qn:
        _scatter(QN_TREES, 100, 5.5, 9.5, "w", 3, 0.9, 9.0)
        _scatter(QN_DEAD, 55, 3.5, 6.0, "w", 3, 0.8, 9.0)
        _scatter(QN_ROCKS, 60, 1.2, 2.6, "s", 4, 1.3, 8.0)
        _scatter(QN_BUSHES, 55, 1.0, 1.8, "b", 2, 0.8, 8.0)
    else:
        _scatter(TREES, 110, 3.5, 6.5, "w", 3, 0.9, 9.0)
        _scatter(DEAD, 70, 3.5, 6.0, "w", 3, 0.8, 9.0)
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
    _camps()
    _town()
    if qn:
        for g in QN_GRASS:
            _multi(str(g[0]), 260, float(g[1]))
    else:
        for g in GRASS:
            _multi(g, 140, 0.45 if g.begins_with("grass") else 1.2)
    total = objs.size()
    for i in total:
        (objs[i] as Dictionary)["id"] = i
    if not removed.is_empty():
        var gone := {}
        for r in removed:
            gone[int(r)] = true
        var keep: Array = []
        for o in objs:
            if gone.has(int(o["id"])):
                (o["n"] as Node3D).queue_free()
            else:
                keep.append(o)
        objs = keep
    randomize()

func _inst(name: String) -> Node3D:
    return Props.model(name)

func _scatter(names: Array, count: int, hmin: float, hmax: float, type: String, hp: int, r: float, clear: float) -> void:
    for i in count:
        var x := randf_range(-145.0, 145.0)
        var z := randf_range(-145.0, 145.0)
        if Vector2(x, z).length() < clear or Vector2(x, z).distance_to(town) < 48.0:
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
    for si in mesh.get_surface_count():
        var sm := (found[0] as MeshInstance3D).get_active_material(si)
        if sm != null:
            mesh.surface_set_material(si, sm)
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
    g = g.lerp(Color(0.5, 0.5, 0.46), clampf((h - 2.8) * 0.5, 0.0, 1.0))
    return g.lerp(Color(0.36, 0.36, 0.38), 1.0 - smoothstep(34.0, 52.0, Vector2(x, z).distance_to(town)))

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
    var ta := "res://assets/textures/ground_albedo.jpg"
    if ResourceLoader.exists(ta):
        m.albedo_texture = load(ta) as Texture2D
        m.uv1_triplanar = true
        m.uv1_scale = Vector3(0.16, 0.16, 0.16)
        m.albedo_color = Color(1.5, 1.5, 1.5)
        var tn := "res://assets/textures/ground_normal.jpg"
        if ResourceLoader.exists(tn):
            m.normal_enabled = true
            m.normal_texture = load(tn) as Texture2D
    else:
        _detail(m)
    mi.material_override = m
    add_child(mi)

func _detail(m: StandardMaterial3D) -> void:
    var n1 := FastNoiseLite.new()
    n1.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
    n1.frequency = 0.035
    n1.fractal_octaves = 4
    var n2 := FastNoiseLite.new()
    n2.noise_type = FastNoiseLite.TYPE_CELLULAR
    n2.frequency = 0.09
    var g := Gradient.new()
    g.set_color(0, Color(0.62, 0.66, 0.58))
    g.set_color(1, Color(1.0, 1.0, 0.95))
    var tex := NoiseTexture2D.new()
    tex.width = 512
    tex.height = 512
    tex.seamless = true
    tex.noise = n1
    tex.color_ramp = g
    m.albedo_texture = tex
    m.uv1_triplanar = true
    m.uv1_scale = Vector3(0.13, 0.13, 0.13)
    m.albedo_color = Color(1.0, 1.0, 0.96)
    var nt := NoiseTexture2D.new()
    nt.width = 512
    nt.height = 512
    nt.seamless = true
    nt.as_normal_map = true
    nt.bump_strength = 6.0
    nt.noise = n2
    m.normal_enabled = true
    m.normal_texture = nt
    m.normal_scale = 0.7

func _camps() -> void:
    for c in 7:
        var a := randf() * TAU
        var d := randf_range(35.0, 120.0)
        var cx := cos(a) * d
        var cz := sin(a) * d
        if Vector2(cx, cz).distance_to(town) < 55.0:
            continue
        for i in randi_range(3, 5):
            _place_loot(LOOT[randi() % 4], cx + randf_range(-6.0, 6.0), cz + randf_range(-6.0, 6.0))
        for i in randi_range(3, 5):
            var x := cx + randf_range(-8.0, 8.0)
            var z := cz + randf_range(-8.0, 8.0)
            var n := Props.fit(_inst(DECOR[randi() % DECOR.size()]), randf_range(1.2, 2.6))
            n.position = Vector3(x, height(x, z), z)
            n.rotation.y = randf() * TAU
            add_child(n)
            objs.append({"n": n, "x": x, "z": z, "type": "c", "hp": 9999, "r": 1.0})
    for i in 25:
        var x := randf_range(-140.0, 140.0)
        var z := randf_range(-140.0, 140.0)
        if Vector2(x, z).distance_to(town) > 50.0:
            _place_loot(LOOT[randi() % LOOT.size()], x, z)

func _place_loot(kind: String, x: float, z: float) -> void:
    if Vector2(x, z).length() < 12.0:
        return
    var h: float = LOOT_H.get(kind, 1.5)
    var n := Props.fit(_inst(kind), h)
    n.position = Vector3(x, height(x, z), z)
    n.rotation.y = randf() * TAU
    add_child(n)
    objs.append({"n": n, "x": x, "z": z, "type": "l", "kind": kind, "hp": 1, "r": maxf(0.8, float(n.get_meta("r", 0.8)) * 0.8)})

func _decor(name: String, h: float, x: float, z: float, r: float) -> void:
    var n := Props.fit(_inst(name), h)
    n.position = Vector3(x, height(x, z), z)
    n.rotation.y = randf() * TAU
    add_child(n)
    objs.append({"n": n, "x": x, "z": z, "type": "c", "hp": 9999, "r": r})

func _town() -> void:
    var letters := ["A", "B", "C", "D", "E", "F", "G", "H"]
    for gx in range(-1, 2):
        for gz in range(-1, 2):
            var cx := town.x + gx * 24.0
            var cz := town.y + gz * 24.0
            if gx == 0 and gz == 0:
                continue
            if randf() < 0.12:
                continue
            var n := Props.fit(_inst("city/building_" + letters[randi() % 8]), randf_range(8.0, 13.0))
            var r: float = float(n.get_meta("r", 4.0))
            if r > 10.5:
                n.scale *= 10.5 / r
                r = 10.5
            n.position = Vector3(cx, height(cx, cz), cz)
            n.rotation.y = (randi() % 4) * PI / 2.0
            add_child(n)
            objs.append({"n": n, "x": cx, "z": cz, "type": "c", "hp": 9999, "r": r * 0.85})
            sleepers.append(Vector3(cx + randf_range(-9.0, 9.0), 0.0, cz + randf_range(-9.0, 9.0)))
    for i in 9:
        _place_loot(CARS[randi() % CARS.size()], town.x + randf_range(-36.0, 36.0), town.y + randf_range(-36.0, 36.0))
    for i in 8:
        _place_loot("city/dumpster", town.x + randf_range(-34.0, 34.0), town.y + randf_range(-34.0, 34.0))
    for i in 8:
        _place_loot("city/box_" + ["A", "B"][randi() % 2], town.x + randf_range(-34.0, 34.0), town.y + randf_range(-34.0, 34.0))
    for i in 8:
        _decor("city/streetlight", 5.0, town.x + randf_range(-36.0, 36.0), town.y + randf_range(-36.0, 36.0), 0.4)
    for i in 5:
        _decor("city/firehydrant", 0.9, town.x + randf_range(-34.0, 34.0), town.y + randf_range(-34.0, 34.0), 0.4)
    for i in 4:
        _decor("city/bench", 1.0, town.x + randf_range(-30.0, 30.0), town.y + randf_range(-30.0, 30.0), 0.9)
    for i in 8:
        _decor("city/trash_" + ["A", "B"][randi() % 2], 0.9, town.x + randf_range(-34.0, 34.0), town.y + randf_range(-34.0, 34.0), 0.5)
    _decor("city/watertower", 14.0, town.x + 30.0, town.y - 30.0, 3.0)

func _roll(kind: String) -> Dictionary:
    var r := {"wood": 0, "stone": 0, "scrap": 0, "canned": 0, "bottle": 0, "bandage": 0, "arrows": 0}
    match kind:
        "chest":
            r["wood"] = randi_range(2, 4)
            r["scrap"] = randi_range(2, 4)
            r["stone"] = randi_range(1, 3)
            r["canned"] = 1 if randf() < 0.5 else 0
            r["bottle"] = 1 if randf() < 0.4 else 0
            r["bandage"] = 1 if randf() < 0.3 else 0
            r["arrows"] = randi_range(0, 3)
        "crates_stacked":
            r["wood"] = randi_range(3, 6)
            r["scrap"] = randi_range(0, 2)
            r["arrows"] = randi_range(0, 2)
        "box_large":
            r["scrap"] = randi_range(1, 3)
            r["stone"] = randi_range(0, 2)
            r["canned"] = 1 if randf() < 0.3 else 0
            r["bandage"] = 1 if randf() < 0.2 else 0
        "barrel_large":
            r["stone"] = randi_range(2, 4)
            r["bottle"] = 1 if randf() < 0.4 else 0
        "city/dumpster":
            r["scrap"] = randi_range(1, 3)
            r["canned"] = 1 if randf() < 0.3 else 0
            r["bottle"] = 1 if randf() < 0.3 else 0
            r["bandage"] = 1 if randf() < 0.15 else 0
        "city/box_A", "city/box_B":
            r["wood"] = randi_range(1, 2)
            r["scrap"] = randi_range(1, 2)
            r["canned"] = 1 if randf() < 0.25 else 0
        _:
            if kind.begins_with("city/car"):
                r["scrap"] = randi_range(2, 5)
                r["bottle"] = 1 if randf() < 0.3 else 0
                r["bandage"] = 1 if randf() < 0.25 else 0
                r["arrows"] = randi_range(0, 2)
            else:
                r["wood"] = randi_range(1, 3)
                r["scrap"] = randi_range(0, 1)
    return r

func open_loot(o: Dictionary, p: Player) -> void:
    var r := _roll(str(o["kind"]))
    var names := {"wood": "odun", "stone": "taş", "scrap": "hurda", "canned": "konserve", "bottle": "su", "bandage": "bandaj", "arrows": "ok"}
    var parts: Array = []
    for k in r:
        var n: int = int(r[k])
        if n > 0:
            p.set(k, int(p.get(k)) + n)
            parts.append("%d %s" % [n, names[k]])
    if parts.is_empty():
        parts.append("boş çıktı")
    message.emit("Loot: " + ", ".join(parts))
    (o["n"] as Node3D).queue_free()
    objs.erase(o)

func add_wall(pos: Vector3, yaw: float) -> void:
    if walls.size() >= 40:
        var old: Dictionary = walls.pop_front()
        (old["n"] as Node3D).queue_free()
    var n := Props.fit(_inst("barrier"), 1.7)
    n.position = pos
    n.rotation.y = yaw
    add_child(n)
    walls.append({"n": n, "x": pos.x, "z": pos.z, "hp": 30.0, "r": 1.4})

func hurt_wall(b: Dictionary, dmg: float) -> void:
    b["hp"] = float(b["hp"]) - dmg
    if float(b["hp"]) <= 0.0 and walls.has(b):
        (b["n"] as Node3D).queue_free()
        walls.erase(b)
        wall_broken.emit(Vector3(float(b["x"]), 0.5, float(b["z"])))
