extends SceneTree
var world: Node2D
var game: Node
var player: Node
var detached := false
var lock_at_accept := false
func _initialize() -> void:
    call_deferred("run_test")
func on_contact(body: Node2D,pickup: Node) -> void:
    if body==player and pickup.is_queued_for_deletion():
        lock_at_accept=game.pile_busy
        call_deferred("detach_game")
func detach_game() -> void:
    if game.is_inside_tree():
        world.remove_child(game)
        detached=true
func run_test() -> void:
    if DirAccess.open("res://world") == null:
        print("SKIP: draw physics check requires the game checkout")
        quit(0)
        return
    if not FileAccess.file_exists("res://world/pickups/DrawPickup.tscn"):
        push_error("Game world exists but DrawPickup.tscn is missing")
        quit(1)
        return
    world=Node2D.new();root.add_child(world)
    game=load("res://card_game/CardGame.tscn").instantiate();world.add_child(game)
    var deadline:=Time.get_ticks_msec()+15000
    while game.pile_busy and Time.get_ticks_msec()<deadline: await process_frame
    if game.pile_busy:push_error("Initial game not ready");quit(1);return
    var hand_before:int=game.hand.get_size()
    var deck_ids: Array[int]=[]
    for card in game.deck.contents: deck_ids.append(card.get_instance_id())
    player=load("res://world/player/Player.tscn").instantiate();player.position=Vector2(1000,1000);world.add_child(player)
    var pickup=load("res://world/pickups/DrawPickup.tscn").instantiate();pickup.position=Vector2(1400,1000);world.add_child(pickup)
    pickup.body_entered.connect(on_contact.bind(pickup))
    await physics_frame;await physics_frame
    player.position=Vector2(1400,1000)
    await physics_frame;await physics_frame;await process_frame;await process_frame
    if not lock_at_accept or not detached or game.is_inside_tree() or game.pile_busy or game.hand.get_size()!=hand_before or not game.deck.contents.is_empty():
        push_error("Teardown did not release reservation before drawing: detached=%s busy=%s hand=%d deck=%d" % [detached,game.pile_busy,game.hand.get_size(),game.deck.contents.size()]);quit(1);return
    for id in deck_ids:
        if is_instance_id_valid(id):
            push_error("Deck exit did not free an undrawn card");quit(1);return
    print("PASS physics acceptance then deferred detach: reservation released, no new hand card; existing deck freed")
    game.free();world.free();quit(0)
