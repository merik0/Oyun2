class_name Compass extends Control
## Ustte kayan pusula seridi (K, KD, D, GD, G, GB, B, KB).
const DIRS := ["K", "KD", "D", "GD", "G", "GB", "B", "KB"]
var yaw := 0.0

func _ready() -> void:
    size = Vector2(520, 34)
    mouse_filter = Control.MOUSE_FILTER_IGNORE

func set_yaw(y: float) -> void:
    yaw = y
    queue_redraw()

func _draw() -> void:
    var f := get_theme_default_font()
    draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.4))
    var bearing := rad_to_deg(-yaw)
    for k in range(0, 360, 15):
        var rel := fposmod(k - bearing + 180.0, 360.0) - 180.0
        if absf(rel) < 85.0:
            var x := size.x / 2.0 + rel * 3.0
            if k % 45 == 0:
                var col := Color(1.0, 0.85, 0.3) if k == 0 else Color(1, 1, 1, 0.95)
                draw_string(f, Vector2(x - 8.0, 24.0), DIRS[k / 45], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, col)
            else:
                draw_line(Vector2(x, 24.0), Vector2(x, 32.0), Color(1, 1, 1, 0.5), 1.0)
    draw_colored_polygon(PackedVector2Array([Vector2(size.x / 2.0 - 6.0, 0.0), Vector2(size.x / 2.0 + 6.0, 0.0), Vector2(size.x / 2.0, 8.0)]), Color(1.0, 0.3, 0.2))
