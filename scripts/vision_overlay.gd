extends ColorRect
## Overlay leve de visão que apaga.
##
## Versão otimizada: não lê a textura da tela nem faz blur em tela cheia.
## O túnel visual é só um gradiente radial em shader, muito mais barato
## para GPU integrada. A perda de cor vem dos temas/alfas do cenário.

@export_range(0.0, 1.0) var vision_amount := 1.0:
	set(value):
		vision_amount = clampf(value, 0.0, 1.0)
		_update_shader()

var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	color = Color(0.0, 0.0, 0.0, 0.0)
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform float vision_amount : hint_range(0.0, 1.0) = 1.0;
uniform float time_value = 0.0;

void fragment() {
	vec2 centered = UV - vec2(0.5, 0.52);
	centered.x *= 1.35;
	float dist = length(centered);
	float tunnel_radius = mix(0.42, 0.94, pow(vision_amount, 0.72));
	float tunnel = smoothstep(tunnel_radius, tunnel_radius + mix(0.10, 0.38, vision_amount), dist);
	float alpha = tunnel * mix(0.58, 0.16, vision_amount);
	if (vision_amount > 0.05 && vision_amount < 0.30) {
		float flicker = smoothstep(0.86, 1.0, sin(time_value * 1.7 + sin(time_value * 4.3))) * 0.14;
		alpha += flicker * smoothstep(0.05, 0.55, dist);
	}
	COLOR = vec4(0.0, 0.0, 0.0, clamp(alpha, 0.0, 1.0));
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	self.material = material
	_update_shader()


func _process(delta: float) -> void:
	# Só a Fase 4 precisa animar a instabilidade; nas outras, sem custo.
	if vision_amount <= 0.05 or vision_amount >= 0.30:
		return
	_time += delta
	if material is ShaderMaterial:
		(material as ShaderMaterial).set_shader_parameter("time_value", _time)


func _update_shader() -> void:
	if material is ShaderMaterial:
		(material as ShaderMaterial).set_shader_parameter("vision_amount", vision_amount)
