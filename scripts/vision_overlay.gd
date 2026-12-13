extends ColorRect
## Overlay de visão que apaga.
##
## Usa a textura da tela para dessaturar, borrar as bordas, fechar o campo
## visual e, na Fase 4, criar uma instabilidade leve. Na Fase 5 o mundo já
## nasce preto; o overlay só mantém uma vinheta quase invisível.

@export_range(0.0, 1.0) var vision_amount := 1.0:
	set(value):
		vision_amount = clampf(value, 0.0, 1.0)
		_update_shader()

var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float vision_amount : hint_range(0.0, 1.0) = 1.0;
uniform float time_value = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 centered = uv - vec2(0.5, 0.52);
	centered.x *= 1.35;
	float dist = length(centered);

	float blur = mix(5.5, 0.0, vision_amount);
	vec4 scene = textureLod(screen_texture, uv, blur * smoothstep(0.12, 0.72, dist));
	float gray = dot(scene.rgb, vec3(0.299, 0.587, 0.114));
	float desaturate = mix(0.92, 0.08, vision_amount);
	vec3 color = mix(scene.rgb, vec3(gray), desaturate);

	float tunnel_radius = mix(0.16, 0.92, pow(vision_amount, 0.72));
	float tunnel = smoothstep(tunnel_radius, tunnel_radius + mix(0.10, 0.34, vision_amount), dist);
	float darkness = tunnel * mix(1.0, 0.08, vision_amount);

	// Na penúltima fase, a visão falha em ondas curtas.
	float flicker = 0.0;
	if (vision_amount > 0.05 && vision_amount < 0.30) {
		flicker = smoothstep(0.86, 1.0, sin(time_value * 1.7 + sin(time_value * 4.3))) * 0.16;
	}

	color *= 1.0 - darkness - flicker * smoothstep(0.05, 0.55, dist);
	COLOR = vec4(color, 1.0);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	self.material = material
	_update_shader()


func _process(delta: float) -> void:
	_time += delta
	if material is ShaderMaterial:
		(material as ShaderMaterial).set_shader_parameter("time_value", _time)


func _update_shader() -> void:
	if material is ShaderMaterial:
		(material as ShaderMaterial).set_shader_parameter("vision_amount", vision_amount)
