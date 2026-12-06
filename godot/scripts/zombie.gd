class_name Zombie extends Node3D
var hp := 3.0
var cd := 0.0
var anim: AnimationPlayer
var cur := ""

func _ready() -> void:
    var m := Props.fit((load("res://assets/models/zombie.glb") as PackedScene).instantiate() as Node3D, 1.8)
    add_child(m)
    anim = m.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
    for a in ["idle", "walk", "punch"]:
        if anim.has_animation(a):
            anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
    play("walk")

func play(n: String) -> void:
    if cur == n or not anim.has_animation(n):
        return
    cur = n
    anim.play(n, 0.2)

func step(dt: float, p: Player, day: int) -> void:
    var d := p.position - position
    d.y = 0.0
    var sp := minf(1.8 + day * 0.2, 4.2)
    if d.length() > 1.3:
        position += d.normalized() * sp * dt
        play("walk")
    else:
        play("punch")
        cd -= dt
        if cd <= 0.0:
            p.hp -= 7 + day
            cd = 1.0
    position.y = World.height(position.x, position.z)
    rotation.y = atan2(d.x, d.z)