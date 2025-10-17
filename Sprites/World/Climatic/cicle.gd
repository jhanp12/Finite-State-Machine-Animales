extends DirectionalLight3D

@export var duracion_ciclo_minutos: float = 30.00
@export var cloud_check_interval: float = 300.0 # Aumentado a 5 minutos entre chequeos
@export var cloud_probability: float = 0.3
@export var rain_probability: float = 0.5
@export var cloud_persist_probability: float = 0.8 # Nueva: Probabilidad de persistencia de nubes
@export var rain_persist_probability: float = 0.7 # Nueva: Probabilidad de persistencia de lluvia

var dias_completados: int = 0
var tiempo_transcurrido: float = 0.0
var ultimo_segundo_impreso: int = -1
var es_dia: bool = true
var nubes_activas: bool = false

@onready var animation_player: AnimationPlayer = $"../AnimationPlayer"
@onready var sky_material: ShaderMaterial = $"../WorldEnvironment".environment.sky.sky_material
@onready var timer: Timer = $Timer
@onready var particulas_lluvia: GPUParticles3D = $"../Player/particulas lluvia"

func _ready():
	animation_player.animation_finished.connect(_al_completar_ciclo)
	configurar_velocidad_animacion()
	animation_player.play("DayNightCycle")
	timer.wait_time = cloud_check_interval
	timer.timeout.connect(_manejar_nubes)
	timer.start()
	print("¡Nuevo día comenzado! Día: 0")

func _manejar_nubes():
	if nubes_activas:
		# Manejar persistencia de nubes y lluvia
		if randf() <= cloud_persist_probability:
			# Mantener nubes, manejar lluvia
			if particulas_lluvia.emitting:
				if randf() > rain_persist_probability:
					desactivar_lluvia()
			else:
				if randf() <= rain_probability:
					activar_lluvia()
		else:
			desactivar_nubes()
			desactivar_lluvia()
	else:
		# Intentar activar nuevas nubes
		if randf() <= cloud_probability:
			activar_nubes()
			if randf() <= rain_probability:
				activar_lluvia()
		else:
			desactivar_nubes()
			desactivar_lluvia()

func activar_nubes():
	nubes_activas = true
	sky_material.set_shader_parameter("cloud_opacity", 0.5)
	print("Nubes apareciendo")

func desactivar_nubes():
	nubes_activas = false
	sky_material.set_shader_parameter("cloud_opacity", 0.0)
	print("Nubes desapareciendo")

func activar_lluvia():
	var cantidad_lluvia = randi_range(70, 200)
	particulas_lluvia.amount = cantidad_lluvia
	particulas_lluvia.emitting = true
	print("Lluvia iniciada - Intensidad: ", cantidad_lluvia)

func desactivar_lluvia():
	particulas_lluvia.emitting = false
	print("Lluvia detenida")

func configurar_velocidad_animacion():
	var duracion_total_segundos = duracion_ciclo_minutos * 60.0
	var duracion_animacion_base = animation_player.get_animation("DayNightCycle").length
	animation_player.speed_scale = duracion_animacion_base / duracion_total_segundos

func _process(delta):
	var light_dir = global_transform.basis.z.normalized()
	sky_material.set_shader_parameter("light_direction", light_dir)
	
	actualizar_propiedades_luz(light_dir)
	actualizar_tiempo(delta)
	actualizar_estado_dia_noche(light_dir.y)
	
	var in_game_dias = dias_completados + (tiempo_transcurrido / (duracion_ciclo_minutos * 60.0))
	sky_material.set_shader_parameter("dias_transcurridos", in_game_dias)

func actualizar_propiedades_luz(light_dir: Vector3):
	var sun_elevation = light_dir.y
	var intensidad = clamp(abs(sun_elevation) * (2.0 if sun_elevation > 0.0 else 0.5), 0.1, 1.5)
	light_energy = lerp(light_energy, intensidad, 0.1)
	
	light_color = Color(
		1.0,
		clamp(sun_elevation + 0.5, 0.0, 1.0),
		clamp(sun_elevation * 0.8 + 0.2, 0.1, 0.9)
	)

func actualizar_tiempo(delta: float):
	tiempo_transcurrido += delta
	var segundos_actuales = int(tiempo_transcurrido)
	
	if segundos_actuales != ultimo_segundo_impreso:
		ultimo_segundo_impreso = segundos_actuales
		var in_game_horas = fmod(6.0 + (tiempo_transcurrido / (duracion_ciclo_minutos * 60.0)) * 24.0, 24.0)
		var hora_actual = int(in_game_horas)
		var minutos_actual = int((in_game_horas - hora_actual) * 60)
		
		if minutos_actual % 60 == 0:
			var periodo = "AM" if hora_actual < 12 else "PM"
			var hora_12h = 12 if hora_actual % 12 == 0 else hora_actual % 12
			print("Hora: %02d:00 %s" % [hora_12h, periodo])

func actualizar_estado_dia_noche(sun_elevation: float):
	var nuevo_estado = sun_elevation > 0.0
	if nuevo_estado != es_dia:
		es_dia = nuevo_estado
		print(">> Amanece <<" if es_dia else ">> Anochece <<")

func _al_completar_ciclo(nombre_animacion):
	if nombre_animacion == "DayNightCycle":
		dias_completados += 1
		print("------------------\nDía completado: %d\n------------------" % dias_completados)
		print("¡Nuevo día comenzado! Día: %d" % dias_completados)
		tiempo_transcurrido = 0.0
		ultimo_segundo_impreso = -1
		es_dia = true
		desactivar_nubes()
		desactivar_lluvia()
