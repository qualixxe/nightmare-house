extends Node

static func apply_grunge_material(mesh_instance: MeshInstance3D, base_color: Color, scale_uv: Vector3, rough: float) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = randi()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.04
	noise.fractal_octaves = 4

	var tex := NoiseTexture2D.new()
	tex.width = 512
	tex.height = 512
	tex.seamless = true
	tex.as_normal_map = true
	tex.bump_strength = 6.0
	tex.noise = noise

	var mat := StandardMaterial3D.new()
	mat.albedo_color = base_color
	mat.roughness = rough
	mat.normal_enabled = true
	mat.normal_texture = tex
	mat.uv1_scale = scale_uv
	mat.uv1_triplanar = true

	mesh_instance.material_override = mat
