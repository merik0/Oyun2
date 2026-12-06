class_name Props extends RefCounted
## Model yardimcilari: modeli istenen boya olceklendirir ve tabanini yere oturtur.
static func _aabb(root: Node3D) -> AABB:
    var box := AABB()
    var first := true
    for mi in root.find_children("*", "MeshInstance3D", true, false):
        var t := Transform3D()
        var p: Node = mi
        while p != root and p != null:
            t = (p as Node3D).transform * t
            p = p.get_parent()
        var b: AABB = t * (mi as MeshInstance3D).get_aabb()
        box = b if first else box.merge(b)
        first = false
    return box

static func fit(n: Node3D, h: float) -> Node3D:
    var b := _aabb(n)
    var s: float = h / maxf(0.01, b.size.y)
    n.scale = Vector3.ONE * s
    n.position.y = -b.position.y * s
    var holder := Node3D.new()
    holder.add_child(n)
    return holder