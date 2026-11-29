extends Node2D
## Real 2D lights: a pool of PointLight2D nodes placed from each area's light list,
## plus a CanvasModulate that darkens the world at night so the lights matter.

var pool: Array = []
var tex: GradientTexture2D
var cm: CanvasModulate


func _ready() -> void:
	var g = Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.35, Color(1, 1, 1, 0.55))
	tex = GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64


## lights: [[x, y, radius, Color, energy], ...] in world units; ambient: world tint.
func sync(lights: Array, offset: Vector2, ambient: Color, enabled: bool) -> void:
	if cm == null:
		cm = CanvasModulate.new()
		get_parent().get_parent().add_child(cm)
	cm.color = ambient if enabled else Color.WHITE
	var n = lights.size() if enabled else 0
	while pool.size() < n:
		var l = PointLight2D.new()
		l.texture = tex
		l.blend_mode = Light2D.BLEND_MODE_ADD
		add_child(l)
		pool.append(l)
	for i in pool.size():
		var l: PointLight2D = pool[i]
		if i >= n:
			l.visible = false
			continue
		var q = lights[i]
		l.visible = true
		l.position = Vector2(q[0], q[1]) + offset
		l.texture_scale = q[2] * 2.0 / 64.0
		l.color = q[3]
		l.energy = q[4]
