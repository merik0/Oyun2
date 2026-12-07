class_name Player extends Node3D
var hp := 100.0
var max_hp := 100.0
var wood := 0
var scrap := 0
var stone := 0
var dmg := 1.0
var spd := 5.2
var cd := 0.0
var atk := 0.0
var face := 0.0
var anim: AnimationPlayer
var cur := ""
var torch: OmniLight3D
signal hurt
signal shake(a: float)

func _ready() -> void:
    var m := Props.fit((load("res://assets/models/knight.glb") as PackedScene).instantiate() as Node3D, 1.9)
    add_child(m)
    anim = m.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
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

func damage(a: float) -> void:
    hp -= a
    hurt.emit()

func play(n: String, speed := 1.0) -> void:
    if not anim.has_animation(n) or (cur == n and anim.is_playing()):
        return
    cur = n
    anim.play(n, 0.15, speed)

func step(dt: float, d: Vector2, w: World) -> void:
    cd -= dt
    atk -= dt
    if d.length() > 0.05:
        position.x += d.x * spd * dt
        position.z += d.y * spd * dt
        face = atan2(d.x, d.y)
    _push(w.objs)
    _push(w.walls)
    position.x = clampf(position.x, -150.0, 150.0)
    position.z = clampf(position.z, -150.0, 150.0)
    position.y = World.height(position.x, position.z)
    rotation.y = face
    if atk <= 0.0:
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

func attack(w: World, zs: Array) -> void:
    if cd > 0.0:
        return
    cd = 0.55
    atk = 0.45
    play("1H_Melee_Attack_Slice_Diagonal", 1.4)
    Sfx.p("knife_slice", -4.0)
    var hit := false
    for z in zs:
        var d: Vector3 = z.position - position
        d.y = 0.0
        if d.length() < 3.0:
            z.hp -= dmg
            hit = true
            z.position += d.normalized() * 1.3
            Fx.burst(z.position + Vector3(0, 1.0, 0), Color(0.9, 0.1, 0.1), 8, 3.0, 0.4)
            Sfx.p("impact_punch_medium_002", -2.0)
            shake.emit(0.25)
    if hit:
        return
    var best = null
    var bd := 2.8
    for o in w.objs:
        var dd := Vector2(float(o.x) - position.x, float(o.z) - position.z).length()
        if dd < bd:
            bd = dd
            best = o
    if best == null:
        return
    var bp: Vector3 = (best.n as Node3D).position + Vector3(0, 1.0, 0)
    if best.type == "c":
        Sfx.p("impact_plank_medium_000", -6.0)
        return
    if best.type == "l":
        Sfx.p("handle_coins")
        Sfx.p("metal_latch", -4.0)
        Fx.burst(bp, Color(1.0, 0.85, 0.2), 14, 4.0, 0.7)
        w.open_loot(best, self)
        return
    if best.type == "s":
        Sfx.p("impact_mining_000", -2.0)
        Fx.burst(bp, Color(0.65, 0.65, 0.65), 8, 3.0, 0.5)
    else:
        Sfx.p("chop", -2.0)
        Fx.burst(bp, Color(0.55, 0.38, 0.2), 8, 3.0, 0.5)
    best.hp -= 1
    if best.hp <= 0:
        best.n.queue_free()
        w.objs.erase(best)
        if best.type == "w":
            wood += 2
        elif best.type == "s":
            stone += 2
        else:
            hp = minf(max_hp, hp + 12.0)
    else:
        best.n.scale *= 0.93
