class_name Minimap extends Control
## Radar: oyuncu ortada, zombi (kirmizi), loot (sari), ates (turuncu), barikat (gri).
var pts: Array = []
var rng := 55.0

func _ready() -> void:
    size = Vector2(140, 140)
    mouse_filter = Control.MOUSE_FILTER_IGNORE

func set_points(a: Array) -> void:
    pts = a
    queue_redraw()

func _draw() -> void:
    var c := size / 2.0
    draw_circle(c, 68.0, Color(0, 0, 0, 0.35))
    draw_arc(c, 68.0, 0.0, TAU, 40, Color(1, 1, 1, 0.35), 2.0)
    for e in pts:
        var o: Vector2 = e[0]
        if o.length() < rng:
            draw_circle(c + o / rng * 66.0, 3.0, e[1])
    draw_circle(c, 4.5, Color(0.4, 0.7, 1.0))
