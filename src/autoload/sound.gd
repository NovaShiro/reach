extends Node
## Music and sound effects, composed for this game by tools/audio/make_audio.py and played on recorded instruments.
const POOL := 20
const TOP := {"tap": -2.0, "back": -2.0, "open": -3.0, "error": -1.0} # menu sounds sit under everything else
const DUCK := ["ult", "summon", "win", "lose"] # the music steps back for these and for every landing blow
var _music: AudioStreamPlayer
var _old: AudioStreamPlayer
var _pool: Array[AudioStreamPlayer] = []
var _i := 0
var _now := ""
var _tw: Tween
var _dip: Tween
var _takes := {} # id -> its recordings
var _last := {} # id -> [when it last played, which take]

func _ready() -> void:
	for n in ["Music", "SFX"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, n)
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Music"), AudioEffectAmplify.new())
	var lim := AudioEffectHardLimiter.new() # many blows at once never crackle
	lim.ceiling_db = -0.5
	AudioServer.add_bus_effect(0, lim)
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = "Music"
		add_child(p)
		if i == 0: _music = p
		else: _old = p
	for i in POOL:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool.append(p)
	apply()

func apply() -> void:
	for k in [["Music", "music"], ["SFX", "sfx"]]:
		var v: float = Game.setting(k[1])
		var b := AudioServer.get_bus_index(k[0])
		AudioServer.set_bus_mute(b, v <= 0.01)
		AudioServer.set_bus_volume_db(b, linear_to_db(maxf(v, 0.01)))

## One piece fades into the next.
func music(id: String) -> void:
	if id == _now: return
	_now = id
	var st: AudioStreamOggVorbis = load("res://assets/audio/music_%s.ogg" % id)
	st.loop = true
	var was := _music
	_music = _old
	_old = was
	if _tw: _tw.kill()
	_music.stream = st
	_music.volume_db = -30.0
	_music.play()
	_tw = create_tween().set_parallel()
	_tw.set_ignore_time_scale(true)
	_tw.tween_property(_music, "volume_db", 0.0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	if _old.playing:
		_tw.tween_property(_old, "volume_db", -50.0, 0.9)
		_tw.chain().tween_callback(_old.stop)

func takes(id: String) -> Array:
	if not _takes.has(id):
		var r := []
		if ResourceLoader.exists("res://assets/audio/sfx_%s.ogg" % id): r.append(load("res://assets/audio/sfx_%s.ogg" % id))
		for i in range(1, 9):
			if not ResourceLoader.exists("res://assets/audio/sfx_%s_%d.ogg" % [id, i]): break
			r.append(load("res://assets/audio/sfx_%s_%d.ogg" % [id, i]))
		_takes[id] = r
	return _takes[id]

func sfx(id: String, pitch_var := 0.05, db := 0.0) -> void:
	var all := takes(id)
	if all.is_empty():
		push_error("No sound: " + id)
		return
	var now := Time.get_ticks_msec()
	var last: Array = _last.get(id, [-1000, -1])
	var gap: int = now - int(last[0])
	if gap < 35: return # six fighters struck at once are one sound
	if gap < 110: db -= 5.0
	var n: int = 0 if all.size() == 1 else (int(last[1]) + randi_range(1, all.size() - 1)) % all.size() # never the same take twice
	_last[id] = [now, n]
	var p := _pool[_i]
	for k in POOL: # a free voice if there is one, or else the oldest
		if not _pool[(_i + k) % POOL].playing:
			p = _pool[(_i + k) % POOL]
			break
	_i = (_i + 1) % POOL
	p.stream = all[n]
	p.pitch_scale = randf_range(1.0 - pitch_var, 1.0 + pitch_var)
	p.volume_db = db + float(TOP.get(id, 0.0))
	p.play()
	if id in DUCK or id.begins_with("land_"): _duck(-7.0 if id.begins_with("land_") else -5.0)

## The music falls silent for a moment.
func hush(dur: float) -> void: _duck(-60.0, dur, 0.4)

func _duck(db: float, hold := 0.35, into := 0.05) -> void:
	var a: AudioEffectAmplify = AudioServer.get_bus_effect(AudioServer.get_bus_index("Music"), 0)
	if _dip: _dip.kill()
	_dip = create_tween().set_ignore_time_scale(true)
	_dip.tween_property(a, "volume_db", db, into)
	_dip.tween_interval(hold)
	_dip.tween_property(a, "volume_db", 0.0, 1.1).set_trans(Tween.TRANS_SINE)
