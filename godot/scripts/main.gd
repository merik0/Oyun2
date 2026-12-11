extends Node3D
## Gece Nobeti: gunduz loot ve insa, gece savunma, 7. gece Kan Ayi. Isik, kamera, ses ve kalite ayari.
const UPG := ["Kalın deri: +30 can", "Keskin balta: +1 hasar", "Hafif ayak: +12% hız", "Şifa: canı doldur", "Bol hasat: +6 odun, +4 taş"]
const DAY_LEN := 150.0
const SAVE_PATH := "user://gece_nobeti.json"
const P_INT := ["wood", "stone", "scrap", "canned", "bottle", "bandage", "arrows", "bullets", "tool_tier", "armor"]
const P_FLOAT := ["hp", "max_hp", "stamina", "food", "water", "dmg_bonus", "spd"]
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
var sfx: Sfx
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
var yaw := 0.0
var pitch := 0.0
var fps_mode := true
var warn := 0.0
var shake := 0.0
var foot := 0.0
var groan := 3.0
var save_t := 0.0
var loaded: Dictionary = {}
const COL_DAY := Color(0.42, 0.62, 0.9)
const COL_NIGHT := Color(0.07, 0.1, 0.22)
const COL_BLOOD := Color(0.32, 0.04, 0.06)

func _ready() -> void:
    Fx.root = self
    sfx = Sfx.new()
    add_child(sfx)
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
    env.fog_sun_scatter = 0.25
    env.fog_sky_affect = 0.6
    env.adjustment_enabled = true
    env.adjustment_contrast = 1.08
    env.adjustment_saturation = 1.02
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
    cam.near = 0.05
    add_child(cam)
    cam.current = true
    loaded = _read_save()
    world = World.new()
    world.world_seed = int(loaded["seed"]) if not loaded.is_empty() else randi()
    world.removed = loaded.get("removed", [])
    add_child(world)
    player = Player.new()
    add_child(player)
    hud = Hud.new()
    add_child(hud)
    hud.picked.connect(_on_pick)
    hud.slot_pressed.connect(_slot)
    hud.craft.connect(_craft)
    hud.bag_pressed.connect(_open_bag)
    hud.toggle_cam.connect(func() -> void: fps_mode = not fps_mode)
    player.note.connect(hud.banner)
    player.attach_view(cam)
    if loaded.is_empty():
        for sp_pos in world.sleepers:
            _spawn_sleeper(sp_pos)
    player.hurt.connect(_on_hurt)
    player.shake.connect(func(a: float) -> void: shake = maxf(shake, a))
    world.message.connect(hud.banner)
    world.wall_broken.connect(_on_wall_broken)
    if not loaded.is_empty():
        _apply_save()
        hud.banner("Kayıt yüklendi: Gün %d" % day)

func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_WM_GO_BACK_REQUEST:
        _save()

func _read_save() -> Dictionary:
    if not FileAccess.file_exists(SAVE_PATH):
        return {}
    var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if f == null:
        return {}
    var data: Variant = JSON.parse_string(f.get_as_text())
    if data is Dictionary and int((data as Dictionary).get("v", 0)) == 1:
        return data as Dictionary
    return {}

func _save() -> void:
    if over or player == null or world == null:
        return
    var p := {}
    for k in P_INT:
        p[k] = int(player.get(k))
    for k in P_FLOAT:
        p[k] = float(player.get(k))
    p["has_pistol"] = player.has_pistol
    p["x"] = player.position.x
    p["z"] = player.position.z
    var present := {}
    for o in world.objs:
        present[int(o["id"])] = true
    var removed: Array = []
    for i in world.total:
        if not present.has(i):
            removed.append(i)
    var wl: Array = []
    for b in world.walls:
        wl.append([float(b["x"]), float(b["z"]), (b["n"] as Node3D).rotation.y, float(b["hp"])])
    var fl: Array = []
    for fr in fires:
        fl.append([(fr as Node3D).position.x, (fr as Node3D).position.z])
    var sl: Array = []
    for z in zombies:
        if not z.night and z.hp > 0.0:
            sl.append([z.position.x, z.position.z, z.hp])
    var data := {"v": 1, "seed": world.world_seed, "t": t, "day": day, "kills": kills, "was_night": was_night, "boss_done": boss_done,
        "yaw": yaw, "player": p, "removed": removed, "walls": wl, "fires": fl, "sleepers": sl}
    var tmp := SAVE_PATH + ".tmp"
    var f := FileAccess.open(tmp, FileAccess.WRITE)
    if f == null:
        return
    f.store_string(JSON.stringify(data))
    f.close()
    DirAccess.rename_absolute(tmp, SAVE_PATH)

func _delete_save() -> void:
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.remove_absolute(SAVE_PATH)

func _apply_save() -> void:
    t = float(loaded.get("t", t))
    ph = fmod(t, 1.0)
    prev = ph
    day = int(loaded.get("day", 1))
    kills = int(loaded.get("kills", 0))
    was_night = bool(loaded.get("was_night", false))
    boss_done = bool(loaded.get("boss_done", false))
    yaw = float(loaded.get("yaw", 0.0))
    var p: Dictionary = loaded.get("player", {})
    for k in P_INT:
        if p.has(k):
            player.set(k, int(p[k]))
    for k in P_FLOAT:
        if p.has(k):
            player.set(k, float(p[k]))
    player.has_pistol = bool(p.get("has_pistol", false))
    player.position = Vector3(float(p.get("x", 0.0)), 0.0, float(p.get("z", 0.0)))
    for b in loaded.get("walls", []):
        var bx: float = float(b[0])
        var bz: float = float(b[1])
        world.add_wall(Vector3(bx, World.height(bx, bz), bz), float(b[2]))
        (world.walls[world.walls.size() - 1] as Dictionary)["hp"] = float(b[3])
    for fr in loaded.get("fires", []):
        var fx: float = float(fr[0])
        var fz: float = float(fr[1])
        _make_fire(Vector3(fx, World.height(fx, fz), fz))
    for s in loaded.get("sleepers", []):
        _spawn_sleeper(Vector3(float(s[0]), 0.0, float(s[1])), float(s[2]))

func _on_hurt() -> void:
    hud.flash()
    shake = maxf(shake, 0.8)
    Sfx.p("impact_punch_heavy_002", -2.0)

func _on_wall_broken(pos: Vector3) -> void:
    Sfx.p("impact_wood_heavy_004")
    Fx.burst(pos, Color(0.55, 0.38, 0.2), 14, 4.0, 0.6)

func _dir() -> Vector2:
    var d := hud.move
    if d.length() < 0.05:
        d = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    return Vector2(d.x * cos(yaw) + d.y * sin(yaw), -d.x * sin(yaw) + d.y * cos(yaw))

func _screen(off: Vector3) -> Vector2:
    return Vector2(off.x * cos(yaw) - off.z * sin(yaw), off.x * sin(yaw) + off.z * cos(yaw))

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
            player.dmg_bonus += 1.0
        2:
            player.spd *= 1.12
        3:
            player.hp = player.max_hp
        4:
            player.wood += 6
            player.stone += 4
    Sfx.p("book_flip_1")
    hud.hide_pick()
    _save()

func _spawn_sleeper(pos: Vector3, hp0: float = -1.0) -> void:
    var z := Zombie.new()
    z.kind = "zombi"
    z.sleep = true
    z.night = false
    z.hp = hp0 if hp0 > 0.0 else 3.0 + day
    z.position = Vector3(pos.x, 0.0, pos.z)
    add_child(z)
    zombies.append(z)

func _slot(i: int) -> void:
    match i:
        0:
            player.sel = 0
        1:
            player.sel = 1
        2:
            player.eat()
        3:
            player.drink()
        4:
            player.heal()
        5:
            _build_wall()
        6:
            _build_fire()
        7:
            if player.has_pistol:
                player.sel = 7
            else:
                hud.banner("Tabanca yok: Çanta'dan üret")

func _cost_text(c: Dictionary) -> String:
    var names := {"wood": "odun", "stone": "taş", "scrap": "hurda"}
    var parts: Array = []
    for k in c:
        parts.append("%d %s" % [int(c[k]), names[k]])
    return ", ".join(parts)

func _can(c: Dictionary) -> bool:
    return player.wood >= int(c.get("wood", 0)) and player.stone >= int(c.get("stone", 0)) and player.scrap >= int(c.get("scrap", 0))

func _recipes() -> Array:
    var all: Array = [
        {"id": "axe1", "name": "Taş balta", "cost": {"wood": 3, "stone": 3}, "show": player.tool_tier == 0},
        {"id": "axe2", "name": "Demir balta", "cost": {"wood": 5, "scrap": 6}, "show": player.tool_tier == 1},
        {"id": "axe3", "name": "Çelik balta", "cost": {"wood": 6, "stone": 4, "scrap": 10}, "show": player.tool_tier == 2},
        {"id": "arrows", "name": "5 ok", "cost": {"wood": 2, "scrap": 1}, "show": true},
        {"id": "pistol", "name": "Tabanca", "cost": {"wood": 2, "scrap": 12}, "show": not player.has_pistol},
        {"id": "bullets", "name": "8 mermi", "cost": {"scrap": 3}, "show": player.has_pistol},
        {"id": "bandage", "name": "Bandaj", "cost": {"scrap": 2}, "show": true},
        {"id": "water", "name": "2 temiz su", "cost": {"wood": 2, "stone": 2}, "show": true},
        {"id": "armor1", "name": "Hurda zırh (%15)", "cost": {"wood": 2, "scrap": 4}, "show": player.armor == 0},
        {"id": "armor2", "name": "Takviyeli zırh (%30)", "cost": {"stone": 3, "scrap": 8}, "show": player.armor == 1},
        {"id": "armor3", "name": "Ağır zırh (%45)", "cost": {"stone": 6, "scrap": 14}, "show": player.armor == 2},
    ]
    var out: Array = []
    for r in all:
        if r["show"]:
            out.append({"id": r["id"], "text": "%s  (%s)" % [r["name"], _cost_text(r["cost"])], "ok": _can(r["cost"]), "cost": r["cost"]})
    return out

func _open_bag() -> void:
    hud.show_craft("Odun %d  Taş %d  Hurda %d  Ok %d  Mermi %d  Konserve %d  Su %d  Bandaj %d" % [player.wood, player.stone, player.scrap, player.arrows, player.bullets, player.canned, player.bottle, player.bandage], _recipes())

func _craft(id: String) -> void:
    var cost: Dictionary = {}
    for r in _recipes():
        if r["id"] == id:
            cost = r["cost"]
    if cost.is_empty() or not _can(cost):
        return
    player.wood -= int(cost.get("wood", 0))
    player.stone -= int(cost.get("stone", 0))
    player.scrap -= int(cost.get("scrap", 0))
    match id:
        "axe1", "axe2", "axe3":
            player.tool_tier += 1
            hud.banner("Yeni silah: %s" % Player.TOOLS[player.tool_tier])
        "arrows":
            player.arrows += 5
        "pistol":
            player.has_pistol = true
            player.bullets += 8
            hud.banner("Tabanca üretildi: 8 mermi")
        "bullets":
            player.bullets += 8
        "bandage":
            player.bandage += 1
        "water":
            player.bottle += 2
        "armor1", "armor2", "armor3":
            player.armor += 1
            hud.banner("Zırh giydin: %%%d koruma" % int(player.armor * 15))
    Sfx.p("impact_wood_heavy_000", -4.0)
    _open_bag()

func _dawn() -> void:
    day += 1
    boss_done = false
    _clear_night()
    Sfx.p("door_open_1")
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
    _make_fire(player.position)
    Sfx.p("metal_pot_1")
    hud.banner("Ateş kuruldu: yakınında iyileşirsin, zombiler yanar")

func _make_fire(pos: Vector3) -> void:
    var f := Node3D.new()
    f.position = pos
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
    Fx.flame(f)
    fires.append(f)

func _build_wall() -> void:
    if over or hud.blocked:
        return
    if player.wood < 4:
        hud.banner("Barikat için 4 odun lazım")
        return
    player.wood -= 4
    var fwd := player.fwd()
    var pos := player.position + fwd * 2.4
    pos.y = World.height(pos.x, pos.z)
    world.add_wall(pos, atan2(fwd.x, fwd.z))
    Sfx.p("impact_wood_heavy_000")
    Fx.burst(pos + Vector3(0, 0.6, 0), Color(0.55, 0.38, 0.2), 8, 3.0, 0.5)

func _kind() -> String:
    var r := randf()
    if day >= 2 and r < 0.18:
        return "yarasa"
    if day >= 2 and r < 0.4:
        return "kosucu"
    return "zombi"

func _clear_night() -> void:
    var keep: Array = []
    for z in zombies:
        if z.night:
            z.queue_free()
        else:
            keep.append(z)
    zombies = keep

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
    if Input.is_key_pressed(KEY_Q):
        yaw -= dt * 1.6
    if Input.is_key_pressed(KEY_E):
        yaw += dt * 1.6
    yaw -= hud.cam_delta.x * 0.006
    pitch = clampf(pitch - hud.cam_delta.y * 0.005, -1.2, 1.2)
    hud.cam_delta = Vector2.ZERO
    player.yaw = yaw
    player.fps = fps_mode
    if over or hud.blocked:
        return
    save_t += dt
    if save_t >= 20.0:
        save_t = 0.0
        _save()
    t += dt / DAY_LEN
    ph = fmod(t, 1.0)
    var sh := sin((ph - 0.25) * TAU)
    var k := clampf((sh + 0.25) / 0.6, 0.0, 1.0)
    if prev < 0.25 and ph >= 0.25:
        _dawn()
        prev = ph
        return
    prev = ph
    var night := sh < 0.0
    var blood := night and day % 7 == 0
    if night and not was_night:
        if blood:
            hud.banner("KAN AYI! Büyük sürü geliyor, barikatlarını hazırla")
            Sfx.p("impact_bell_heavy_000", 0.0, 0.7)
        else:
            hud.banner("Gece geliyor! Zombiler yaklaşıyor")
            Sfx.p("impact_bell_heavy_000", -2.0)
    elif was_night and not night:
        hud.banner("Gün %d başladı: loot topla, barikat kur" % day)
    was_night = night
    var mv := _dir()
    player.step(dt, mv, world)
    if mv.length() > 0.05:
        foot -= dt
        if foot <= 0.0:
            Sfx.p("footstep_grass_00%d" % randi_range(0, 1), -10.0)
            foot = 0.36
    if hud.holding or Input.is_key_pressed(KEY_SPACE):
        if player.sel == 7:
            player.shoot_pistol(zombies)
        elif player.sel == 1:
            player.shoot(zombies)
        else:
            player.attack(world, zombies)
    if night:
        if (day % 3 == 0 or blood) and not boss_done:
            boss_done = true
            for i in (3 if blood else 1):
                _spawn("dev")
            hud.banner("Dev geliyor!")
        sp -= dt
        var cap := mini(5 + day * 2, 22) + (10 if blood else 0)
        if sp <= 0.0 and zombies.size() < cap:
            _spawn(_kind())
            sp = maxf(0.35 if blood else 0.6, (1.2 if blood else 2.2) - day * 0.1)
        groan -= dt
        if groan <= 0.0 and zombies.size() > 0:
            Sfx.p("creak_1", -4.0, randf_range(0.4, 0.6))
            groan = randf_range(3.0, 6.0)
    else:
        _clear_night()
    var alive: Array = []
    for z in zombies:
        if z.hp <= 0.0:
            Fx.burst(z.position + Vector3(0, 1.0, 0), Color(0.4, 0.8, 0.3), 12, 3.5, 0.6)
            Sfx.p("impact_soft_heavy_001", -2.0, 0.7)
            z.queue_free()
            kills += 1
            player.wood += 1
        else:
            z.step(dt, player, day, world)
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
        _delete_save()
        hud.show_over(day, kills)
    var col := COL_NIGHT.lerp(COL_DAY, k)
    if blood:
        col = COL_BLOOD.lerp(COL_DAY, k)
    sky_mat.sky_top_color = col
    sky_mat.sky_horizon_color = col.lerp(Color(0.92, 0.88, 0.8), 0.55 * k)
    sky_mat.ground_horizon_color = sky_mat.sky_horizon_color
    sky_mat.ground_bottom_color = col * 0.5
    env.fog_light_color = sky_mat.sky_horizon_color.lerp(col, 0.25)
    env.fog_density = 0.014 - k * 0.004
    env.ambient_light_color = (Color(0.5, 0.25, 0.3) if blood else Color(0.32, 0.4, 0.65)).lerp(Color(1, 1, 1), k)
    env.ambient_light_energy = 0.6 + k * 0.4
    sun.light_energy = 0.05 + k * 1.3
    moon.light_color = Color(1.0, 0.35, 0.3) if blood else Color(0.55, 0.65, 1.0)
    moon.light_energy = (1.0 - k) * 0.5
    player.torch.light_energy = (1.0 - k) * 2.2
    sfx.set_drone(lerpf(-80.0, -16.0 if blood else -24.0, 1.0 - k) if night else -80.0)
    var p := player.position
    var s := Vector3(cos(ph * TAU) * 0.7, 0.3 + maxf(0.0, sh), 0.4).normalized()
    sun.look_at_from_position(p + s * 50.0, p, Vector3.UP)
    moon.look_at_from_position(p + Vector3(-20, 40, 10), p, Vector3.UP)
    shake = maxf(0.0, shake - dt * 3.0)
    var jitter := Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 0.0) * shake * 0.15
    if fps_mode:
        cam.position = p + Vector3(0, 1.65, 0) + jitter
        cam.rotation = Vector3(pitch, yaw, 0.0)
    else:
        var target := p + Vector3(sin(yaw) * 9.5, 11.0, cos(yaw) * 9.5)
        cam.position = (cam.position.lerp(target, 0.18) if cam.position.distance_to(target) < 30.0 else target) + jitter
        cam.look_at(p + Vector3(0, 1.2, 0), Vector3.UP)
    player.update_view(dt)
    hud.compass.set_yaw(yaw)
    hud.set_prompt(player.look_target(world) if fps_mode else "")
    hud.set_hotbar([player.TOOLS[player.tool_tier].get_slice(" ", 0), str(player.arrows), str(player.canned), str(player.bottle), str(player.bandage), str(int(player.wood / 4.0)), str(mini(int(player.wood / 5.0), int(player.stone / 2.0))), str(player.bullets) if player.has_pistol else "-"], player.sel)
    warn -= dt
    if warn <= 0.0 and (player.food < 15.0 or player.water < 15.0):
        hud.banner("Açlık ya da susuzluktan can kaybediyorsun! Konserve ye, su iç")
        warn = 14.0
    var arr: Array = []
    var pts: Array = []
    for z in zombies:
        var o := _screen(z.position - p)
        pts.append([o, Color(1.0, 0.2, 0.2)])
        if night and o.length() > 14.0:
            arr.append(o)
    arr.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.length() < b.length())
    for ob in world.objs:
        if ob["type"] == "l":
            pts.append([_screen(Vector3(float(ob["x"]) - p.x, 0.0, float(ob["z"]) - p.z)), Color(1.0, 0.85, 0.2)])
    for f in fires:
        pts.append([_screen((f as Node3D).position - p), Color(1.0, 0.5, 0.1)])
    for wl in world.walls:
        pts.append([_screen(Vector3(float(wl["x"]) - p.x, 0.0, float(wl["z"]) - p.z)), Color(0.7, 0.7, 0.7)])
    pts.append([_screen(Vector3(World.town.x - p.x, 0.0, World.town.y - p.z)), Color(0.4, 0.8, 1.0)])
    hud.mini.set_points(pts)
    hud.set_arrows(arr.slice(0, 6))
    var extra := "KAN AYI gecesi!" if blood else ("Kan ayına %d gün" % (7 - day % 7))
    hud.set_stats(player, day, ph, night, extra)
