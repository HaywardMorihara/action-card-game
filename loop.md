# Development loop

Start each session with the file marked **Status: Active** in [docs/milestones/](docs/milestones/). It defines the experience to improve and how to judge it. Use the [design doc](docs/game-design.md) for gameplay intent and [AGENTS.md](AGENTS.md) for repository and delivery conventions.

1. **Resume the current iteration.** Check the working branch, open PR, latest feedback, and any proposal awaiting approval. Continue from its actual state. If the milestone is ready for review, bring the build back to Nathaniel.
2. **Play the relevant stretch.** Start where a player would and observe one specific moment. Use recent playtest evidence when available. Describe what the player saw or did and which milestone criterion it affects. If you can only inspect scenes or code, label the suspected issue and say how to confirm it.
3. **Propose one improvement.** Pick the problem with the greatest effect on this playthrough that can be improved and judged in one iteration. A clearer landmark, better card layout, or stronger attack animation can each be the whole change. State the observed problem, intended player experience, scope, and a short before-and-after playtest.
4. **Revise and get approval.** Use Nathaniel’s feedback to refine or replace the proposal. Implementation starts on explicit approval of that proposal. If Nathaniel hands it to another Codex session, resume from that session’s branch or PR and check what landed.
5. **Implement and replay.** Make the approved change and exercise it through the normal game flow. Repeat the proposed playtest and check the nearby behavior most likely to have regressed. For input or HUD changes, try mouse and touch. Follow the repo instructions to publish a verified Web preview for playable changes.
6. **Report and decide.** In the PR or iteration summary, record the commit, preview, how to try the change, what you observed, and what still needs human judgment. Use feedback and remaining milestone gaps to choose the next proposal. When the acceptance playtest passes, request milestone review. Nathaniel decides whether the slice needs another pass or the team should choose a new milestone.

## Working with subagents

The lead agent owns the proposal, integration, and final playtest. For the first Mosswood assessment, use parallel subagents when available. Give one the village-to-trail route and its art, and another the hand UI and first fight. Ask each for the most consequential issue they observed, where it occurs, and a way to test an improvement. Combine their findings into one prioritized proposal for Nathaniel.

After approval, delegate independent pieces of the proposal where useful. Give each implementer a clear set of files to own, especially for shared Godot scenes. Have a QA subagent replay the integrated change from New Game and report the input method, observed result, and any checks it could not perform. The lead resolves conflicting findings and verifies the delivered build. Use a single agent for small edits or when delegation is unavailable.

## Continuing an approved goal

Within the approved scope, keep cycling through implementation, playtesting, and fixes until the agreed checks pass or further progress needs Nathaniel’s input. If Nathaniel explicitly approves a batch of improvements, complete and verify each item in sequence under that approval. Pause before starting anything outside the approved scope. When approval is pending, surface the proposal once and wait for a reply.
