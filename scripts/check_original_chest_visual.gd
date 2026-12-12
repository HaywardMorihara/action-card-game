extends SceneTree

const ChestVisual := preload("res://assets/art/asset_packs/rpg_asset_pack_v2.0/original_animations/ChestVisual.gd")
var failures: Array[String] = []

func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	# Applying a saved state before insertion must not be overwritten by _ready.
	var chest = ChestVisual.new()
	chest.set_open_immediate(true)
	root.add_child(chest)
	check(chest.animation == &"chest_open", "pre-tree saved-open state was overwritten")
	check(chest.frame == 0, "saved-open static animation should use its only frame")
	var initial_chest = ChestVisual.new()
	initial_chest.initially_open = true
	root.add_child(initial_chest)
	check(initial_chest.animation == &"chest_open", "initially_open did not select open state")
	initial_chest.queue_free()
	chest.set_open_immediate(false)
	check(chest.animation == &"chest_closed", "immediate closed state not applied")
	chest.set_open(true)
	check(chest.animation == &"chest_opening" and chest.frame == 0, "opening did not start at closed")
	await create_timer(0.24).timeout
	check(chest.animation == &"chest_open", "opening did not switch to open endpoint")
	chest.set_open(false)
	check(chest.animation == &"chest_closing" and chest.frame == 0, "closing did not start at open")
	await create_timer(0.24).timeout
	check(chest.animation == &"chest_closed", "closing did not switch to closed endpoint")
	# Immediate save application interrupts a running action.
	chest.set_open(true)
	chest.set_frame_and_progress(1, 0.4)
	chest.set_open_immediate(false)
	check(chest.animation == &"chest_closed", "saved closed state did not cancel opening")
	await create_timer(0.23).timeout
	check(chest.animation == &"chest_closed", "cancelled opening later changed saved state")
	chest.set_open_immediate(true)
	chest.set_open(false)
	chest.set_frame_and_progress(1, 0.4)
	chest.set_open_immediate(true)
	check(chest.animation == &"chest_open", "saved open state did not cancel closing")
	await create_timer(0.23).timeout
	check(chest.animation == &"chest_open", "cancelled closing later changed saved state")
	chest.set_open_immediate(false)
	# Place the actual AnimatedSprite2D in a known middle-frame state so the
	# reversal checks don't depend on timing jitter in a loaded CI runner.
	chest.set_open(true)
	chest.set_frame_and_progress(1, 0.25)
	chest.set_open(true)
	check(chest.frame == 1 and is_equal_approx(chest.frame_progress, 0.25), "same-direction request restarted opening")
	chest.set_open(false)
	check(chest.animation == &"chest_closing" and chest.frame == 1, "opening reversal jumped from middle")
	check(is_equal_approx(chest.frame_progress, 0.75), "opening reversal did not invert middle-frame progress")
	await create_timer(0.15).timeout
	check(chest.animation == &"chest_closed", "opening reversal did not return closed")
	chest.set_open_immediate(true)
	chest.set_open(false)
	chest.set_frame_and_progress(1, 0.35)
	chest.set_open(true)
	check(chest.animation == &"chest_opening" and chest.frame == 1, "closing reversal jumped from middle")
	check(is_equal_approx(chest.frame_progress, 0.65), "closing reversal did not invert middle-frame progress")
	await create_timer(0.15).timeout
	check(chest.animation == &"chest_open", "closing reversal did not return open")
	# Before the middle frame, reversal returns directly to the visible endpoint.
	chest.set_open_immediate(false)
	chest.set_open(true)
	chest.set_open(false)
	check(chest.animation == &"chest_closed", "early opening reversal should stay closed")
	chest.set_open_immediate(true)
	chest.set_open(false)
	chest.set_open(true)
	check(chest.animation == &"chest_open", "early closing reversal should stay open")
	chest.queue_free()
	for failure in failures:
		printerr("ERROR: ", failure)
	if failures.is_empty():
		print("Verified chest endpoint, saved-state and reversal behavior")
		quit(0)
	else:
		printerr("%d errors" % failures.size())
		quit(1)
