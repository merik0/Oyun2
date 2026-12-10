class_name Player extends Node3D
signal hurt
signal shake(a: float)
signal note(text: String)
const TOOLS := ["Paslı balta", "Taş balta", "Demir balta", "Çelik balta"]
const TOOL_DMG := [1.0, 2.0, 3.0, 5.0]
const NAMES := {"chest": "Sandık", "crates_stacked": "Kasa yığını", "box_large": "Büyük koli", "barrel_large": "Varil", "box_small": "Kutu",
    "city/dumpster": "Çöp konteyneri", "city/box_A": "Koli", "city/box_B": "Koli"}
var hp := 100.0
var max_hp := 100.0
var stamina := 100.0
var food := 100.0
var water := 100.0
var wood := 0
var stone := 0
var scrap := 0
var canned := 0
var bottle := 0
var bandage := 0
var arrows := 6
var bullets := 0
var has_pistol := false
var tool_tier := 0
var armor := 0
var dmg_bonus := 0.0
var spd := 5.2
var sprint := false
var cd := 0.0
var atk := 0.0
var face := 0.0
var sel := 0
var fps := true
var pitch := 0.0
var yaw := 0.0
var swing := 0.0
var bob := 0.0
var anim: AnimationPlayer
var cur := ""
var torch: OmniLight3D
var cam: Camera3D
var knight: Node3D
var held_axe: Node3D
var held_bow: Node3D
var held_pistol: Node3D

func _ready() -> void:
    knight = Props.fit((load("res://assets/models/knight.glb") as PackedScene).instantiate() as Node3D, 1.9)
    add_child(knight)
    anim = knight.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
    for a in ["Idle", "Running_A"]:
        if anim.has_animation(a):
            anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
    play("Idle")
    torch = OmniLight3D.new()
    torch.light_color = Color(1.0, 0.78, 0.5)
    torch.omni_range = 15.0
    torch.light_energy = 0.0
    torch.position = Vector3(0, 2.2, 0)
    add_child(torch)

func attach_view(c: Camera3D) -> void:
    cam = c
    held_axe = Props.fit_center(Props.model("wp/axe_1handed"), 0.9)
    held_bow = Props.fit_center(Props.model("wp/crossbow_1handed"), 0.7)
    cam.add_child(held_axe)
    cam.add_child(held_bow)
    if ResourceLoader.exists("res://assets/models/sv/Pistol_1.fbx"):
        held_pistol = Props.fit_center((load("res://assets/models/sv/Pistol_1.fbx") as PackedScene).instantiate() as Node3D, 0.38)
        cam.add_child(held_pistol)

func update_view(dt: float) -> void:
    knight.visible = not fps
    if held_axe == null:
        return
    held_axe.visible = fps and sel == 0
    held_bow.visible = fps and sel == 1
    if held_pistol != null:
        held_pistol.visible = fps and sel == 7
    swing = maxf(0.0, swing - dt * 3.2)
    var moving := Input.is_anything_pressed() or sprint
    bob += dt * (11.0 if sprint else 7.0)
    var by := sin(bob) * 0.012 if moving else 0.0
    held_axe.position = Vector3(0.42, -0.42 + by, -0.85 + swing * 0.25)
    held_axe.rotation = Vector3(deg_to_rad(-30.0) - swing * 1.5, deg_to_rad(15.0), deg_to_rad(-20.0))
    held_bow.position = Vector3(0.3, -0.3 + by, -0.7 + swing * 0.1)
    held_bow.rotation = Vector3(0.05 + swing * 0.2, deg_to_rad(95.0), 0.0)
    if held_pistol != null:
        held_pistol.position = Vector3(0.28, -0.26 + by, -0.62 + swing * 0.08)
        held_pistol.rotation = Vector3(swing * 0.35, deg_to_rad(180.0), 0.0)

func damage(a: float) -> void:
    hp -= a * (1.0 - 0.15 * armor)
    hurt.emit()

func play(n: String, speed := 1.0) -> void:
    if not anim.has_animation(n) or (cur == n and anim.is_playing()):
        return
    cur = n
    anim.play(n, 0.15, speed)

func fwd() -> Vector3:
    return Vector3(-sin(yaw), 0.0, -cos(yaw)) if fps else Vector3(sin(face), 0.0, cos(face))

func survive(dt: float) -> void:
    food = maxf(0.0, food - 0.22 * dt)
    water = maxf(0.0, water - 0.35 * dt)
    if food <= 0.0 or water <= 0.0:
        hp -= 1.2 * dt
    elif food > 50.0 and water > 50.0:
        hp = minf(max_hp, hp + 0.6 * dt)

func step(dt: float, d: Vector2, w: World) -> void:
    cd -= dt
    atk -= dt
    sprint = d.length() > 0.92 and stamina > 8.0
    var sp := spd * (1.55 if sprint else 1.0)
    if d.length() > 0.05:
        position.x += d.x * sp * dt
        position.z += d.y * sp * dt
        face = atan2(d.x, d.y)
    if sprint:
        stamina = maxf(0.0, stamina - 16.0 * dt)
    else:
        stamina = minf(100.0, stamina + 14.0 * dt)
    survive(dt)
    _push(w.objs)
    _push(w.walls)
    position.x = clampf(position.x, -150.0, 150.0)
    position.z = clampf(position.z, -150.0, 150.0)
    position.y = World.height(position.x, position.z)
    rotation.y = face
    if atk <= 0.0 and not fps:
        play("Running_A" if d.length() > 0.05 else "Idle")

func _push(arr: Array) -> void:
    for o in arr:
        var dx: float = position.x - float(o["x"])
        var dz: float = position.z - float(o["z"])
        var dd := sqrt(dx * dx + dz * dz)
        var m: float = float(o["r"]) + 0.45
        if dd < m and dd > 0.0:
            position.x = float(o["x"]) + dx / dd * m
            position.z = float(o["z"]) + dz / dd * m

func _front(o: Dictionary, f: Vector3) -> float:
    var dv := Vector2(float(o["x"]) - position.x, float(o["z"]) - position.z)
    var dd := dv.length() - float(o["r"]) * 0.6
    var ok := dv.normalized().dot(Vector2(f.x, f.z)) > 0.35 or dv.length() < float(o["r"]) + 1.0
    return dd if ok else 999.0

func look_target(w: World) -> String:
    var f := fwd()
    var best = null
    var bd := 3.4
    for o in w.objs:
        var dd := _front(o, f)
        if dd < bd:
            bd = dd
            best = o
    if best == null:
        return ""
    match str(best["type"]):
        "w":
            return "Ağaç"
        "s":
            return "Kaya"
        "b":
            return "Çalı (can)"
        "l":
            var k := str(best["kind"])
            return NAMES.get(k, "Araba" if k.begins_with("city/car") else "Loot") + " [Vur: aç]"
    return ""

func attack(w: World, zs: Array) -> void:
    if cd > 0.0:
        return
    cd = 0.6
    atk = 0.45
    swing = 1.0
    stamina = maxf(0.0, stamina - 6.0)
    if not fps:
        play("1H_Melee_Attack_Slice_Diagonal", 1.4)
    Sfx.p("knife_slice", -4.0)
    var f := fwd()
    var dm: float = TOOL_DMG[tool_tier] + dmg_bonus
    var hit := false
    for z in zs:
        var d: Vector3 = z.position - position
        d.y = 0.0
        if d.length() < 3.2 and (d.normalized().dot(f) > 0.3 or d.length() < 1.2):
            z.hp -= dm
            hit = true
            z.position += d.normalized() * 1.3
            Fx.burst(z.position + Vector3(0, 1.0, 0), Color(0.9, 0.1, 0.1), 8, 3.0, 0.4)
            Sfx.p("impact_punch_medium_002", -2.0)
            shake.emit(0.25)
    if hit:
        return
    var best = null
    var bd := 3.2
    for o in w.objs:
        var dd := _front(o, f)
        if dd < bd:
            bd = dd
            best = o
    if best == null:
        return
    var bp: Vector3 = (best["n"] as Node3D).position + Vector3(0, 1.0, 0)
    var ty := str(best["type"])
    if ty == "c":
        Sfx.p("impact_plank_medium_000", -6.0)
        return
    if ty == "l":
        Sfx.p("handle_coins")
        Sfx.p("metal_latch", -4.0)
        Fx.burst(bp, Color(1.0, 0.85, 0.2), 14, 4.0, 0.7)
        w.open_loot(best, self)
        return
    if ty == "s":
        Sfx.p("impact_mining_000", -2.0)
        Fx.burst(bp, Color(0.65, 0.65, 0.65), 8, 3.0, 0.5)
    else:
        Sfx.p("chop", -2.0)
        Fx.burst(bp, Color(0.55, 0.38, 0.2), 8, 3.0, 0.5)
    best["hp"] = int(best["hp"]) - (2 if tool_tier >= 2 else 1)
    if int(best["hp"]) <= 0:
        (best["n"] as Node3D).queue_free()
        w.objs.erase(best)
        if ty == "w":
            wood += 2
        elif ty == "s":
            stone += 2
        else:
            hp = minf(max_hp, hp + 12.0)
    else:
        (best["n"] as Node3D).scale *= 0.93

func shoot(zs: Array) -> void:
    if cd > 0.0:
        return
    if arrows <= 0:
        note.emit("Ok yok! Loot'ta bul ya da üret")
        cd = 0.5
        return
    arrows -= 1
    cd = 1.1
    swing = 1.0
    Sfx.p("knife_slice", -2.0, 1.8)
    var o := position + Vector3(0, 1.6, 0)
    var dir := -cam.global_transform.basis.z if (fps and cam != null) else fwd()
    var bz = null
    var bt := 45.0
    for z in zs:
        var to: Vector3 = (z.position + Vector3(0, 1.0, 0)) - o
        var t := to.dot(dir)
        if t < 0.5 or t > bt:
            continue
        if (to - dir * t).length() < 0.9:
            bt = t
            bz = z
    Fx.burst(o + dir * minf(bt, 30.0), Color(0.95, 0.9, 0.7), 5, 2.0, 0.3, 0.05)
    if bz != null:
        bz.hp -= 4.0 + dmg_bonus
        Fx.burst(bz.position + Vector3(0, 1.0, 0), Color(0.9, 0.1, 0.1), 8, 3.0, 0.4)
        Sfx.p("impact_punch_medium_002", -2.0, 1.2)
        shake.emit(0.3)

func shoot_pistol(zs: Array) -> void:
    if cd > 0.0:
        return
    if bullets <= 0:
        note.emit("Mermi yok! Hurdadan üret")
        cd = 0.5
        return
    bullets -= 1
    cd = 0.4
    swing = 1.0
    Sfx.p("impact_punch_heavy_002", -1.0, 1.7)
    var o := position + Vector3(0, 1.6, 0)
    var dir := -cam.global_transform.basis.z if (fps and cam != null) else fwd()
    var bz = null
    var bt := 60.0
    for z in zs:
        var to: Vector3 = (z.position + Vector3(0, 1.0, 0)) - o
        var t := to.dot(dir)
        if t < 0.5 or t > bt:
            continue
        if (to - dir * t).length() < 0.8:
            bt = t
            bz = z
    Fx.burst(o + dir * 0.9, Color(1.0, 0.85, 0.4), 4, 2.0, 0.15, 0.06)
    Fx.burst(o + dir * minf(bt, 40.0), Color(0.95, 0.9, 0.7), 4, 2.0, 0.25, 0.05)
    if bz != null:
        bz.hp -= 6.0 + dmg_bonus
        Fx.burst(bz.position + Vector3(0, 1.0, 0), Color(0.9, 0.1, 0.1), 8, 3.0, 0.4)
        Sfx.p("impact_punch_medium_002", -2.0, 1.4)
        shake.emit(0.3)

func eat() -> void:
    if canned <= 0:
        note.emit("Konserven yok")
        return
    canned -= 1
    food = minf(100.0, food + 40.0)
    hp = minf(max_hp, hp + 5.0)
    Sfx.p("handle_coins", -6.0, 0.6)
    note.emit("Konserve yedin")

func drink() -> void:
    if bottle <= 0:
        note.emit("Suyun yok")
        return
    bottle -= 1
    water = minf(100.0, water + 45.0)
    Sfx.p("drop_leather", -6.0)
    note.emit("Su içtin")

func heal() -> void:
    if bandage <= 0:
        note.emit("Bandajın yok")
        return
    if hp >= max_hp - 1.0:
        note.emit("Canın zaten dolu")
        return
    bandage -= 1
    hp = minf(max_hp, hp + 40.0)
    Sfx.p("book_flip_1", -4.0)
    note.emit("Bandaj sardın +40 can")
