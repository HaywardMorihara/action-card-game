# Art style

The source for this direction is the [ACG Art Style Design Document](https://app.notion.com/p/nathaniel-morihara/ACG-Art-Style-Design-Document-35f9f58d981440bf8eba0305c3c78be8?source=copy_link), last edited April 6, 2024. This is a working summary for artists; the Notion page also contains process notes and references.

## Intent

Town and deck editing should feel calm; exploration should invite awe; drawing and opening packs should feel exciting; managing a hand should feel thoughtful. Favor consistency, clear silhouettes, and a few purposeful details over realism. Let the most important feature of a sprite read first.

## Scale and shape

- The original direction is an 8-bit-inspired style with a **16 × 16 character**. Tiles in the original pack and its expansion use a 16-pixel grid; larger objects can occupy multiple cells. Design at native resolution and preview at an integer scale with nearest-neighbor filtering.
- Avoid outlines and linework. Separate forms with color, value, saturation, shape and placement. The source allows a thick comic-style outline as an exception when necessary for communication; it should not become the default.
- Use simple, coherent color masses and a consistent light direction. Stronger value contrast makes an edge feel sharper. Avoid unnecessary texture that competes with characters, interactives, threats or the hand.
- The current [Mosswood milestone](milestones/1-mosswood-village-and-trail.md) separately specifies licensed 32 × 32 environment packs for its visual review. This 16-pixel pack is available for the original direction and experimentation; it does not change that milestone's art selection or licensing requirements.

## Color and composition

The reference palette is [Endesga 16](https://lospec.com/palette-list/endesga-16), also stored in [the repository](../assets/art/endesga-16-palette.png). Its colors are:

`#e4a672` `#b86f50` `#743f39` `#3f2832` `#9e2835` `#e53b44` `#fb922b` `#ffe762` `#63c64d` `#327345` `#193d3f` `#4f6781` `#afbfd2` `#ffffff` `#2ce8f4` `#0484d1`

Use a limited palette and no pink. Favor monochromatic, quieter backgrounds, especially in calm places. Give important foreground objects contrast, potentially with complementary and more saturated colors. Warm colors suggest comfort and energy; cool colors suggest serenity and isolation. Test contrast in the actual scene rather than judging a sprite against transparency alone. The source leaves the exact balance of high- and low-saturation colors as an open question.

## Animation and cards

Start with reference and key poses. Use anticipation, follow-through, squash and stretch while keeping volume, clear staging and useful timing. Secondary movement can make hair, clothing or foliage feel alive, but must not obscure the action. Review loops and one-shot sequences at gameplay speed.

The source cites the *Yu-Gi-Oh!* anime for card presentation and asks to keep descriptions off the card face to preserve mystery. Effects still need to be understandable in the surrounding interface. The original source cites *Spindle* as a primary visual reference and *Moonlighter* as another reference.

## Pack and review

The [pack guide](../assets/art/asset_packs/rpg_asset_pack_v2.0/PACK_GUIDE.md) lists sheet layouts and known gaps. When adding assets, keep editable source where practical, describe frame sizes and timing, and verify the import with nearest-neighbor sampling. Inspect silhouettes at gameplay zoom on their intended background, test animation timing and transitions, and check that tiles meet without distracting seams. The exact screen size was left open in the Notion document; the current Godot project uses a 480 × 270 viewport.
