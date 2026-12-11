# Mosswood review build

Nathaniel approved these Milestone 1 passes as a batch. Milestone acceptance remains with Nathaniel. Base for the baseline Web playthrough was master at 9bc3d0c.

## Baseline and plan

Two reviewers began independently at New Game. The lead also spoke to Rowan, walked west and raised the hand beside the first blob. Three floating signs competed at the starting square. The trail sign aligned with a house and the actual crossing had no visible gate. The trail reused the village's tan and green terrain. Entering westward put the player at the west end of the trail with the enemies to the east. In a separate mouse run, pulling Lightning Bolt out of the hand immediately sent it to discard. Escape opened Pause while targeting remained active. The trail instructions occupied three lines over the field and the selected card's description floated directly on the trees.

1. Make the westward trip and return continuous. Frame the village exit with a recognizable landmark, give Rowan matching directions and use a related gate at the east end of a visually distinct trail. Leave an open approach to the first encounter. Walk out, continue west and retrace the route after clearing it.
2. Make aiming reversible. Let the player inspect a named card, reserve it during aim, see its target, cancel without spending and commit exactly once. Check both input methods and the terrain visible around the target.
3. Give the first blob a visible windup, a committed attack and a recovery. Differentiate a hit from an evasion through motion, effects and sound. Try deliberately standing in the attack and stepping aside.
4. Export the integrated changes. Replay from New Game, check the return and revise the weakest remaining point. Have a separate QA reviewer play the integrated Web build. Publish the verified commit and leave the PR open for the morning playtest.

The existing trail-clear reward proposal in PR #3 is separate from this slice.
