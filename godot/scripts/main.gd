extends Node3D
## Gece Nobeti: gun/gece dongusu, isik, kamera, kalite ayari ve oyun akisi.
const UPG := ["Kalın deri: +30 can", "Keskin balta: +1 hasar", "Hafif ayak: +12% hız", "Şifa: canı doldur", "Bol hasat: +6 odun, +4 taş"]
var world: World
var player: Player
var hud: Hud
var zombies: Array = []
var fires: Array = []
var sun: DirectionalLight3D
var moon: DirectionalLight3D
var env: Environment
var sky_mat: ProceduralSkyMaterial
var cam: Camera3D
var t := 0.25
var prev := 0.25
var day := 1
var kills := 0
var sp := 0.0
var over := false
var offered: Array = []
var qlvl := 0
var qt := 0.0
var qc := 0
var ph := 0.25
var was_night := false
var boss_done := false
const COL_DAY := Color(0.53, 0.72, 0.91)
const COL_NIGHT := Color(0.07, 0.1, 0.22)

func _ready() -> void:
    var we := WorldEnvironment.new()
    env = Environment.new()
    sky_mat = ProceduralSkyMaterial.new()
    var sky := Sky.new()
    sky.sky_material = sky_mat
    env.background_mode = Environment.BG_SKY
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.tonemap_mode = Environment.TONE_MAPPER_ACES
    env.glow_enabled = true
    env.glow_bloom = 0.1
    env.fog_enabled = true
    env.fog_density = 0.01
    env.adjustment_enabled = true
    env.adjustment_contrast = 1.08
    env.adjustment_saturation = 1.15
    we.environment = env
    add_child(we)
    sun = DirectionalLight3D.new()
    sun.shadow_enabled = true
    sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
    sun.directional_shadow_max_distance = 60.0
    add_child(sun)
    moon = DirectionalLight3D.new()
    moon.light_color = Color(0.55, 0.65, 1.0)
    moon.light_energy = 0.0
    add_child(moon)
    cam = Camera3D.new()
    cam.fov = 50.0
    cam.far = 500.0
    add_child(cam)
    cam.current = true
    world = World.new()
    add_child(world)
    player = Player.new()
    add_child(player)
    hud = Hud.new()
    add_child(hud)
    hud.picked.connect(_on_pick)
    hud.fire_pressed.connect(_build_fire)
    player.hurt.connect(hud.flash)

func _dir() -> Vector2:
    var d := hud.move
    if d.length() < 0.05:
        d = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    return d

func _quality(dt: float) -> void:
    qt += dt
    if qt < 2.5:
        return
    qt = 0.0
    qc += 1
    var f := Engine.get_frames_per_second()
    if f < 24.0 and qlvl < 3:
        _set_q(qlvl + 1)
        qc = 0
    elif f > 57.0 and qlvl > 0 and qc > 6:
        _set_q(qlvl - 1)
        qc = 0

func _set_q(l: int) -> void:
    qlvl = l
    get_viewport().scaling_3d_scale = [1.0, 0.85, 0.7, 0.55][l]
    env.glow_enabled = l < 1
    sun.shadow_enabled = l < 2

func _on_pick(i: int) -> void:
    match int(offered[i]):
        0:
            player.max_hp += 30.0
            player.hp = player.max_hp
        1:
            player.dmg += 1.0
        2:
            player.spd *= 1.12
        3:
            player.hp = player.max_hp
        4:
            player.wood += 6
            player.stone += 4
    hud.hide_pick()

func _dawn() -> void:
    day += 1
    boss_done = false
    for z in zombies:
        z.queue_free()
    zombies.clear()
    var ids := [0, 1, 2, 3, 4]
    ids.shuffle()
    offered = ids.slice(0, 3)
    var txt: Array = []
    for i in offered:
        txt.append(UPG[int(i)])
    hud.show_pick(day, txt)

func _build_fire() -> void:
    if over or hud.blocked:
        return
    if player.wood < 5 or player.stone < 2:
        hud.banner("Ateş için 5 odun ve 2 taş lazım")
        return
    if fires.size() >= 3:
        (fires[0] as Node3D).queue_free()
        fires.pop_front()
    player.wood -= 5
    player.stone -= 2
    var f := Node3D.new()
    f.position = player.position
    var cone := CylinderMesh.new()
    cone.top_radius = 0.0
    cone.bottom_radius = 0.45
    cone.height = 0.9
    var m := MeshInstance3D.new()
    m.mesh = cone
    m.position.y = 0.45
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(1.0, 0.5, 0.1)
    mat.emission_enabled = true
    mat.emission = Color(1.0, 0.45, 0.1)
    mat.emission_energy_multiplier = 2.0
    m.material_override = mat
    var l := OmniLight3D.new()
    l.light_color = Color(1.0, 0.65, 0.3)
    l.omni_range = 12.0
    l.light_energy = 2.5
    l.position.y = 1.2
    f.add_child(m)
    f.add_child(l)
    add_child(f)
    fires.append(f)
    hud.banner("Ateş kuruldu: yakınında iyileşirsin, zombiler yanar")

func _kind() -> String:
    var r := randf()
    if day >= 2 and r < 0.18:
        return "yarasa"
    if day >= 2 and r < 0.4:
        return "kosucu"
    return "zombi"

func _spawn(k: String) -> void:
    var a := randf() * TAU
    var d := 22.0 + randf() * 8.0
    var z := Zombie.new()
    z.kind = k
    z.hp = (2.0 + day) * float(Zombie.KINDS[k]["hp"])
    z.position = player.position + Vector3(cos(a) * d, 0, sin(a) * d)
    add_child(z)
    zombies.append(z)

func _process(dt: float) -> void:
    dt = minf(dt, 0.05)
    _quality(dt)
    if over or hud.blocked:
        return
    t += dt / 110.0
    ph = fmod(t, 1.0)
    var sh := sin((ph - 0.25) * TAU)
    var k := clampf((sh + 0.25) / 0.6, 0.0, 1.0)
    if prev < 0.25 and ph >= 0.25:
        _dawn()
        prev = ph
        return
    prev = ph
    var night := sh < 0.0
    if night and not was_night:
        hud.banner("Gece geliyor! Zombiler yaklaşıyor")
    elif was_night and not night:
        hud.banner("Gün %d başladı" % day)
    was_night = night
    player.step(dt, _dir(), world)
    if hud.holding or Input.is_key_pressed(KEY_SPACE):
        player.attack(world, zombies)
    if night:
        if day % 3 == 0 and not boss_done:
            boss_done = true
            _spawn("dev")
            hud.banner("Dev geliyor!")
        sp -= dt
        if sp <= 0.0 and zombies.size() < mini(5 + day * 2, 22):
            _spawn(_kind())
            sp = maxf(0.6, 2.2 - day * 0.15)
    elif zombies.size() > 0:
        for z in zombies:
            z.queue_free()
        zombies.clear()
    var alive: Array = []
    for z in zombies:
        if z.hp <= 0.0:
            z.queue_free()
            kills += 1
            player.wood += 1
        else:
            z.step(dt, player, day)
            alive.append(z)
    zombies = alive
    for f in fires:
        var fp := (f as Node3D).position
        if player.position.distance_to(fp) < 5.0:
            player.hp = minf(player.max_hp, player.hp + 4.0 * dt)
        for z in zombies:
            if z.position.distance_to(fp) < 5.0:
                z.hp -= 1.5 * dt
    if player.hp <= 0.0:
        over = true
        hud.show_over(day, kills)
    var col := COL_NIGHT.lerp(COL_DAY, k)
    sky_mat.sky_top_color = col
    sky_mat.sky_horizon_color = col.lerp(Color(1, 0.8, 0.6), 0.25 * k)
    sky_mat.ground_horizon_color = sky_mat.sky_horizon_color
    sky_mat.ground_bottom_color = col * 0.5
    env.fog_light_color = col
    env.fog_density = 0.014 - k * 0.004
    env.ambient_light_color = Color(0.32, 0.4, 0.65).lerp(Color(1, 1, 1), k)
    env.ambient_light_energy = 0.6 + k * 0.4
    sun.light_energy = 0.05 + k * 1.3
    moon.light_energy = (1.0 - k) * 0.5
    player.torch.light_energy = (1.0 - k) * 2.2
    var p := player.position
    var s := Vector3(cos(ph * TAU) * 0.7, 0.3 + maxf(0.0, sh), 0.4).normalized()
    sun.look_at_from_position(p + s * 50.0, p, Vector3.UP)
    moon.look_at_from_position(p + Vector3(-20, 40, 10), p, Vector3.UP)
    var target := p + Vector3(0, 11, 9.5)
    cam.position = cam.position.lerp(target, 0.18) if cam.position.length() > 0.0 else target
    cam.look_at(p + Vector3(0, 1.2, 0), Vector3.UP)
    var arr: Array = []
    if night:
        var near: Array = []
        for z in zombies:
            var d: Vector3 = z.position - p
            if Vector2(d.x, d.z).length() > 14.0:
                near.append(Vector2(d.x, d.z))
        near.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.length() < b.length())
        arr = near.slice(0, 6)
    hud.set_arrows(arr)
    hud.set_stats(player, day, ph, night)
