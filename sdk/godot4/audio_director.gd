# Small Hours Universal Game Asset SDK v2.1.0 (MIT) · Catalog & Docs: https://small-hours-assets.vercel.app/
class_name SmallHoursAudioDirector
extends Node
## Two music voices and a bounded SFX pool. Optional audio may be absent.
## Configure bus names and pool_size before entering the scene tree.

@export_range(1,64) var pool_size := 8
@export var music_bus := &"Music"
@export var sfx_bus := &"SFX"
var _decks: Array[AudioStreamPlayer] = []
var _pool: Array[AudioStreamPlayer] = []
var _voice := 0
var _active := 0
var _elapsed := 0.0
var _duration := 0.0
var _queued: AudioStream
var _queued_time := 0.0

## Allocate once so a burst of hits creates no additional players.
func _ready() -> void:
	for i in 2:
		_decks.append(_player(music_bus))
	for i in maxi(1,pool_size):
		_pool.append(_player(sfx_bus))
	set_process(false)

## Use Master when a game has not configured separate music and effects buses.
func _player(bus: StringName) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus if AudioServer.get_bus_index(bus) >= 0 else &"Master"
	add_child(player)
	return player

## Return linear outgoing/incoming gains for a normalized time. Their squares sum to one.
static func gains(t: float) -> Vector2:
	var angle := clampf(t,0,1) * PI * 0.5
	return Vector2(maxf(0,cos(angle)),sin(angle))

## Start a transition lasting duration seconds. While both decks are audible, keep
## only the latest request instead of replacing an audible deck with a hard cut.
func crossfade_to(stream: AudioStream, duration := 1.2) -> void:
	if not stream or _decks.is_empty():
		return
	if _duration > 0:
		_queued = stream
		_queued_time = duration
		return
	var old := _decks[_active]
	if old.playing and old.stream == stream:
		return
	var incoming := _decks[1-_active]
	incoming.stream = stream
	incoming.volume_linear = 0
	incoming.play()
	_elapsed = 0
	_duration = maxf(duration,0)
	if _duration <= 0:
		_finish()
	else:
		set_process(true)

## Advance both gains from one clock to avoid tween drift.
func _process(delta: float) -> void:
	_elapsed += delta
	var pair := gains(_elapsed/_duration)
	# AudioStreamPlayer also exposes volume_db. The trigonometric gains are
	# linear amplitudes, so applying them to the dB property would be incorrect.
	_decks[_active].volume_linear = pair.x
	_decks[1-_active].volume_linear = pair.y
	if _elapsed >= _duration:
		_finish()

## Stop the silent source, then honor any newer request.
func _finish() -> void:
	_decks[_active].stop()
	_active = 1-_active
	_decks[_active].volume_linear = 1
	_duration = 0
	set_process(false)
	var pending := _queued
	_queued = null
	if pending:
		crossfade_to(pending,_queued_time)

## Play one effect. Reuse idle voices first and steal round-robin under pressure.
## pitch_jitter is a fractional deviation around 1, clamped to ±50 percent.
func play_sfx(stream: AudioStream, pitch_jitter := 0.06) -> void:
	if not stream or _pool.is_empty():
		return
	for i in _pool.size():
		if not _pool[_voice].playing:
			break
		_voice = (_voice+1) % _pool.size()
	var player := _pool[_voice]
	_voice = (_voice+1) % _pool.size()
	player.stop()
	player.stream = stream
	var jitter := clampf(pitch_jitter,0,0.5)
	player.pitch_scale = randf_range(1-jitter,1+jitter)
	player.play()
