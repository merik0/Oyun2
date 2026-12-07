class_name Hud extends CanvasLayer
## Yatay arayuz: can cubugu, bilgi, sanal joystick, vur dugmesi, guc secimi, oyun sonu.
signal picked(i: int)
signal fire_pressed
signal wall_pressed
signal zoom(dir: int)
var move := Vector2.ZERO
var holding := false
var blocked := false
var _jid := -1
var _aid := -1
var _jo := Vector2.ZERO
var hpb: ProgressBar
var info: Label
var base: Panel
var knob: Panel
var atk: Panel
var hint: Label
var pick: Control
var pbox: VBoxContainer
var over: Control
var osum: Label
var root: Control
var fire_btn: Panel
var banner_l: Label
var arrows: Array = []
var flash_r: ColorRect
var wall_btn: Panel
var mini: Minimap
var cam_delta := 0.0
var _cid := -1

func _circle(sz: float, col: Color) -> Panel:
    var p := Panel.new()
    p.size = Vector2(sz, sz)
    p.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var s := StyleBoxFlat.new()
    s.bg_color = col
    s.set_corner_radius_all(int(sz / 2.0))
    s.border_color = Color(1, 1, 1, 0.3)
    s.set_border_width_all(3)
    p.add_theme_stylebox_override("panel", s)
    return p

func _overlay() -> Control:
    var c := Control.new()
    c.set_anchors_preset(Control.PRESET_FULL_RECT)
    var bg := ColorRect.new()
    bg.color = Color(0.02, 0.03, 0.05, 0.85)
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    c.add_child(bg)
    var cc := CenterContainer.new()
    cc.set_anchors_preset(Control.PRESET_FULL_RECT)
    c.add_child(cc)
    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 12)
    cc.add_child(vb)
    c.visible = false
    root.add_child(c)
    return c

func _ready() -> void:
    root = Control.new()
    root.set_anchors_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    flash_r = ColorRect.new()
    flash_r.color = Color(0.8, 0.05, 0.05, 0.0)
    flash_r.set_anchors_preset(Control.PRESET_FULL_RECT)
    flash_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(flash_r)
    hpb = ProgressBar.new()
    hpb.position = Vector2(24, 16)
    hpb.size = Vector2(240, 20)
    hpb.show_percentage = false
    hpb.max_value = 100
    root.add_child(hpb)
    info = Label.new()
    info.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    info.size = Vector2(320, 80)
    root.add_child(info)
    base = _circle(110, Color(1, 1, 1, 0.08))
    base.visible = false
    knob = _circle(40, Color(1, 1, 1, 0.4))
    knob.position = Vector2(35, 35)
    base.add_child(knob)
    root.add_child(base)
    atk = _circle(120, Color(0.9, 0.7, 0.3, 0.25))
    var l := Label.new()
    l.text = "Vur"
    l.set_anchors_preset(Control.PRESET_FULL_RECT)
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    atk.add_child(l)
    root.add_child(atk)
    fire_btn = _circle(90, Color(1.0, 0.45, 0.1, 0.25))
    var fl := Label.new()
    fl.text = "Ateş"
    fl.set_anchors_preset(Control.PRESET_FULL_RECT)
    fl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    fl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    fire_btn.add_child(fl)
    root.add_child(fire_btn)
    wall_btn = _circle(90, Color(0.6, 0.45, 0.25, 0.3))
    var wl := Label.new()
    wl.text = "Barikat"
    wl.set_anchors_preset(Control.PRESET_FULL_RECT)
    wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    wl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    wall_btn.add_child(wl)
    root.add_child(wall_btn)
    mini = Minimap.new()
    mini.position = Vector2(14, 48)
    root.add_child(mini)
    for z in [["+", 1], ["-", -1]]:
        var zb := Button.new()
        zb.text = z[0]
        zb.custom_minimum_size = Vector2(52, 52)
        zb.name = "zoom" + str(z[1])
        zb.pressed.connect(func(): zoom.emit(int(z[1])))
        root.add_child(zb)
    banner_l = Label.new()
    banner_l.size = Vector2(600, 40)
    banner_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    banner_l.add_theme_font_size_override("font_size", 26)
    banner_l.modulate.a = 0.0
    root.add_child(banner_l)
    for i in 6:
        var a := Label.new()
        a.text = "▲"
        a.pivot_offset = Vector2(10, 14)
        a.add_theme_color_override("font_color", Color(1.0, 0.25, 0.2))
        a.add_theme_font_size_override("font_size", 22)
        a.visible = false
        root.add_child(a)
        arrows.append(a)
    hint = Label.new()
    hint.text = "Sol: yuru. Sag bos alani surukle: kamera. Vur: agac, tas, sandik ve zombiler. Gunduz loot topla, barikat kur, gece savun."
    hint.position = Vector2(300, 670)
    root.add_child(hint)
    get_tree().create_timer(9.0).timeout.connect(hint.hide)
    pick = _overlay()
    pbox = pick.get_child(1).get_child(0) as VBoxContainer
    over = _overlay()
    var ob := over.get_child(1).get_child(0) as VBoxContainer
    var ot := Label.new()
    ot.text = "Gece seni yendi"
    ot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    ot.add_theme_font_size_override("font_size", 32)
    ob.add_child(ot)
    osum = Label.new()
    osum.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    ob.add_child(osum)
    var rb := Button.new()
    rb.text = "Yeni dunya"
    rb.custom_minimum_size = Vector2(320, 64)
    rb.pressed.connect(func(): get_tree().reload_current_scene())
    ob.add_child(rb)

func _process(_dt: float) -> void:
    var sz := get_viewport().get_visible_rect().size
    atk.position = Vector2(sz.x - 170, sz.y - 170)
    info.position = Vector2(sz.x - 344, 12)
    fire_btn.position = Vector2(sz.x - 290, sz.y - 120)
    wall_btn.position = Vector2(sz.x - 290, sz.y - 225)
    (root.get_node("zoom1") as Button).position = Vector2(sz.x - 126, 78)
    (root.get_node("zoom-1") as Button).position = Vector2(sz.x - 68, 78)
    banner_l.position = Vector2(sz.x / 2.0 - 300.0, 80)
    hint.position = Vector2(sz.x / 2.0 - 260, sz.y - 40)

func _input(e: InputEvent) -> void:
    if blocked:
        return
    var sz := get_viewport().get_visible_rect().size
    if e is InputEventScreenTouch:
        var t := e as InputEventScreenTouch
        if t.pressed:
            if t.position.distance_to(fire_btn.position + Vector2(45, 45)) < 70.0:
                fire_pressed.emit()
            elif t.position.distance_to(wall_btn.position + Vector2(45, 45)) < 70.0:
                wall_pressed.emit()
            elif t.position.distance_to(atk.position + Vector2(60, 60)) < 90.0:
                _aid = t.index
                holding = true
            elif t.position.x >= sz.x * 0.5 and _cid == -1 and t.position.y > 140.0:
                _cid = t.index
            elif t.position.x < sz.x * 0.5 and _jid == -1:
                _jid = t.index
                _jo = t.position
                base.position = t.position - Vector2(55, 55)
                knob.position = Vector2(35, 35)
                base.visible = true
        else:
            if t.index == _aid:
                _aid = -1
                holding = false
            if t.index == _cid:
                _cid = -1
            if t.index == _jid:
                _jid = -1
                move = Vector2.ZERO
                base.visible = false
    elif e is InputEventScreenDrag and (e as InputEventScreenDrag).index == _cid:
        cam_delta += (e as InputEventScreenDrag).relative.x
    elif e is InputEventScreenDrag and (e as InputEventScreenDrag).index == _jid:
        var d := ((e as InputEventScreenDrag).position - _jo).limit_length(46.0)
        move = d / 46.0
        knob.position = Vector2(35, 35) + d

func set_stats(p: Player, day: int, ph: float, night: bool, extra: String) -> void:
    hpb.max_value = p.max_hp
    hpb.value = p.hp
    info.text = "Gun %d - %02d:00%s\nOdun %d - Tas %d - Hurda %d\n%s" % [day, int(ph * 24.0), " (gece)" if night else "", p.wood, p.stone, p.scrap, extra]

func show_pick(day: int, opts: Array) -> void:
    for c in pbox.get_children():
        c.queue_free()
    var tl := Label.new()
    tl.text = "Gun %d: bir guc sec" % day
    tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tl.add_theme_font_size_override("font_size", 28)
    pbox.add_child(tl)
    for i in opts.size():
        var b := Button.new()
        b.text = opts[i]
        b.custom_minimum_size = Vector2(420, 64)
        b.pressed.connect(func(): picked.emit(i))
        pbox.add_child(b)
    pick.visible = true
    blocked = true
    move = Vector2.ZERO
    holding = false

func hide_pick() -> void:
    pick.visible = false
    blocked = false

func show_over(day: int, kills: int) -> void:
    osum.text = "Gun %d - %d zombi" % [day, kills]
    over.visible = true
    blocked = true

func banner(text: String) -> void:
    banner_l.text = text
    banner_l.modulate.a = 1.0
    var tw := create_tween()
    tw.tween_interval(2.5)
    tw.tween_property(banner_l, "modulate:a", 0.0, 1.0)

func flash() -> void:
    flash_r.color.a = 0.35
    create_tween().tween_property(flash_r, "color:a", 0.0, 0.3)

func set_arrows(list: Array) -> void:
    var sz := get_viewport().get_visible_rect().size
    for i in arrows.size():
        var a := arrows[i] as Label
        if i < list.size():
            var v: Vector2 = (list[i] as Vector2).normalized()
            a.position = sz / 2.0 + v * Vector2(sz.x * 0.36, sz.y * 0.36) - Vector2(10, 14)
            a.rotation = atan2(v.x, -v.y)
            a.visible = true
        else:
            a.visible = false
