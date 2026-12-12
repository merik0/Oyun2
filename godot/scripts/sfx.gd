class_name Sfx extends Node
## Ses efektleri (Kenney CC0 paketleri) ve gece ugultusu.
static var inst: Sfx
var cache := {}
var pool: Array = []
var idx := 0
var drone: AudioStreamPlayer
var wind: AudioStreamPlayer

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
    wind = AudioStreamPlayer.new()
    wind.stream = _make_wind()
    wind.volume_db = -30.0
    add_child(wind)
    wind.play()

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
    wind.volume_db = -30.0 if db < -70.0 else -21.0

func _make_wind() -> AudioStreamWAV:
    var rate := 22050
    var n := rate * 8
    var data := PackedByteArray()
    data.resize(n * 2)
    var a := 0.0
    var b := 0.0
    for i in n:
        var t := float(i) / rate
        a += (randf_range(-1.0, 1.0) - a) * 0.05
        b += (a - b) * 0.1
        var gust := 0.55 + 0.25 * sin(TAU * t / 8.0) + 0.2 * sin(TAU * t * 3.0 / 8.0 + 1.3)
        data.encode_s16(i * 2, int(clampf(b * 7.0 * gust, -1.0, 1.0) * 14000.0))
    var w := AudioStreamWAV.new()
    w.format = AudioStreamWAV.FORMAT_16_BITS
    w.mix_rate = rate
    w.loop_mode = AudioStreamWAV.LOOP_FORWARD
    w.loop_end = n
    w.data = data
    return w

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
