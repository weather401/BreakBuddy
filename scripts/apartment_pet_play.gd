extends RefCounted
## Coordinates shared play without consuming either pet's independent walk or meal timer.

const Pet := preload("res://scripts/apartment_pet.gd")
const Art := preload("res://scripts/pet_art.gd")
const LENGTH := 5.8
const FIRST_WAIT := 16.0
const MEET_RADIUS := 45.0
const PLAY_CENTER_RANGE := Vector2(186.0, 207.0)
const MEET_GAP := 15.5
enum Phase { WAITING, APPROACHING, PLAYING }

var phase := Phase.WAITING
var remaining := FIRST_WAIT
var _elapsed := 0.0
var _direction := 1
var _round := 0
var _cat_start := Vector2.ZERO
var _dog_start := Vector2.ZERO
var _cat: Pet
var _dog: Pet


func _init(cat: Pet, dog: Pet) -> void:
	_cat = cat
	_dog = dog


func active() -> bool:
	return phase != Phase.WAITING


func tick_interval(delta: float) -> void:
	if not active():
		remaining = maxf(0.0, remaining - delta)
		if remaining == 0.0:
			_try_approach()


func _try_approach() -> void:
	if not _cat.can_play_together() or not _dog.can_play_together():
		return
	var cat := _cat.route.position
	var dog := _dog.route.position
	if cat.distance_to(dog) > MEET_RADIUS:
		return
	var midpoint := clampf((cat.x + dog.x) * 0.5, PLAY_CENTER_RANGE.x, PLAY_CENTER_RANGE.y)
	_direction = 1 if dog.x <= cat.x else -1
	_cat_start = Vector2(midpoint + _direction * MEET_GAP * 0.5, Pet.CAT_AISLE)
	_dog_start = Vector2(midpoint - _direction * MEET_GAP * 0.5, Pet.DOG_AISLE)
	if maxf(cat.distance_to(_cat_start), dog.distance_to(_dog_start)) > MEET_RADIUS:
		return
	_cat.route.move_to(_cat_start, Pet.CAT_AISLE)
	_dog.route.move_to(_dog_start, Pet.DOG_AISLE)
	phase = Phase.APPROACHING


func advance(delta: float) -> void:
	if phase == Phase.APPROACHING:
		if not _cat.route.is_moving() and not _dog.route.is_moving():
			phase = Phase.PLAYING
			_elapsed = 0.0
		return
	if phase != Phase.PLAYING:
		return
	_elapsed += delta
	var dodge := smoothstep(1.36, 1.98, _elapsed)
	var settle := smoothstep(2.43, 3.24, _elapsed)
	var pounce := smoothstep(1.82, 2.55, _elapsed)
	_cat.route.position = _cat_start + Vector2(_direction * (dodge * 9.4 + settle * 3.6),
		sin(settle * PI) * 1.2)
	_dog.route.position = _dog_start + Vector2(_direction * pounce * 10.1, 0)
	if _elapsed >= LENGTH:
		_round += 1
		cancel()


func cancel() -> void:
	if not active():
		return
	phase = Phase.WAITING
	remaining = 50.0 + fposmod(_round * 13.0, 27.0)
	_cat.resume_after_play()
	_dog.resume_after_play()


func paint(canvas: CanvasItem, art: Art, dog: bool, beat: int, clip_x := Vector2.INF) -> void:
	var pet := _dog if dog else _cat
	if phase != Phase.PLAYING:
		pet.paint(canvas, art, beat, 1.0, Vector2.ZERO, clip_x)
		return
	var pose := Art.PairPose.ALERT
	var facing := _direction if dog else -_direction
	var lift := 0.0
	var wag := 0.0
	if dog:
		if _elapsed >= 2.72:
			pose = Art.PairPose.DOG_TILT
		elif _elapsed >= 1.82:
			pose = Art.PairPose.DOG_POUNCE
			lift = sin(smoothstep(1.82, 2.55, _elapsed) * PI) * 2.4
		elif _elapsed >= 0.28:
			pose = Art.PairPose.DOG_BOW
			wag = sin(_elapsed * 23.0) * 0.055 if _elapsed < 1.48 else 0.0
	else:
		if _elapsed >= 3.24:
			pose = Art.PairPose.CAT_GROOM
			wag = sin(_elapsed * 13.0) * 0.045
		elif _elapsed >= 1.36:
			facing = _direction
			if _elapsed < 2.10:
				pose = Art.PairPose.CAT_HOP
				lift = sin(smoothstep(1.36, 2.02, _elapsed) * PI) * 3.7
		elif _elapsed >= 0.96 or (_round % 3 == 2 and _elapsed >= 0.08 and _elapsed < 0.27):
			pose = Art.PairPose.CAT_TAP
	art.paint_pair(canvas, pet.route.position, dog, facing, pose, lift, wag)
