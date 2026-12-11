# Mosswood review build

Nathaniel approved these Milestone 1 passes as a batch. Milestone acceptance remains with Nathaniel. Base for the baseline Web playthrough was master at 9bc3d0c.

## Baseline and plan

Two reviewers began independently at New Game. The lead also spoke to Rowan, walked west and raised the hand beside the first blob. Three floating signs competed at the starting square. The trail sign aligned with a house and the actual crossing had no visible gate. The trail reused the village's tan and green terrain. Entering westward put the player at the west end of the trail with the enemies to the east. In a separate mouse run, pulling Lightning Bolt out of the hand immediately sent it to discard. Escape opened Pause while targeting remained active. The trail instructions occupied three lines over the field and the selected card's description floated directly on the trees.

1. Make the westward trip and return continuous. Frame the village exit with a recognizable landmark, give Rowan matching directions and use a related gate at the east end of a visually distinct trail. Leave an open approach to the first encounter. Walk out, continue west and retrace the route after clearing it.
2. Make aiming reversible. Let the player inspect a named card, reserve it during aim, see its target, cancel without spending and commit exactly once. Check both input methods and the terrain visible around the target.
3. Give the first blob a visible windup, a committed attack and a recovery. Differentiate a hit from an evasion through motion, effects and sound. Try deliberately standing in the attack and stepping aside.
4. Export the integrated changes. Replay from New Game, check the return and revise the weakest remaining point. Have a separate QA reviewer play the integrated Web build. Publish the verified commit and leave the PR open for the morning playtest.

The existing trail-clear reward proposal in PR #3 is separate from this slice.

## Integration replays

- The first integrated Web replay led west through the paired lanterns into the clearing with Copperleaf Falls visible ahead. An independent player followed the sign and Rowan's directions, cleared three blobs and returned. Their touch replay used the joystick, canceled with five cards and zero discards, then slid to a target and lifted to cast. The counter dropped from three blobs to two. They also found they could clear the road from range without provoking a leap.
- That pass exposed a dialogue button covering Rowan's last line, lettering extending past its sign, and an inspection panel covering the player's feet and the first blob. The revised signs and shorter directions fit on screen. The card reader now moves away from the player and nearby enemies. The east gate gained rails and a contact message after the lead walked into empty-looking space there.
- On the next pass the lead saw the new gate closed, cleared the trail, saw the rails open and walked back between the same lamps. The north camera limit now keeps the forest on screen. At the south trees the player, the windup arrows and the recovery remained above the hand. The touch pad sits lower and has a transparent center at rest.
- A Fireball cast inward while pressed against the gate spent a card without hitting the blob. A trace showed that the projectile overlapped the rail behind it on its first frame. The projectile now starts with a collision shape inside the caster's footprint. Inward casts from the rail, north bank and corner hit the intended blob. A shot into the rail still struck it.
- In a landscape touch replay the first berry foraged while the player waited by the gate. It turned, crouched and marked its leap as the player approached. The lead opened the hand, saw the warning and player together, moved across the marked path and kept all three hearts. Dragging Lightning Bolt into aim, sliding the ring onto the berry and lifting spent one card. A miniature card marked the drop. A separate collection run drew exactly one card.
- Independent empty-hand replay spent five cards on misses, used Refill and recovered five cards with three in Draw. Both ends of the locked gate held. A paused aim held a blob in its windup at one heart. The next hit, draw and clear led back to the village.
- Browser interruption checks caught a genuine canceled touch becoming a cast, including when rotating with a finger held down. The release candidate clears reserved input on cancellation or loss of focus. Repeating the gestures restored five cards and zero discards. New Game after a menu return installed one fresh listener.
- A fresh reviewer found the gate without coaching, lost their first close fight, then used Fireball from the road and returned to the square. They had guessed Rowan’s talk key and seen the waterfall without visiting it. The final pass added the keyboard prompt and moved the last encounter to the bank, with a bend in the path and fallen leaves leading up to it.
- On the deployed build before that last pass, independent QA completed fresh mouse and touch runs and two successive clears in one life. Reentering closed the gate and restored three blobs while preserving the deck. The clear chime sounded from the direction of the gate even when it was off-screen. A save made at the home playmat on master also opened with Continue and returned to the updated square with five cards.

## Morning playtest

Start with New Game and try to find Mosswood Trail without directions. Rowan is available near the square. In the clearing, get close enough to see a leap, inspect a card, cancel an aim and try another play. After the last blob, follow the open route home. On touch, play one approach with the joystick and try sliding the target before lifting.

Ranged shots can still clear a blob before it leaps. Whether that choice gives the first fight enough tension, whether the signs work for an uncoached player, and whether a real phone feels comfortable are questions for Nathaniel. The milestone remains active for his review.
