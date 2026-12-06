extends Node3D
## Gece Nobeti: gun/gece dongusu, kamera, isik, kalite ayari ve oyun akisi.
const UPG := ["Kalin deri: +30 can", "Keskin balta: +1 hasar", "Hafif ayak: +12% hiz", "Sifa: cani doldur", "Bol hasat: +6 odun, +4 tas"]
var world: World
var player: Player
var hud: Hud
var zombies: Array = []
var sun: DirectionalLight3D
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
const COL_DAY := Color(0.53, 0.72, 0.91)
const COL_NIGHT := Color(0.03, 0.05, 0.1)

func _ready() -> void:
    var we := WorldEnvironment.new()
    env = Environment.new()
    sky_mat = ProceduralSkyMaterial.new()
    var sky := Sky.new()
    sky.sky_material = sky_mat
    env.background_mode = Environment.BG_SKY
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.tonemap_mode = Environment.TONE_MAPPER_ACES
    env.glow_enabled = true
    env.glow_bloom = 0.1
    env.fog_enabled = true
    env.fog_density = 0.012
    env.adjustment_enabled = true
    env.adjustment_contrast = 1.1
    env.adjustment_saturation = 1.1
    we.environment = env
    add_child(we)
    sun = DirectionalLight3D.new()
    sun.shadow_enabled = true
    sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
    sun.directional_shadow_max_distance = 60.0
    add_child(sun)
    cam = Camera3D.new()
    cam.fov = 50.0
    cam.far = 220.0
    add_child(cam)
    cam.current = true
    world = World.new()
    add_child(world)
    player = Player.new()
    add_child(player)
    hud = Hud.new()
    add_child(hud)
    hud.picked.connect(_on_pick)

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
    player.step(dt, _dir(), world)
    if hud.holding or Input.is_key_pressed(KEY_SPACE):
        player.attack(world, zombies)
    if sh < 0.0:
        sp -= dt
        if sp <= 0.0 and zombies.size() < 4 + day * 2:
            _spawn()
            sp = maxf(0.8, 2.4 - day * 0.18)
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
    if player.hp <= 0.0:
        over = true
        hud.show_over(day, kills)
    var col := COL_NIGHT.lerp(COL_DAY, k)
    sky_mat.sky_top_color = col
    sky_mat.sky_horizon_color = col.lerp(Color(1, 0.8, 0.6), 0.25 * k)
    sky_mat.ground_horizon_color = sky_mat.sky_horizon_color
    sky_mat.ground_bottom_color = col * 0.5
    env.fog_light_color = col
    env.fog_density = 0.022 - k * 0.012
    sun.light_energy = 0.05 + k * 1.3
    var p := player.position
    var s := Vector3(cos(ph * TAU) * 0.7, 0.3 + maxf(0.0, sh), 0.4).normalized()
    sun.look_at_from_position(p + s * 50.0, p, Vector3.UP)
    var target := p + Vector3(0, 11, 9.5)
    cam.position = cam.position.lerp(target, 0.18) if cam.position.length() > 0.0 else target
    cam.look_at(p + Vector3(0, 1.2, 0), Vector3.UP)
    hud.set_stats(player, day, ph, sh < 0.0)

func _spawn() -> void:
    var a := randf() * TAU
    var d := 26.0 + randf() * 8.0
    var z := Zombie.new()
    z.hp = 2.0 + day
    z.position = player.position + Vector3(cos(a) * d, 0, sin(a) * d)
    add_child(z)
    zombies.append(z)