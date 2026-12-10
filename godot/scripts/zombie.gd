class_name Zombie extends Node3D
## Dusman: zombi, kosucu, dev (boss) ve yarasa. Hepsi geceleri kirmizi parlar. Barikatlari kemirir.
const KINDS := {
    "zombi": {"model": "zombie", "h": 1.8, "spd": 1.0, "hp": 1.0, "dmg": 1.0, "move": "walk", "atk": "punch", "glow": Color(0.9, 0.15, 0.1), "fly": 0.0},
    "kosucu": {"model": "minion-c01", "h": 1.5, "spd": 1.8, "hp": 0.6, "dmg": 0.8, "move": "movement", "atk": "movement", "glow": Color(1.0, 0.45, 0.05), "fly": 0.0},
    "dev": {"model": "minion-d01", "h": 3.2, "spd": 0.65, "hp": 5.0, "dmg": 2.2, "move": "movement", "atk": "movement", "glow": Color(0.8, 0.1, 0.6), "fly": 0.0},
    "yarasa": {"model": "bat", "h": 0.9, "spd": 1.6, "hp": 0.5, "dmg": 0.6, "move": "clip", "atk": "clip", "glow": Color(0.9, 0.1, 0.2), "fly": 2.0},
}
var kind := "zombi"
var sleep := false
var night := true
var hp := 3.0
var cd := 0.0
var wt := 0.0
var anim: AnimationPlayer
var cur := ""
var mv := ""
var at := ""
var idl := ""
var info: Dictionary
var tt := randf() * 6.0

func _ready() -> void:
    info = KINDS[kind]
    var mname: String = info["model"]
    var mvn: String = info["move"]
    var atn: String = info["atk"]
    if kind == "zombi" and ResourceLoader.exists("res://assets/models/ual2.glb"):
        mname = "ual2"
        mvn = "Zombie_Walk_Fwd"
        atn = "Zombie_Scratch"
        idl = "Zombie_Idle"
    var m := Props.fit((load("res://assets/models/%s.glb" % mname) as PackedScene).instantiate() as Node3D, float(info["h"]))
    add_child(m)
    Props.glow(m, info["glow"], 0.5)
    var ap := m.find_children("*", "AnimationPlayer", true, false)
    if ap.size() > 0:
        anim = ap[0] as AnimationPlayer
        for a in anim.get_animation_list():
            anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
        var names := anim.get_animation_list()
        mv = mvn if anim.has_animation(mvn) else (names[0] if names.size() > 0 else "")
        at = atn if anim.has_animation(atn) else mv
        if idl != "" and not anim.has_animation(idl):
            idl = ""
        play(idl if sleep and idl != "" else mv)

func play(n: String) -> void:
    if anim == null or n == "" or cur == n or not anim.has_animation(n):
        return
    cur = n
    anim.play(n, 0.2)

func step(dt: float, p: Player, day: int, w: World) -> void:
    tt += dt
    wt -= dt
    var d := p.position - position
    d.y = 0.0
    if sleep:
        if d.length() < 16.0:
            sleep = false
        else:
            if idl != "":
                play(idl)
            position.y = World.height(position.x, position.z)
            return
    var dm := float(info["dmg"])
    var sp := minf(1.8 + day * 0.2, 4.2) * float(info["spd"])
    var blocked := false
    if d.length() > 1.4:
        position += d.normalized() * sp * dt
    for b in w.walls:
        var dx: float = position.x - float(b["x"])
        var dz: float = position.z - float(b["z"])
        var dd := sqrt(dx * dx + dz * dz)
        var m: float = float(b["r"]) + 0.5
        if dd < m and float(info["fly"]) == 0.0:
            blocked = true
            if dd > 0.0:
                position.x = float(b["x"]) + dx / dd * m
                position.z = float(b["z"]) + dz / dd * m
            if wt <= 0.0:
                Sfx.p("impact_plank_medium_000", -8.0)
                wt = 0.6
            w.hurt_wall(b, 5.0 * dm * dt)
            break
    if blocked:
        play(at)
    elif d.length() > 1.4:
        play(mv)
    else:
        play(at)
        cd -= dt
        if cd <= 0.0:
            p.damage((7.0 + day) * dm)
            cd = 1.0
    position.y = World.height(position.x, position.z) + float(info["fly"]) * (1.0 + 0.15 * sin(tt * 5.0))
    rotation.y = atan2(d.x, d.z)
