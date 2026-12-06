# Contributing to Action Card Game

- The repository is the source of truth for project documentation. Update [README.md](README.md) when architecture, setup, or deployment changes. Keep planned work in [TODO.md](TODO.md) and record longer plans and decisions in Markdown in the repository.
- **Commit every completed change before handing it back.** Review `git status` and the staged diff, run the relevant checks, then make a focused commit with a descriptive message. Stage only files that belong to the change and preserve unrelated work already in the checkout. Report the commit hash when handing off.
- Use Godot 4.3 Standard with the Compatibility renderer and matching export templates. Keep the Web export working for both mouse and touch. When changing cards or areas, exercise the feature from the normal game flow and check existing saves if the change affects persistence.
- Keep Godot import metadata for source assets alongside those assets. Store export output, `.godot/` caches, local test saves, and temporary playtest files outside commits.
- Follow the [README deployment steps](README.md#export-and-deploy-the-web-build) for browser playtests. Verify the deployed route and share the private preview link after the export passes.
