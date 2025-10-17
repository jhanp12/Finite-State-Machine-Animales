extends Label

var tween: Tween = null

func show_prompt():
	# Evitar re-tween si ya está visible
	if modulate.a >= 1.0:
		return

	# Cancela tween anterior si existe
	if tween:
		tween.kill()

	tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "modulate:a", 1.0, 0.1)
	tween.connect("finished", Callable(self, "_on_tween_finished"))

func hide_prompt():
	# Evitar re-tween si ya está oculto
	if modulate.a <= 0.0:
		return

	# Cancela tween anterior si existe
	if tween:
		tween.kill()

	tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "modulate:a", 0.0, 0.1)
	tween.connect("finished", Callable(self, "_on_tween_finished"))

func _on_tween_finished():
	tween = null
