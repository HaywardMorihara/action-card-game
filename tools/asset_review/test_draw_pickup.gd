extends SceneTree
var game: Node
var player: Node
var accepted := 0
var rejected := 0
var accepted_without_lock := 0
func _initialize() -> void:
    call_deferred("run_test")
func fail(message: String) -> void:
    push_error("FAIL: " + message)
    quit(1)
func on_contact(body: Node2D, pickup: Node) -> void:
    if body != player: return
    if pickup.is_queued_for_deletion():
        accepted += 1
        if not game.pile_busy: accepted_without_lock += 1
    else:
        rejected += 1
func add_pickup(world: Node2D) -> Node:
    var pickup=load("res://world/pickups/DrawPickup.tscn").instantiate()
    pickup.position=Vector2(1400,1000)
    world.add_child(pickup)
    pickup.body_entered.connect(on_contact.bind(pickup))
    return pickup
func wait_idle() -> bool:
    var deadline:=Time.get_ticks_msec()+15000
    while game.pile_busy and Time.get_ticks_msec()<deadline:
        await process_frame
    return not game.pile_busy
func run_test() -> void:
    if DirAccess.open("res://world") == null:
        print("SKIP: draw physics check requires the game checkout")
        quit(0)
        return
    if not FileAccess.file_exists("res://world/pickups/DrawPickup.tscn"):
        push_error("Game world exists but DrawPickup.tscn is missing")
        quit(1)
        return
    var world:=Node2D.new();root.add_child(world)
    game=load("res://card_game/CardGame.tscn").instantiate();world.add_child(game)
    if not await wait_idle():fail("initial hand never finished");return
    player=load("res://world/player/Player.tscn").instantiate();player.position=Vector2(1000,1000);world.add_child(player)
    var first=add_pickup(world);var second=add_pickup(world)
    var a_id:int=first.get_instance_id();var b_id:int=second.get_instance_id()
    var before:int=game.hand.get_size();var deck_before:int=game.deck.contents.size()
    if before!=5 or deck_before!=3:fail("unexpected starting deck");return
    await physics_frame;await physics_frame
    var selection:=Control.new();game.selection=selection
    player.position=Vector2(1400,1000)
    await physics_frame;await physics_frame;await process_frame
    if accepted!=0 or rejected!=2 or game.hand.get_size()!=before or not is_instance_id_valid(a_id) or not is_instance_id_valid(b_id):
        fail("active selection consumed or drew a pickup");return
    print("PASS active selection: both pickups remain unconsumed")
    game.selection=null;selection.free()
    player.position=Vector2(1000,1000);await physics_frame;await physics_frame
    player.position=Vector2(1400,1000)
    await physics_frame;await physics_frame
    if not await wait_idle():fail("first draw never completed");return
    await process_frame
    if accepted!=1 or rejected!=3 or accepted_without_lock!=0 or game.hand.get_size()!=before+1 or game.deck.contents.size()!=deck_before-1:
        fail("two simultaneous pickups did not reserve exactly one draw");return
    var alive_a:=is_instance_id_valid(a_id);var alive_b:=is_instance_id_valid(b_id)
    if alive_a==alive_b:fail("expected exactly one surviving pickup");return
    print("PASS simultaneous pickups: one reserved draw, other remains; hand +1, deck -1")
    player.position=Vector2(1000,1000);await physics_frame;await physics_frame
    player.position=Vector2(1400,1000);await physics_frame;await physics_frame
    if not await wait_idle():fail("second draw never completed");return
    await process_frame
    if accepted!=2 or game.hand.get_size()!=before+2 or game.deck.contents.size()!=deck_before-2:
        fail("surviving pickup did not draw on reentry");return
    print("PASS reentry: the previously rejected pickup draws once")
    player.position=Vector2(1000,1000);await physics_frame;await physics_frame
    var full=add_pickup(world);var full_id:int=full.get_instance_id()
    player.position=Vector2(1400,1000);await physics_frame;await physics_frame;await process_frame
    if not is_instance_id_valid(full_id) or accepted!=2 or game.hand.get_size()!=7:
        fail("full-hand pickup was consumed or altered hand");return
    print("PASS full hand: pickup remains unconsumed")
    player.position=Vector2(1000,1000);await physics_frame;await physics_frame
    for card in game.hand.take_cards():card.free()
    for card in game.deck.contents:card.free()
    game.deck.contents.clear()
    player.position=Vector2(1400,1000);await physics_frame;await physics_frame;await process_frame
    if not is_instance_id_valid(full_id) or accepted!=2 or game.hand.get_size()!=0:
        fail("empty-deck pickup was consumed");return
    print("PASS empty deck: pickup remains unconsumed")
    # Non-physics requests retain their original immediate first-card behavior.
    game.deck.contents.append(load("res://card_game/cards/fireball/FireballCard.tscn").instantiate())
    game.draw_cards(1)
    if game.hand.get_size()!=1 or not game.pile_busy:
        fail("ordinary non-physics draw did not start immediately");return
    if not await wait_idle():fail("ordinary draw never completed");return
    print("PASS non-physics draw: immediate first card and busy reservation")
    world.queue_free();quit(0)
