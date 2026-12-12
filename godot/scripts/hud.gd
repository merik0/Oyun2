class_name Hud extends CanvasLayer
## 7 Days to Die tarzi yatay arayuz: durum cubuklari, kisayol cubugu, pusula, nisangah, canta ve uretim ekrani.
signal picked(i: int)
signal slot_pressed(i: int)
signal craft(id: String)
signal bag_pressed
signal toggle_cam
const SLOTS := ["delapouite_sharp-axe", "carl-olsen_crossbow", "delapouite_canned-fish", "delapouite_water-flask", "lorc_bandage-roll", "delapouite_barricade", "lorc_campfire", "delapouite_revolver"]
const SLOT_NAMES := ["Balta", "Yay", "Konserve", "Su", "Bandaj", "Barikat", "Ateş", "Tabanca"]
const BAR_ICONS := ["sbed_health-normal", "lorc_sprint", "delapouite_steak", "sbed_water-drop"]
const BAR_COLS := [Color(0.8, 0.15, 0.15), Color(0.9, 0.8, 0.2), Color(0.9, 0.5, 0.15), Color(0.25, 0.55, 0.95)]
var move := Vector2.ZERO
var holding := false
var blocked := false
var cam_delta := Vector2.ZERO
var _jid := -1
var _aid := -1
var _cid := -1
var _jo := Vector2.ZERO
var root: Control
var bars: Array = []
var bar_rows: Array = []
var bar_vals: Array = []
var info_bg: Panel
var res_bg: Panel
var slots: Array = []
var slot_counts: Array = []
var info: Label
var res: Label
var base: Panel
var knob: Panel
var atk: Panel
var atk_l: Label
var hint: Label
var compass: Compass
var mini: Minimap
var cross: Label
var prompt: Label
var banner_l: Label
var flash_r: ColorRect
var bag_b: Button
var cam_b: Button
var arrows: Array = []
var pick: Control
var pbox: VBoxContainer
var craft_ov: Control
var cbox: VBoxContainer
var over: Control
var osum: Label

func _icon(n: String) -> Texture2D:
    var p := "res://assets/icons/%s.svg" % n
    return load(p) as Texture2D if ResourceLoader.exists(p) else null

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

func _box(col: Color, border: Color, bw := 2) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = col
    s.border_color = border
    s.set_border_width_all(bw)
    s.set_corner_radius_all(10)
    s.shadow_color = Color(0, 0, 0, 0.4)
    s.shadow_size = 5
    return s

func _plate(w: float, ht: float) -> Panel:
    var p := Panel.new()
    p.size = Vector2(w, ht)
    p.mouse_filter = Control.MOUSE_FILTER_IGNORE
    p.add_theme_stylebox_override("panel", _box(Color(0.03, 0.04, 0.06, 0.62), Color(1, 1, 1, 0.14), 1))
    return p

func _overlay() -> Control:
    var c := Control.new()
    c.set_anchors_preset(Control.PRESET_FULL_RECT)
    var bg := ColorRect.new()
    bg.color = Color(0.02, 0.03, 0.05, 0.88)
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    c.add_child(bg)
    var cc := CenterContainer.new()
    cc.set_anchors_preset(Control.PRESET_FULL_RECT)
    c.add_child(cc)
    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 8)
    cc.add_child(vb)
    c.visible = false
    root.add_child(c)
    return c

func _lbl(t: String, size := 22, col := Color.WHITE) -> Label:
    var l := Label.new()
    l.text = t
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", col)
    l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    l.add_theme_constant_override("outline_size", 4)
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return l

func _ready() -> void:
    root = Control.new()
    root.set_anchors_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    get_tree().node_added.connect(func(n: Node) -> void:
        if n is Button:
            (n as Button).pressed.connect(func() -> void: Sfx.p("click1", -6.0)))
    var th := Theme.new()
    var fp := "res://assets/fonts/BebasNeue-Regular.ttf"
    if ResourceLoader.exists(fp):
        th.default_font = load(fp) as Font
    th.default_font_size = 24
    th.set_stylebox("normal", "Button", _box(Color(0.05, 0.07, 0.1, 0.78), Color(1, 1, 1, 0.3), 2))
    th.set_stylebox("hover", "Button", _box(Color(0.12, 0.15, 0.2, 0.85), Color(1, 0.85, 0.4, 0.8), 2))
    th.set_stylebox("pressed", "Button", _box(Color(0.25, 0.2, 0.08, 0.9), Color(1, 0.8, 0.25), 2))
    th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
    th.set_color("font_color", "Button", Color(1, 1, 1, 0.95))
    root.theme = th
    flash_r = ColorRect.new()
    flash_r.color = Color(0.8, 0.05, 0.05, 0.0)
    flash_r.set_anchors_preset(Control.PRESET_FULL_RECT)
    flash_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(flash_r)
    compass = Compass.new()
    root.add_child(compass)
    info_bg = _plate(400.0, 36.0)
    root.add_child(info_bg)
    res_bg = _plate(236.0, 60.0)
    root.add_child(res_bg)
    info = _lbl("", 22)
    info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    info.size = Vector2(520, 30)
    root.add_child(info)
    res = _lbl("", 20, Color(0.9, 0.9, 0.7))
    res.size = Vector2(300, 60)
    root.add_child(res)
    mini = Minimap.new()
    root.add_child(mini)
    for i in 4:
        var row := Control.new()
        row.size = Vector2(244, 28)
        row.mouse_filter = Control.MOUSE_FILTER_IGNORE
        var ic := TextureRect.new()
        ic.texture = _icon(BAR_ICONS[i])
        ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        ic.size = Vector2(28, 28)
        ic.modulate = BAR_COLS[i].lightened(0.2)
        ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
        row.add_child(ic)
        var pb := ProgressBar.new()
        pb.position = Vector2(32, 3)
        pb.size = Vector2(206, 22)
        pb.show_percentage = false
        pb.max_value = 100
        pb.add_theme_stylebox_override("background", _box(Color(0.02, 0.03, 0.05, 0.7), Color(1, 1, 1, 0.22), 1))
        var fs := _box(BAR_COLS[i], BAR_COLS[i].lightened(0.35), 1)
        fs.shadow_size = 0
        pb.add_theme_stylebox_override("fill", fs)
        pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
        row.add_child(pb)
        var vl := _lbl("", 17)
        vl.position = Vector2(32, 1)
        vl.size = Vector2(206, 24)
        vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        vl.add_theme_constant_override("outline_size", 3)
        row.add_child(vl)
        bar_vals.append(vl)
        root.add_child(row)
        bar_rows.append(row)
        bars.append(pb)
    for i in 8:
        var p := Panel.new()
        p.size = Vector2(74, 74)
        p.mouse_filter = Control.MOUSE_FILTER_IGNORE
        p.add_theme_stylebox_override("panel", _box(Color(0.03, 0.04, 0.06, 0.7), Color(1, 1, 1, 0.2)))
        var ic := TextureRect.new()
        ic.texture = _icon(SLOTS[i])
        ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        ic.position = Vector2(6, 6)
        ic.size = Vector2(62, 62)
        ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
        p.add_child(ic)
        var k := _lbl(str(i + 1), 16, Color(1, 1, 1, 0.7))
        k.position = Vector2(5, 0)
        p.add_child(k)
        var c := _lbl("", 22, Color(1, 0.95, 0.6))
        c.position = Vector2(40, 46)
        p.add_child(c)
        root.add_child(p)
        slots.append(p)
        slot_counts.append(c)
    base = _circle(110, Color(1, 1, 1, 0.08))
    base.visible = false
    knob = _circle(40, Color(1, 1, 1, 0.4))
    knob.position = Vector2(35, 35)
    base.add_child(knob)
    root.add_child(base)
    atk = _circle(120, Color(0.9, 0.7, 0.3, 0.25))
    atk_l = _lbl("Vur", 28)
    atk_l.set_anchors_preset(Control.PRESET_FULL_RECT)
    atk_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    atk_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    atk.add_child(atk_l)
    root.add_child(atk)
    bag_b = Button.new()
    bag_b.text = "Çanta"
    bag_b.custom_minimum_size = Vector2(120, 46)
    bag_b.size = Vector2(120, 46)
    bag_b.pressed.connect(func(): bag_pressed.emit())
    root.add_child(bag_b)
    cam_b = Button.new()
    cam_b.text = "Bakış"
    cam_b.custom_minimum_size = Vector2(120, 46)
    cam_b.size = Vector2(120, 46)
    cam_b.pressed.connect(func(): toggle_cam.emit())
    root.add_child(cam_b)
    cross = _lbl("+", 40)
    cross.size = Vector2(40, 50)
    root.add_child(cross)
    prompt = _lbl("", 26, Color(1, 0.95, 0.6))
    prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    prompt.size = Vector2(500, 34)
    root.add_child(prompt)
    banner_l = _lbl("", 30)
    banner_l.size = Vector2(900, 40)
    banner_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    banner_l.modulate.a = 0.0
    root.add_child(banner_l)
    for i in 6:
        var a := _lbl("▲", 26, Color(1.0, 0.25, 0.2))
        a.pivot_offset = Vector2(10, 14)
        a.visible = false
        root.add_child(a)
        arrows.append(a)
    hint = _lbl("Sol: yürü. Sağ boş alan: bak. Vur: ağaç, taş, sandık, zombi. Alt çubuk: eşya, barikat, ateş. Çanta: üretim.", 20, Color(1, 1, 1, 0.85))
    hint.size = Vector2(900, 30)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    root.add_child(hint)
    get_tree().create_timer(12.0).timeout.connect(hint.hide)
    pick = _overlay()
    pbox = pick.get_child(1).get_child(0) as VBoxContainer
    craft_ov = _overlay()
    cbox = craft_ov.get_child(1).get_child(0) as VBoxContainer
    over = _overlay()
    var ob := over.get_child(1).get_child(0) as VBoxContainer
    ob.add_child(_lbl("Hayatta kalamadın", 36))
    osum = _lbl("", 26)
    ob.add_child(osum)
    var rb := Button.new()
    rb.text = "Yeni dünya"
    rb.custom_minimum_size = Vector2(320, 64)
    rb.pressed.connect(func(): get_tree().reload_current_scene())
    ob.add_child(rb)

func _process(_dt: float) -> void:
    var sz := get_viewport().get_visible_rect().size
    compass.position = Vector2(sz.x / 2.0 - 260.0, 6.0)
    info.position = Vector2(sz.x / 2.0 - 260.0, 43.0)
    info_bg.position = Vector2(sz.x / 2.0 - 200.0, 41.0)
    res_bg.position = Vector2(8.0, 158.0)
    mini.position = Vector2(14.0, 14.0)
    res.position = Vector2(16.0, 164.0)
    for i in 4:
        (bar_rows[i] as Control).position = Vector2(20.0, sz.y - 128.0 + i * 30.0)
    for i in 8:
        (slots[i] as Control).position = Vector2(sz.x / 2.0 - 320.0 + i * 80.0, sz.y - 86.0)
    atk.position = Vector2(sz.x - 160.0, sz.y - 190.0)
    bag_b.position = Vector2(sz.x - 134.0, 12.0)
    cam_b.position = Vector2(sz.x - 134.0, 64.0)
    cross.position = sz / 2.0 - Vector2(10.0, 26.0)
    prompt.position = Vector2(sz.x / 2.0 - 250.0, sz.y / 2.0 + 30.0)
    banner_l.position = Vector2(sz.x / 2.0 - 450.0, 100.0)
    hint.position = Vector2(sz.x / 2.0 - 450.0, sz.y - 130.0)

func _input(e: InputEvent) -> void:
    if blocked:
        return
    var sz := get_viewport().get_visible_rect().size
    if e is InputEventScreenTouch:
        var t := e as InputEventScreenTouch
        if t.pressed:
            for i in 8:
                if Rect2((slots[i] as Control).position, Vector2(74, 74)).has_point(t.position):
                    Sfx.p("click2", -8.0)
                    slot_pressed.emit(i)
                    return
            if t.position.distance_to(atk.position + Vector2(60, 60)) < 90.0:
                _aid = t.index
                holding = true
            elif t.position.x >= sz.x * 0.5 and _cid == -1 and t.position.y > 130.0:
                _cid = t.index
            elif t.position.x < sz.x * 0.5 and _jid == -1 and t.position.y > 140.0:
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
        cam_delta += (e as InputEventScreenDrag).relative
    elif e is InputEventScreenDrag and (e as InputEventScreenDrag).index == _jid:
        var d := ((e as InputEventScreenDrag).position - _jo).limit_length(46.0)
        move = d / 46.0
        knob.position = Vector2(35, 35) + d

func set_stats(p: Player, day: int, ph: float, night: bool, extra: String) -> void:
    (bars[0] as ProgressBar).max_value = p.max_hp
    (bars[0] as ProgressBar).value = p.hp
    (bars[1] as ProgressBar).value = p.stamina
    (bars[2] as ProgressBar).value = p.food
    (bars[3] as ProgressBar).value = p.water
    var vals := [int(p.hp), int(p.stamina), int(p.food), int(p.water)]
    for i in 4:
        (bar_vals[i] as Label).text = str(vals[i])
    info.text = "GÜN %d  %02d:00%s   %s" % [day, int(ph * 24.0), " (GECE)" if night else "", extra]
    res.text = "Odun %d   Taş %d   Hurda %d\n%s   Zırh %d%%" % [p.wood, p.stone, p.scrap, Player.TOOLS[p.tool_tier], int(p.armor * 15)]
    atk_l.text = "Ateş" if p.sel == 1 or p.sel == 7 else "Vur"
    cross.visible = p.fps

func set_hotbar(vals: Array, sel: int) -> void:
    for i in 8:
        (slot_counts[i] as Label).text = str(vals[i])
        var st: StyleBoxFlat
        if i == sel:
            st = _box(Color(0.16, 0.13, 0.05, 0.85), Color(1.0, 0.8, 0.25), 3)
            st.shadow_color = Color(1.0, 0.75, 0.15, 0.45)
            st.shadow_size = 10
        else:
            st = _box(Color(0.03, 0.04, 0.06, 0.7), Color(1, 1, 1, 0.2), 1)
        (slots[i] as Panel).add_theme_stylebox_override("panel", st)

func set_prompt(t: String) -> void:
    prompt.text = t

func show_pick(day: int, opts: Array) -> void:
    for c in pbox.get_children():
        c.queue_free()
    pbox.add_child(_lbl("Gün %d: bir beceri seç" % day, 32))
    for i in opts.size():
        var b := Button.new()
        b.text = opts[i]
        b.custom_minimum_size = Vector2(460, 64)
        b.pressed.connect(func(): picked.emit(i))
        pbox.add_child(b)
    pick.visible = true
    blocked = true
    move = Vector2.ZERO
    holding = false

func hide_pick() -> void:
    pick.visible = false
    blocked = false

func show_craft(title: String, recipes: Array) -> void:
    for c in cbox.get_children():
        c.queue_free()
    cbox.add_child(_lbl("ÇANTA VE ÜRETİM", 34, Color(1, 0.85, 0.3)))
    cbox.add_child(_lbl(title, 22, Color(0.9, 0.9, 0.7)))
    for r in recipes:
        var b := Button.new()
        b.text = str(r["text"])
        b.disabled = not bool(r["ok"])
        b.custom_minimum_size = Vector2(560, 50)
        var id := str(r["id"])
        b.pressed.connect(func(): craft.emit(id))
        cbox.add_child(b)
    var cl := Button.new()
    cl.text = "Kapat"
    cl.custom_minimum_size = Vector2(560, 50)
    cl.pressed.connect(hide_craft)
    cbox.add_child(cl)
    craft_ov.visible = true
    blocked = true
    move = Vector2.ZERO
    holding = false

func hide_craft() -> void:
    craft_ov.visible = false
    blocked = false

func show_over(day: int, kills: int) -> void:
    osum.text = "Gün %d - %d zombi öldürdün" % [day, kills]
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
