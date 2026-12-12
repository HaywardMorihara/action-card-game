extends SceneTree
func _initialize() -> void:
    call_deferred("run_test")
func fail(message: String) -> void:
    push_error("FAIL: " + message)
    quit(1)
func run_test() -> void:
    if DirAccess.open("res://world") == null:
        print("SKIP: draw physics check requires the game checkout")
        quit(0)
        return
    if not FileAccess.file_exists("res://world/pickups/DrawPickup.tscn"):
        push_error("Game world exists but DrawPickup.tscn is missing")
        quit(1)
        return
    var root_world:=Node2D.new();root.add_child(root_world)
    var game=load("res://card_game/CardGame.tscn").instantiate();root_world.add_child(game)
    var deadline:=Time.get_ticks_msec()+15000
    while game.pile_busy and Time.get_ticks_msec()<deadline:await process_frame
    if game.pile_busy:fail("initial card game did not finish");return
    var area=load("res://world/areas/prototype/PrototypeArea.tscn").instantiate()
    root_world.add_child(area)
    var blob=area.get_node("Monsters/Blob1")
    blob.set_physics_process(false)
    area.player.health=100
    area.player.global_position=blob.global_position
    var before_hand:int=game.hand.get_size();var before_deck:int=game.deck.contents.size();var before_remaining:int=area.remaining
    var effect_script=load("res://card_game/effects/LightningBoltEffect.gd")
    var strike=effect_script.Strike.new()
    strike.target=blob.global_position
    strike.execute(area)
    if area.remaining!=before_remaining-1:
        fail("lightning strike did not defeat the target");return
    deadline=Time.get_ticks_msec()+10000
    while (game.hand.get_size()!=before_hand+1 or game.pile_busy) and Time.get_ticks_msec()<deadline:
        await process_frame
    if game.hand.get_size()!=before_hand+1 or game.deck.contents.size()!=before_deck-1:
        fail("defeated blob's pickup did not draw exactly one card");return
    print("PASS Lightning Strike: target defeated, objective decremented, pickup drew one card")
    await create_timer(2.0).timeout
    root_world.free()
    strike=null
    effect_script=null
    await process_frame
    quit(0)
