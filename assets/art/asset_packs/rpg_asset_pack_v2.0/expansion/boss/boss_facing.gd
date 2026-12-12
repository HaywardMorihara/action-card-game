extends AnimatedSprite2D
## Optional direction adapter for boss_directional_frames.tres.
## Caller owns scene placement, input, attack logic and shadow visibility.

var current_facing := "down"
var current_action := "idle"

func play_facing(action: String, direction: Vector2) -> void:
    var next_facing := current_facing
    if not direction.is_zero_approx():
        if absf(direction.x) > absf(direction.y):
            next_facing = "right" if direction.x > 0.0 else "left"
        else:
            next_facing = "down" if direction.y > 0.0 else "up"
    var clip := action + "_" + next_facing
    if sprite_frames == null or not sprite_frames.has_animation(clip):
        push_error("Missing boss animation: " + clip)
        return
    current_action = action
    current_facing = next_facing
    # The original side-facing art points right; mirror only left side views.
    flip_h = current_facing == "left"
    play(clip)

func requires_external_shadow() -> bool:
    if sprite_frames == null:
        return false
    # No floating shadow during the transparent final death frame.
    if current_action == "death" and frame >= sprite_frames.get_frame_count(animation) - 1:
        return false
    # Original side idle and move frames already have baked shadows.
    return current_facing in ["up", "down"] or current_action not in ["idle", "move"]
