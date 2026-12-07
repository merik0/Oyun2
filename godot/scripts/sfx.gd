class_name Sfx extends Node
## Ses efektleri (Kenney CC0 paketleri) ve gece ugultusu.
static var inst: Sfx
var cache := {}
var pool: Array = []
var idx := 0
var drone: AudioStreamPlayer

func _ready() -> void:
    inst = self
    for i in 12:
        var a := AudioStreamPlayer.new()
        add_child(a)
        pool.append(a)
    drone = AudioStreamPlayer.new()
    drone.stream = _make_drone()
    drone.volume_db = -80.0
    add_child(drone)
    drone.play()

static func p(n: String, db := 0.0, pitch := 1.0) -> void:
    if inst != null:
        inst._play(n, db, pitch)

func _play(n: String, db: float, pitch: float) -> void:
    if not cache.has(n):
        var path := "res://assets/audio/%s.ogg" % n
        cache[n] = load(path) if ResourceLoader.exists(path) else null
    var s = cache[n]
    if s == null:
        return
    var a := pool[idx] as AudioStreamPlayer
    idx = (idx + 1) % pool.size()
    a.stream = s
    a.volume_db = db
    a.pitch_scale = pitch * randf_range(0.93, 1.07)
    a.play()

func set_drone(db: float) -> void:
    drone.volume_db = db

func _make_drone() -> AudioStreamWAV:
    var rate := 22050
    var n := rate * 2
    var data := PackedByteArray()
    data.resize(n * 2)
    for i in n:
        var t := float(i) / rate
        var v := 0.30 * sin(TAU * 55.0 * t) + 0.18 * sin(TAU * 82.5 * t) + 0.08 * sin(TAU * 110.0 * t + 1.0) + randf_range(-0.04, 0.04)
        data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 12000.0))
    var w := AudioStreamWAV.new()
    w.format = AudioStreamWAV.FORMAT_16_BITS
    w.mix_rate = rate
    w.loop_mode = AudioStreamWAV.LOOP_FORWARD
    w.loop_end = n
    w.data = data
    return w
