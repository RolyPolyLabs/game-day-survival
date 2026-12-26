extends AudioStreamPlayer

var auto_music := false:
	set(value):
		auto_music = value
		if auto_music and not playing:
			play()
		elif not auto_music:
			stop()
